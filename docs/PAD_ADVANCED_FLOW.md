# PZ Resource Scout - Flujo avanzado

Esta version anade OCR, capturas, reintentos, coordenadas por portapapeles y deduplicacion durante la ejecucion.

## Subflujos recomendados

Crea estos subflujos en PAD:

| Subflow | Responsabilidad |
| --- | --- |
| `Init_Run` | Variables, carpetas, CSV y lectura de config. |
| `Open_B42Map` | Abrir Chrome y esperar el mapa. |
| `Search_ResourceTerm` | Buscar un termino y abrir resultados. |
| `Extract_Web_Results` | Intentar extraccion web normal. |
| `OCR_Fallback` | Leer resultados visibles cuando la extraccion web falla. |
| `Capture_Point_Details` | URL, nombre, zona, coordenadas y captura. |
| `Append_Raw_Result` | Escribir una fila CSV escapada. |
| `Finalize_Run` | Normalizar CSV y crear resumen. |

## Estrategia de extraccion

Orden recomendado:

1. `Extract data from web page` sobre `B42_ResultPanel`.
2. Si no hay filas, `Take screenshot of UI element` sobre `B42_ResultPanel`.
3. `Extract text with OCR`.
4. Dividir por lineas.
5. Filtrar lineas demasiado cortas, por ejemplo menos de 3 caracteres.
6. Usar cada linea como candidato de resultado.

## Coordenadas

Orden recomendado:

1. URL actual del navegador.
2. `Lock Coordinates` + clic en marcador + `Get clipboard text`.
3. OCR sobre etiqueta visible de coordenadas, si existe.
4. Guardar URL y captura aunque falte X/Y.

Regex para URL:

```regex
[\?&#/](?<X>-?\d{2,7})x(?<Y>-?\d{2,7})(?:x(?<Z>-?\d{1,3}))?
```

Regex para portapapeles si devuelve texto tipo `100, 200, 0`:

```regex
(?<X>-?\d{2,7})\D+(?<Y>-?\d{2,7})(?:\D+(?<Z>-?\d{1,3}))?
```

## Deduplicacion en PAD

Usa una lista llamada `%SeenKeys%`.

Antes de escribir una fila:

```text
UniqueKey = %Category%|%X%|%Y%
If %SeenKeys% contains %UniqueKey%
    Duplicates = %Duplicates% + 1
    Continue
Else
    Add item to list %SeenKeys%
    Append raw CSV row
End
```

Aunque dedupes dentro de PAD, conserva `tools/Normalize-PZScoutCsv.ps1` al final. Sirve como segunda red de seguridad.

## Manejo de errores

Usa `On block error` alrededor de:

- carga de pagina;
- busqueda;
- clic en resultado;
- extraccion web;
- OCR;
- captura de coordenadas;
- escritura CSV.

Politica recomendada:

```text
Intento 1: repetir accion tras 2 segundos.
Intento 2: recargar pagina o volver a buscar termino.
Intento 3: registrar fila con Estado=Error y continuar.
```

Fila de error:

```text
RunId,FechaHora,Categoria,TerminoBusqueda,,,,,,,,,,Error,Mensaje del error
```

## Capturas

Ruta sugerida:

```text
%ScreenshotsFolder%\%RunId%_%Category%_%X%_%Y%.png
```

Si no tienes coordenadas:

```text
%ScreenshotsFolder%\%RunId%_%Category%_%LoopIndex%.png
```

## Excel en lugar de CSV

CSV es mas estable para automatizacion. Si prefieres Excel:

1. `Launch Excel`.
2. `Open document` o `Create new document`.
3. Escribe cabeceras en fila 1.
4. Mantén una variable `%NextRow%`.
5. Por cada resultado, `Write to Excel worksheet`.
6. Al final crea hoja `Resumen` leyendo `output\pz_resource_scout_summary.csv`.

Para el MVP, recomiendo CSV y abrirlo con Excel despues.
