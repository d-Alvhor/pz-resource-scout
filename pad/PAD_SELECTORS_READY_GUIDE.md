# Selectores preconfigurados para B42Map

Este archivo es lo mas cerca que se puede dejar el flujo "ya con selectores" sin capturarlos desde tu propia instalacion de Power Automate Desktop.

## Por que no hay un 100% universal

Power Automate Desktop no guarda solo CSS como `#search-input`. Sus elementos UI/web incluyen metadatos capturados por la extension del navegador, el perfil de Chrome, el arbol de accesibilidad, el idioma, la ventana y a veces atributos que PAD decide en ese momento.

Por eso un selector exportado desde mi entorno puede fallar en el tuyo aunque el sitio sea el mismo. Lo estable de B42Map son los IDs/clases HTML; esos si los dejo aqui y en `b42map-css-selectors.csv`.

## Selectores principales actuales

| Elemento PAD | CSS | XPath |
| --- | --- | --- |
| `B42_SearchBox` | `#search-input` | `//*[@id='search-input']` |
| `B42_SearchResults` | `#search-results` | `//*[@id='search-results']` |
| `B42_ResultItems` | `#search-results .search-result` | `//*[@id='search-results']//*[contains(concat(' ', normalize-space(@class), ' '), ' search-result ')]` |
| `B42_ShowAllResults` | `#search-results .search-result` + texto `Show All` | `//*[@id='search-results']//*[contains(concat(' ', normalize-space(@class), ' '), ' search-result ') and contains(normalize-space(.), 'Show All')]` |
| `B42_NoResults` | `#search-results .search-result` + texto `No results found` | `//*[@id='search-results']//*[contains(concat(' ', normalize-space(@class), ' '), ' search-result ') and contains(normalize-space(.), 'No results found')]` |
| `B42_MapDiv` | `#map_div` | `//*[@id='map_div']` |
| `B42_MouseCoordinates` | `#mouse-coordinates` | `//*[@id='mouse-coordinates']` |
| `B42_LockCoordinates` | `#lock_coords_btn` | `//*[@id='lock_coords_btn']` |
| `B42_POIsButton` | `#pois_btn` | `//*[@id='pois_btn']` |

## Como pegarlos en PAD

1. Crea el flujo `PZ Resource Scout`.
2. Añade `Launch new Chrome` con `https://b42map.com/`.
3. Captura manualmente el buscador una vez.
4. Abre el panel de selectores del elemento capturado.
5. Cambia o simplifica el selector para que apunte al atributo estable:

```text
id = search-input
```

6. Repite con:

```text
id = search-results
id = lock_coords_btn
id = mouse-coordinates
id = map_div
```

7. Para resultados dinamicos, captura un resultado cualquiera tras buscar `gas station` y ajusta el selector a:

```text
ancestor id = search-results
class contains search-result
```

8. Para `Show All Results`, usa el mismo selector de resultado, pero añade condicion de texto:

```text
Text contains Show All
```

## Prueba rapida de selectores en PAD

Haz esta secuencia:

1. `Launch new Chrome`.
2. `Populate text field on web page` sobre `B42_SearchBox` con `gas station`.
3. `Send keys` con `{Enter}`.
4. `Wait 2 seconds`.
5. `If web page contains element` `B42_SearchResults`.
6. `If web page contains element` `B42_ResultItems`.
7. Si existe `B42_ShowAllResults`, hacer clic.

Si los pasos 5 y 6 pasan, los selectores basicos estan bien.

## Alternativa 100% ejecutable

Si necesitas algo realmente 100% listo sin capturar selectores en PAD, la mejor tecnologia no es PAD puro: seria un script Playwright/Selenium que usa CSS directamente, por ejemplo `#search-input` y `#search-results .search-result`. Ese bot podria abrir Chrome, consultar B42Map, extraer datos y escribir CSV sin depender del recorder de PAD.

PAD seguiria pudiendo lanzarlo con `Run application` o `Run PowerShell script`.
