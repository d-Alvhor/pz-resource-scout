param(
    [Parameter(Mandatory = $false)]
    [string] $InputCsv = ".\output\raw_results.csv",

    [Parameter(Mandatory = $false)]
    [string] $CleanCsv = ".\output\pz_resource_scout_results.csv",

    [Parameter(Mandatory = $false)]
    [string] $SummaryCsv = ".\output\pz_resource_scout_summary.csv"
)

$ErrorActionPreference = 'Stop'

$resultColumns = @(
    'RunId',
    'FechaHora',
    'Categoria',
    'TerminoBusqueda',
    'NombreLugar',
    'ZonaCiudad',
    'X',
    'Y',
    'Z',
    'URL',
    'FuenteExtraccion',
    'Captura',
    'ClaveUnica',
    'Estado',
    'Notas'
)

function Get-FieldValue {
    param(
        [Parameter(Mandatory = $true)] $Row,
        [Parameter(Mandatory = $true)] [string] $Name
    )

    $property = $Row.PSObject.Properties[$Name]
    if ($null -eq $property -or $null -eq $property.Value) {
        return ''
    }

    return ([string] $property.Value).Trim()
}

function Normalize-KeyText {
    param([AllowNull()] [string] $Value)

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return ''
    }

    $normalized = $Value.Trim().ToLowerInvariant().Normalize([Text.NormalizationForm]::FormD)
    $builder = New-Object System.Text.StringBuilder

    foreach ($character in $normalized.ToCharArray()) {
        $category = [Globalization.CharUnicodeInfo]::GetUnicodeCategory($character)
        if ($category -ne [Globalization.UnicodeCategory]::NonSpacingMark) {
            [void] $builder.Append($character)
        }
    }

    return ($builder.ToString().Normalize([Text.NormalizationForm]::FormC) -replace '\s+', ' ')
}

function Get-CoordinatesFromUrl {
    param([AllowNull()] [string] $Url)

    $coordinates = [ordered]@{
        X = ''
        Y = ''
        Z = ''
    }

    if ([string]::IsNullOrWhiteSpace($Url)) {
        return [pscustomobject] $coordinates
    }

    if ($Url -match '[\?&#/](?<x>-?\d{2,7})x(?<y>-?\d{2,7})(?:x(?<z>-?\d{1,3}))?') {
        $coordinates.X = $Matches.x
        $coordinates.Y = $Matches.y
        $coordinates.Z = if ($Matches.z) { $Matches.z } else { '' }
        return [pscustomobject] $coordinates
    }

    $xMatch = [regex]::Match($Url, '(?:[\?&](?:x|mapX)=)(?<x>-?\d{1,7})', 'IgnoreCase')
    $yMatch = [regex]::Match($Url, '(?:[\?&](?:y|mapY)=)(?<y>-?\d{1,7})', 'IgnoreCase')
    $zMatch = [regex]::Match($Url, '(?:[\?&](?:z|zoom|mapZ)=)(?<z>-?\d{1,3})', 'IgnoreCase')

    if ($xMatch.Success -and $yMatch.Success) {
        $coordinates.X = $xMatch.Groups['x'].Value
        $coordinates.Y = $yMatch.Groups['y'].Value
        if ($zMatch.Success) {
            $coordinates.Z = $zMatch.Groups['z'].Value
        }
    }

    return [pscustomobject] $coordinates
}

function Get-CanonicalStatus {
    param(
        [AllowNull()] [string] $Status,
        [AllowNull()] [string] $Name,
        [AllowNull()] [string] $Url,
        [AllowNull()] [string] $X,
        [AllowNull()] [string] $Y
    )

    $statusKey = Normalize-KeyText $Status

    if ($statusKey -match 'error|erro') {
        return 'Error'
    }

    if ($statusKey -match 'sin resultado|no result|not found|empty') {
        return 'Sin resultados'
    }

    if ($statusKey -eq '' -and [string]::IsNullOrWhiteSpace($Name) -and [string]::IsNullOrWhiteSpace($Url) -and ([string]::IsNullOrWhiteSpace($X) -or [string]::IsNullOrWhiteSpace($Y))) {
        return 'Sin resultados'
    }

    return 'OK'
}

function New-SummaryRow {
    param([Parameter(Mandatory = $true)] [string] $Category)

    return [ordered]@{
        Categoria = $Category
        Encontrados = 0
        DuplicadosSaltados = 0
        SinResultados = 0
        Errores = 0
    }
}

function Ensure-SummaryRow {
    param(
        [Parameter(Mandatory = $true)] [hashtable] $Summary,
        [Parameter(Mandatory = $true)] [string] $Category
    )

    $categoryName = if ([string]::IsNullOrWhiteSpace($Category)) { 'Sin categoria' } else { $Category.Trim() }
    $summaryKey = Normalize-KeyText $categoryName

    if (-not $Summary.ContainsKey($summaryKey)) {
        $Summary[$summaryKey] = New-SummaryRow -Category $categoryName
    }

    return $Summary[$summaryKey]
}

