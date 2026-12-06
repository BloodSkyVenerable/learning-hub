<#
.SYNOPSIS  Link a project (any GitHub repo) to a course. Projects live in their own repos.
.EXAMPLE   .\scripts\add-project.ps1 -Track backend -Course fastapi -Name "Leaderboard API" -Repo https://github.com/me/leaderboard -Summary "FastAPI + Postgres"
#>
param(
    [Parameter(Mandatory)][string]$Track,
    [Parameter(Mandatory)][string]$Course,
    [Parameter(Mandatory)][string]$Name,
    [Parameter(Mandatory)][string]$Repo,
    [string]$Summary = '',
    [ValidateSet('active', 'done', 'paused')][string]$Status = 'active'
)
. "$PSScriptRoot\common.ps1"
$f = Join-Path (Get-CoursePath $Track $Course) 'projects.json'
$list = @(Read-Json $f)
$list += [pscustomobject]@{ name = $Name; repo = $Repo; summary = $Summary; status = $Status; added = (Get-Date -Format 'yyyy-MM-dd') }
Write-Json $list $f
& "$PSScriptRoot\build-hub.ps1"
Write-Host "Project '$Name' linked to $Track/$Course."
