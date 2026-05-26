# OCR y coordenadas en B42Map

## Cuándo usar OCR

Usa OCR solo si `Extract data from web page` no devuelve resultados. Los mapas web suelen renderizar parte de la informacion como canvas, overlays o elementos dinamicos, y PAD a veces no puede leerlos como HTML normal.

## Configuracion OCR recomendada

Accion:

```text
Extract text with OCR
OCR engine: Windows OCR
Language: English
Image source: screenshot of B42_ResultPanel
Image width multiplier: 2
Image height multiplier: 2
```

Si el texto sale borroso, prueba multiplicador 3. Si salen demasiados falsos positivos, vuelve a 2 y captura una region mas pequena.

## Filtro de lineas OCR

Despues de `Split text` por salto de linea:

- Ignora lineas vacias.
- Ignora lineas con menos de 3 caracteres.
- Ignora lineas que contengan solo botones o texto de interfaz.
- Si una linea contiene la categoria buscada o una ciudad conocida, dale prioridad.

## Coordenadas desde URL

B42Map puede representar posiciones en la URL. Usa `Get details of web page` para obtener la URL actual y luego `Parse text`.

Regex:

```regex
[\?&#/](?<X>-?\d{2,7})x(?<Y>-?\d{2,7})(?:x(?<Z>-?\d{1,3}))?
```

Ejemplo:

```text
https://b42map.com/?10000x9200x5
X = 10000
Y = 9200
Z = 5
```

## Coordenadas desde Lock Coordinates

Si la URL no trae coordenadas:

1. Clic en `B42_LockCoordinates`.
2. Clic sobre el marcador o el centro del punto encontrado.
3. Accion `Get clipboard text`.
4. Parsear el portapapeles.

Regex generica:

```regex
(?<X>-?\d{2,7})\D+(?<Y>-?\d{2,7})(?:\D+(?<Z>-?\d{1,3}))?
```

## Fallback seguro

Si no puedes obtener coordenadas:

- guarda el nombre;
- guarda la categoria;
- guarda la URL actual;
- guarda captura;
- marca `Notas = Coordenadas no detectadas`.

La utilidad de normalizacion deduplicara por `Categoria|Nombre|Zona|URL` cuando X/Y falten.