function Get-UniqueKey {
    param(
        [Parameter(Mandatory = $true)] [string] $Category,
        [AllowNull()] [string] $Name,
        [AllowNull()] [string] $Zone,
        [AllowNull()] [string] $X,
        [AllowNull()] [string] $Y,
        [AllowNull()] [string] $Url,
        [AllowNull()] [string] $ExistingKey
    )

    if (-not [string]::IsNullOrWhiteSpace($ExistingKey)) {
        return $ExistingKey.Trim()
    }

    if (-not [string]::IsNullOrWhiteSpace($X) -and -not [string]::IsNullOrWhiteSpace($Y)) {
        return "$Category|$X|$Y"
    }

    $nameKey = Normalize-KeyText $Name
    $zoneKey = Normalize-KeyText $Zone
    $urlKey = Normalize-KeyText $Url
    return "$Category|$nameKey|$zoneKey|$urlKey"
}

function Ensure-ParentDirectory {
    param([Parameter(Mandatory = $true)] [string] $Path)

    $parent = Split-Path -Parent $Path
    if (-not [string]::IsNullOrWhiteSpace($parent) -and -not (Test-Path $parent)) {
        New-Item -ItemType Directory -Path $parent | Out-Null
    }
}

if (-not (Test-Path $InputCsv)) {
    throw "Input CSV not found: $InputCsv"
}

Ensure-ParentDirectory -Path $CleanCsv
Ensure-ParentDirectory -Path $SummaryCsv

$rows = @(Import-Csv -Path $InputCsv)
$summary = @{}
$seenKeys = @{}
$cleanRows = New-Object System.Collections.Generic.List[object]

foreach ($row in $rows) {
    $category = Get-FieldValue -Row $row -Name 'Categoria'
    $summaryRow = Ensure-SummaryRow -Summary $summary -Category $category

    $url = Get-FieldValue -Row $row -Name 'URL'
    $x = Get-FieldValue -Row $row -Name 'X'
    $y = Get-FieldValue -Row $row -Name 'Y'
    $z = Get-FieldValue -Row $row -Name 'Z'

    if ([string]::IsNullOrWhiteSpace($x) -or [string]::IsNullOrWhiteSpace($y)) {
        $urlCoordinates = Get-CoordinatesFromUrl -Url $url
        if ([string]::IsNullOrWhiteSpace($x)) { $x = $urlCoordinates.X }
        if ([string]::IsNullOrWhiteSpace($y)) { $y = $urlCoordinates.Y }
        if ([string]::IsNullOrWhiteSpace($z)) { $z = $urlCoordinates.Z }
    }

    $name = Get-FieldValue -Row $row -Name 'NombreLugar'
    $status = Get-CanonicalStatus `
        -Status (Get-FieldValue -Row $row -Name 'Estado') `
        -Name $name `
        -Url $url `
        -X $x `
        -Y $y

    if ($status -eq 'Error') {
        $summaryRow.Errores++
        continue
    }

    if ($status -eq 'Sin resultados') {
        $summaryRow.SinResultados++
        continue
    }

    $uniqueKey = Get-UniqueKey `
        -Category $summaryRow.Categoria `
        -Name $name `
        -Zone (Get-FieldValue -Row $row -Name 'ZonaCiudad') `
        -X $x `
        -Y $y `
        -Url $url `
        -ExistingKey (Get-FieldValue -Row $row -Name 'ClaveUnica')

    $dedupeKey = Normalize-KeyText $uniqueKey

    if ($seenKeys.ContainsKey($dedupeKey)) {
        $summaryRow.DuplicadosSaltados++
        continue
    }

    $seenKeys[$dedupeKey] = $true
    $summaryRow.Encontrados++

    $output = [ordered]@{}
    foreach ($column in $resultColumns) {
        $output[$column] = Get-FieldValue -Row $row -Name $column
    }

    $output.Categoria = $summaryRow.Categoria
    $output.X = $x
    $output.Y = $y
    $output.Z = $z
    $output.ClaveUnica = $uniqueKey
    $output.Estado = 'OK'

    $cleanRows.Add([pscustomobject] $output) | Out-Null
}

if ($cleanRows.Count -eq 0) {
    $emptyRows = @([pscustomobject] ([ordered] @{
        RunId = ''
        FechaHora = ''
        Categoria = ''
        TerminoBusqueda = ''
        NombreLugar = ''
        ZonaCiudad = ''
        X = ''
        Y = ''
        Z = ''
        URL = ''
        FuenteExtraccion = ''
        Captura = ''
        ClaveUnica = ''
        Estado = ''
        Notas = ''
    }))
    $emptyRows | Select-Object $resultColumns | Export-Csv -Path $CleanCsv -NoTypeInformation -Encoding UTF8
    (Get-Content -Path $CleanCsv | Select-Object -First 1) | Set-Content -Path $CleanCsv -Encoding UTF8
}
else {
    $cleanRows | Select-Object $resultColumns | Export-Csv -Path $CleanCsv -NoTypeInformation -Encoding UTF8
}

$summary.Values |
    ForEach-Object { [pscustomobject] $_ } |
    Sort-Object Categoria |
    Export-Csv -Path $SummaryCsv -NoTypeInformation -Encoding UTF8

Write-Host "Clean results: $CleanCsv"
Write-Host "Summary: $SummaryCsv"
