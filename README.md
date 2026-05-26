# PZ Resource Scout

PZ Resource Scout es un paquete para construir en Microsoft Power Automate Desktop un bot de consulta para B42Map. No interactua con Project Zomboid, no modifica partidas y no toca archivos del juego. Solo consulta un mapa web publico y guarda resultados en CSV o Excel.

## Que incluye

- `config/resources.csv`: categorias y terminos de busqueda editables.
- `config/settings.example.json`: rutas y tiempos recomendados.
- `templates/raw_results_template.csv`: columnas que debe escribir PAD durante la ejecucion.
- `templates/pz_resource_scout_results_template.csv`: salida final limpia.
- `templates/pz_resource_scout_summary_template.csv`: resumen por categoria.
- `pad/pz_resource_scout_action_blueprint.csv`: receta accion por accion para montar el flujo en PAD.
- `pad/b42map-css-selectors.csv`: selectores CSS/XPath actuales de B42Map.
- `pad/PAD_SELECTORS_READY_GUIDE.md`: guia para trasladar esos selectores al panel de selectores de PAD.
- `pad/ui-elements-to-capture.md`: elementos web que debes capturar desde PAD.
- `docs/PAD_MVP_FLOW.md`: version simple del flujo.
- `docs/PAD_ADVANCED_FLOW.md`: version avanzada con OCR, coordenadas y errores.
- `docs/OCR_AND_COORDINATES.md`: guia especifica para OCR y coordenadas.
- `tools/Normalize-PZScoutCsv.ps1`: utilidad opcional para limpiar duplicados y generar resumen.
- `tests/Normalize-PZScoutCsv.Tests.ps1`: prueba automatica de la utilidad.

## Ruta del paquete

```text
C:\Users\alvar\Documents\botProjectZomboid
```

## Forma recomendada de usarlo

1. Abre Power Automate Desktop.
2. Crea un flujo nuevo llamado `PZ Resource Scout`.
3. Sigue `docs/PAD_MVP_FLOW.md` para una primera version funcional.
4. Usa `pad/PAD_SELECTORS_READY_GUIDE.md` y `pad/b42map-css-selectors.csv` para configurar los selectores estables.
5. Captura los elementos indicados en `pad/ui-elements-to-capture.md` si PAD no permite crear el selector directamente.
6. Usa `config/resources.csv` como lista de categorias.
7. Haz que PAD escriba resultados crudos en `output/raw_results.csv`.
8. Al final del flujo, ejecuta `tools/Normalize-PZScoutCsv.ps1` para crear:
   - `output/pz_resource_scout_results.csv`
   - `output/pz_resource_scout_summary.csv`

## Nota importante sobre importacion en PAD

Power Automate Desktop permite copiar y pegar acciones entre flujos, pero los selectores web y UI dependen de la maquina, navegador, extension instalada, idioma y estructura actual de la pagina. Por eso este paquete no intenta fingir un archivo binario universal de PAD. En su lugar, trae una receta precisa, plantillas y una utilidad validada para que el flujo sea reproducible y mantenible.

## Prueba de la utilidad

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tests\Normalize-PZScoutCsv.Tests.ps1
```

Si todo esta bien, veras:

```text
All Normalize-PZScoutCsv tests passed.
```
