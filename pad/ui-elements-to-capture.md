# Elementos UI/Web que debes capturar en PAD

Estos elementos se capturan una vez desde Power Automate Desktop usando el selector de UI/web. Si B42Map cambia su interfaz, vuelve a capturarlos.

## Chrome / B42Map

| Nombre sugerido en PAD | Tipo | Para que se usa |
| --- | --- | --- |
| `B42_SearchBox` | Web text field | Escribir `gas station`, `police station`, etc. |
| `B42_ClearSearch` | Web button | Limpiar el campo de busqueda. |
| `B42_ShowAllResults` | Web button/text | Mostrar todos los resultados de una busqueda. |
| `B42_ResultPanel` | Web region | Extraer u observar la lista visible de resultados. |
| `B42_ResultItem_First` | Web text/list item | Crear el patron para clicar resultados. |
| `B42_MapCanvas` | Web/canvas region | Clic de coordenadas y capturas. |
| `B42_LockCoordinates` | Web button/text | Activar copia de coordenadas al portapapeles. |
| `B42_CoordinatesLabel` | Web text, si existe | Leer X/Y/Z si aparecen en pantalla. |

## Consejos de captura

1. Abre Chrome maximizado.
2. Carga `https://b42map.com/`.
3. Espera a que desaparezca cualquier carga inicial del mapa.
4. Captura primero el buscador.
5. Haz una busqueda manual de prueba, por ejemplo `gas station`.
6. Captura el boton `Show All Results` solo cuando exista.
7. Captura la zona de resultados y un resultado individual.
8. Captura `Lock Coordinates` desde el panel o ayuda de B42Map.

Evita selectores con texto de resultado concreto si PAD te deja escoger un selector mas generico. Si no hay selector generico, usa OCR para esa parte.

## Selectores HTML estables

Consulta tambien:

```text
pad\b42map-css-selectors.csv
pad\PAD_SELECTORS_READY_GUIDE.md
```

Los IDs mas importantes detectados en B42Map son:

```text
#search-input
#search-results
#clear-search-btn
#lock_coords_btn
#mouse-coordinates
#map_div
#pois_btn
```
