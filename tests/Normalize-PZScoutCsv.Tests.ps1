$ErrorActionPreference = 'Stop'

function Assert-Equal {
    param(
        [Parameter(Mandatory = $true)] $Actual,
        [Parameter(Mandatory = $true)] $Expected,
        [Parameter(Mandatory = $true)] [string] $Message
    )

    if ($Actual -ne $Expected) {
        throw "$Message Expected=[$Expected] Actual=[$Actual]"
    }
}

$repoRoot = Split-Path -Parent $PSScriptRoot
$workDir = Join-Path $env:TEMP ("PZScoutTests_" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $workDir | Out-Null

try {
    $inputCsv = Join-Path $workDir 'raw_results.csv'
    $cleanCsv = Join-Path $workDir 'clean_results.csv'
    $summaryCsv = Join-Path $workDir 'summary.csv'

    @'
RunId,FechaHora,Categoria,TerminoBusqueda,NombreLugar,ZonaCiudad,X,Y,Z,URL,FuenteExtraccion,Captura,ClaveUnica,Estado,Notas
run-1,2026-05-26T10:00:00,Gasolineras,gas station,North Gas,Muldraugh,100,200,0,https://b42map.com/?100x200x0,Web,,Gasolineras|100|200,OK,
run-1,2026-05-26T10:01:00,Gasolineras,gas station,North Gas duplicate,Muldraugh,100,200,0,https://b42map.com/?100x200x0,OCR,,Gasolineras|100|200,OK,
run-1,2026-05-26T10:02:00,Policia,police station,Riverside Police,Riverside,,,,https://b42map.com/?300x400x0,Web,,,OK,
run-1,2026-05-26T10:03:00,Pozos,well,,,,,,,,,,Sin resultados,No visible results
run-1,2026-05-26T10:04:00,Hospitales,hospital,,,,,,,,,,Error,Search timeout
'@ | Set-Content -Path $inputCsv -Encoding UTF8

    $scriptPath = Join-Path $repoRoot 'tools/Normalize-PZScoutCsv.ps1'
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $scriptPath `
        -InputCsv $inputCsv `
        -CleanCsv $cleanCsv `
        -SummaryCsv $summaryCsv

    if (-not (Test-Path $cleanCsv)) {
        throw "Clean CSV was not created"
    }
    if (-not (Test-Path $summaryCsv)) {
        throw "Summary CSV was not created"
    }

    $cleanRows = Import-Csv -Path $cleanCsv
    Assert-Equal $cleanRows.Count 2 "Clean CSV should keep only unique OK locations."

    $police = $cleanRows | Where-Object { $_.Categoria -eq 'Policia' } | Select-Object -First 1
    Assert-Equal $police.X '300' "Coordinates should be parsed from B42Map URL when X is empty."
    Assert-Equal $police.Y '400' "Coordinates should be parsed from B42Map URL when Y is empty."
    Assert-Equal $police.ClaveUnica 'Policia|300|400' "Unique key should be generated from category and coordinates."

    $summaryRows = Import-Csv -Path $summaryCsv
    $gas = $summaryRows | Where-Object { $_.Categoria -eq 'Gasolineras' } | Select-Object -First 1
    Assert-Equal $gas.Encontrados '1' "Gasolineras should count one unique location."
    Assert-Equal $gas.DuplicadosSaltados '1' "Gasolineras should count one duplicate."

    $wells = $summaryRows | Where-Object { $_.Categoria -eq 'Pozos' } | Select-Object -First 1
    Assert-Equal $wells.SinResultados '1' "Pozos should count one no-results row."

    $hospitals = $summaryRows | Where-Object { $_.Categoria -eq 'Hospitales' } | Select-Object -First 1
    Assert-Equal $hospitals.Errores '1' "Hospitales should count one error row."

    Write-Host "All Normalize-PZScoutCsv tests passed."
}
finally {
    if (Test-Path $workDir) {
        Remove-Item -LiteralPath $workDir -Recurse -Force
    }
}
