# Shared helpers. Dot-source: . "$PSScriptRoot\common.ps1"
$ErrorActionPreference = 'Stop'
$Root = Split-Path $PSScriptRoot -Parent
$TracksDir = Join-Path $Root 'tracks'

function Read-Json($path) {
    if (-not (Test-Path $path)) { return $null }
    $raw = Get-Content $path -Raw -Encoding UTF8
    if ([string]::IsNullOrWhiteSpace($raw)) { return $null }
    $r = ConvertFrom-Json -InputObject $raw
    if ($r -is [array]) { foreach ($i in $r) { $i } } else { $r }
}

function Write-Json($obj, $path) {
    if ($obj -is [array]) {
        $items = @($obj | ForEach-Object { ConvertTo-Json -InputObject $_ -Depth 6 })
        if ($items.Count -eq 0) { $json = '[]' } else { $json = "[`n" + ($items -join ",`n") + "`n]" }
    }
    else { $json = ConvertTo-Json -InputObject $obj -Depth 6 }
    [IO.File]::WriteAllText($path, $json, (New-Object Text.UTF8Encoding $false))
}

function Write-Text($path, $text) {
    [IO.File]::WriteAllText($path, $text, (New-Object Text.UTF8Encoding $false))
}

function Get-TrackPath($track) {
    $p = Join-Path $TracksDir $track
    if (-not (Test-Path $p)) { throw "Track '$track' not found. Create it with scripts\new-track.ps1" }
    return $p
}

function Get-CoursePath($track, $course) {
    $p = Join-Path (Join-Path (Get-TrackPath $track) 'courses') $course
    if (-not (Test-Path $p)) { throw "Course '$course' not found in track '$track'." }
    return $p
}
