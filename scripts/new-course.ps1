<#
.SYNOPSIS  Start a course/book/resource inside a track. Add whenever you start something new.
.EXAMPLE   .\scripts\new-course.ps1 -Track cs -Slug cs50 -Title "CS50" -Url https://cs50.harvard.edu -Why "Fill gaps in fundamentals" -Total 10 -Unit weeks
#>
param(
    [Parameter(Mandatory)][string]$Track,
    [Parameter(Mandatory)][string]$Slug,
    [Parameter(Mandatory)][string]$Title,
    [Parameter(Mandatory)][string]$Why,
    [string]$Url = '',
    [int]$Total = 0,
    [string]$Unit = 'lessons',
    [string[]]$AlsoIn = @()
)
. "$PSScriptRoot\common.ps1"
$cp = Join-Path (Join-Path (Get-TrackPath $Track) 'courses') $Slug
if (Test-Path $cp) { throw "Course '$Slug' already exists." }
New-Item -ItemType Directory -Force (Join-Path $cp 'notes') | Out-Null
$today = Get-Date -Format 'yyyy-MM-dd'
Write-Json ([ordered]@{
    title = $Title; url = $Url; why = $Why; status = 'in_progress'
    done = 0; total = $Total; unit = $Unit
    started = $today; updated = $today; replaced_by = ''; note = ''; also_in = @($AlsoIn)
}) (Join-Path $cp 'course.json')
Write-Json @() (Join-Path $cp 'projects.json')
Write-Text (Join-Path $cp 'notes\README.md') "# Notes: $Title`n`nAdd one markdown file per lesson or topic in this folder.`n"
& "$PSScriptRoot\build-hub.ps1"
Write-Host "Course '$Slug' created in track '$Track'."
