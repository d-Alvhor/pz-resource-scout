# PZ Resource Scout - Flujo MVP en Power Automate Desktop

Esta version busca categorias, guarda resultados crudos en CSV y genera un CSV limpio al final. Es la forma mas rapida de tener algo util.

## Preparacion

1. Instala o activa la extension de Power Automate para Chrome.
2. Abre Power Automate Desktop.
3. Crea un flujo nuevo llamado `PZ Resource Scout`.
4. Abre este paquete en:

```text
C:\Users\alvar\Documents\botProjectZomboid
```

5. Revisa `config/resources.csv` y deja `Enabled=true` solo en las categorias que quieres buscar.
6. Abre `pad\PAD_SELECTORS_READY_GUIDE.md` para configurar selectores estables basados en IDs HTML.

## Selectores base

Usa estos selectores al capturar o editar elementos en PAD:

```text
B42_SearchBox        -> #search-input
B42_SearchResults    -> #search-results
B42_ResultItems      -> #search-results .search-result
B42_ShowAllResults   -> XPath con contains(text, 'Show All')
B42_LockCoordinates  -> #lock_coords_btn
B42_MouseCoordinates -> #mouse-coordinates
B42_MapDiv           -> #map_div
```

## Acciones del flujo principal

### 1. Variables iniciales

Agrega estas acciones `Set variable`:

```text
ProjectRoot = C:\Users\alvar\Documents\botProjectZomboid
MapUrl = https://b42map.com/
RawResultsCsv = %ProjectRoot%\output\raw_results.csv
CleanResultsCsv = %ProjectRoot%\output\pz_resource_scout_results.csv
SummaryCsv = %ProjectRoot%\output\pz_resource_scout_summary.csv
ScreenshotsFolder = %ProjectRoot%\screenshots
RunId = PZScout_%CurrentDateTime%
```

Si PAD no acepta `%CurrentDateTime%` directamente, usa la accion `Get current date and time` y despues `Convert datetime to text`.

### 2. Crear CSV crudo

Acciones:

1. `If file exists`: `%RawResultsCsv%`.
2. Si existe, `Delete file` o `Move file` a una copia con fecha.
3. `Write text to file`:

```text
RunId,FechaHora,Categoria,TerminoBusqueda,NombreLugar,ZonaCiudad,X,Y,Z,URL,FuenteExtraccion,Captura,ClaveUnica,Estado,Notas
```

Configura `Append new line = Yes`.

### 3. Leer categorias

Accion:

```text
Read from CSV file
File path: %ProjectRoot%\config\resources.csv
Encoding: UTF-8
First line contains column names: Yes
Output: ResourcesTable
```

### 4. Abrir B42Map

Accion:

```text
Launch new Chrome
Initial URL: %MapUrl%
Window state: Maximized
Clear cache: No
Clear cookies: No
Output: Browser
```

Despues:

```text
Wait for web page content
Element/text: B42_SearchBox
Timeout: 60 seconds
```

Si todavia carga tiles, agrega `Wait 10 seconds`.

### 5. Bucle por categorias

Usa `For each` sobre `%ResourcesTable%`.

Dentro:

1. `If CurrentResource['Enabled'] <> true`: `Continue`.
2. `Split text`: `CurrentResource['SearchTerms']` por `;`.
3. `For each CurrentTerm in SearchTermList`.

### 6. Buscar termino

Dentro del bucle de terminos:

1. `Focus text field on web page`: `B42_SearchBox`.
2. `Send keys`: `Ctrl+A`.
3. `Populate text field on web page`: `%CurrentTerm%`.
4. `Send keys`: `{Enter}`.
5. `Wait`: 4 segundos.
6. Si aparece `Show All Results`, clic en `B42_ShowAllResults`.
7. `Wait`: 2 segundos.

### 7. Extraer resultados visibles

Primero intenta:

```text
Extract data from web page
Source: B42_ResultPanel
Output: ExtractedResults
```

Si no devuelve filas, en el MVP registra una fila `Sin resultados`:

```text
%RunId%,%CurrentDateTime%,%CurrentResource['Category']%,%CurrentTerm%,,,,,,,,,,Sin resultados,Extraccion web vacia
```

En la version avanzada se usa OCR.

### 8. Procesar cada resultado

Para cada fila de `%ExtractedResults%`:

1. Clic en el resultado.
2. Espera 2 segundos.
3. `Get details of web page`: URL actual del navegador.
4. Usa `Parse text` con esta expresion para coordenadas tipo `?100x200x0`:

```regex
[\?&#/](?<X>-?\d{2,7})x(?<Y>-?\d{2,7})(?:x(?<Z>-?\d{1,3}))?
```

5. Construye:

```text
ClaveUnica = %CurrentResource['Category']%|%X%|%Y%
```

6. Escribe una fila en `%RawResultsCsv%`.

### 9. Normalizar CSV y resumen

Al final del flujo, usa `Run PowerShell script`:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\Users\alvar\Documents\botProjectZomboid\tools\Normalize-PZScoutCsv.ps1" -InputCsv "C:\Users\alvar\Documents\botProjectZomboid\output\raw_results.csv" -CleanCsv "C:\Users\alvar\Documents\botProjectZomboid\output\pz_resource_scout_results.csv" -SummaryCsv "C:\Users\alvar\Documents\botProjectZomboid\output\pz_resource_scout_summary.csv"
```

## Resultado

Abre estos archivos con Excel:

```text
output\pz_resource_scout_results.csv
output\pz_resource_scout_summary.csv
```
