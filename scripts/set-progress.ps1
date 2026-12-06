<#
.SYNOPSIS  Update a course: progress, status, replacement, note.
.EXAMPLE   .\scripts\set-progress.ps1 -Track cs -Course cs50 -Done 5
.EXAMPLE   .\scripts\set-progress.ps1 -Track cs -Course cs50 -Add 1
.EXAMPLE   .\scripts\set-progress.ps1 -Track cs -Course cs50 -Status dropped -Note "Too slow-paced" -ReplacedBy mit-6042
#>
param(
    [Parameter(Mandatory)][string]$Track,
    [Parameter(Mandatory)][string]$Course,
    [int]$Done = -1,
    [int]$Add = 0,
    [int]$Total = -1,
    [ValidateSet('', 'in_progress', 'paused', 'done', 'dropped')][string]$Status = '',
    [string]$Note = $null,
    [string]$ReplacedBy = $null
)
. "$PSScriptRoot\common.ps1"
$f = Join-Path (Get-CoursePath $Track $Course) 'course.json'
$c = Read-Json $f
if ($Done -ge 0) { $c.done = $Done }
if ($Add -ne 0) { $c.done = [Math]::Max(0, $c.done + $Add) }
if ($Total -ge 0) { $c.total = $Total }
if ($Status) { $c.status = $Status }
if ($null -ne $Note) { $c.note = $Note }
if ($null -ne $ReplacedBy) { $c.replaced_by = $ReplacedBy }
if ($c.total -gt 0 -and $c.done -ge $c.total -and -not $Status) { $c.status = 'done' }
$c.updated = Get-Date -Format 'yyyy-MM-dd'
Write-Json $c $f
& "$PSScriptRoot\build-hub.ps1"
Write-Host "Updated $Track/$Course (status: $($c.status), $($c.done)/$($c.total))."
