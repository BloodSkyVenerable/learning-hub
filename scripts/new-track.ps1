<#
.SYNOPSIS  Create a new track (area of learning). Tracks start empty.
.EXAMPLE   .\scripts\new-track.ps1 -Name cs -Title "Computer Science" -Goal "Solid CS foundations"
#>
param(
    [Parameter(Mandatory)][string]$Name,
    [Parameter(Mandatory)][string]$Title,
    [string]$Goal = ''
)
. "$PSScriptRoot\common.ps1"
$p = Join-Path $TracksDir $Name
if (Test-Path $p) { throw "Track '$Name' already exists." }
New-Item -ItemType Directory -Force (Join-Path $p 'courses') | Out-Null
Write-Json ([ordered]@{ name = $Name; title = $Title; goal = $Goal; created = (Get-Date -Format 'yyyy-MM-dd') }) (Join-Path $p 'track.json')
& "$PSScriptRoot\build-hub.ps1"
Write-Host "Track '$Name' created."
