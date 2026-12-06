# Regenerates README.md (hub), tracks/<t>/README.md, course READMEs, status.json and SVG cards in assets/
. "$PSScriptRoot\common.ps1"

$full = [string][char]0x2588
$empty = [string][char]0x2591
$icon = @{
    in_progress = [char]::ConvertFromUtf32(0x1F7E2)
    paused      = [char]::ConvertFromUtf32(0x23F8)
    done        = [char]::ConvertFromUtf32(0x2705)
    dropped     = [char]::ConvertFromUtf32(0x1F6D1)
}
$palette = @(
    @('#22d3ee', '#3b82f6'),
    @('#a78bfa', '#ec4899'),
    @('#fbbf24', '#f97316'),
    @('#34d399', '#06b6d4'),
    @('#f472b6', '#8b5cf6')
)

function Get-Bar($c) {
    if ($c.total -gt 0) {
        $pct = [int][Math]::Round(100 * $c.done / $c.total)
        $n = [int][Math]::Round($pct / 10)
        return ("$($full * $n)$($empty * (10 - $n)) $pct% ($($c.done)/$($c.total) $($c.unit))")
    }
    if ($c.done -gt 0) { return "$($c.done) $($c.unit) done" }
    return 'no progress tracked'
}
function Get-Pct($c) { if ($c.total -gt 0) { return [int][Math]::Min(100, [Math]::Round(100 * $c.done / $c.total)) } else { return $null } }
function Esc($s) { [Security.SecurityElement]::Escape([string]$s) }
function Cut($s, $n) { $s = [string]$s; if ($s.Length -gt $n) { return $s.Substring(0, $n - 3) + '...' } else { return $s } }
function Get-Colors($name) {
    $sum = 0; foreach ($ch in $name.ToCharArray()) { $sum += [int]$ch }
    return $palette[$sum % $palette.Count]
}
function Svg-Open($w, $h, $c1, $c2) {
    return "<svg xmlns=`"http://www.w3.org/2000/svg`" width=`"$w`" height=`"$h`" viewBox=`"0 0 $w $h`" font-family=`"Segoe UI, Helvetica, Arial, sans-serif`"><defs><linearGradient id=`"g`" x1=`"0`" y1=`"0`" x2=`"1`" y2=`"0`"><stop offset=`"0`" stop-color=`"$c1`"/><stop offset=`"1`" stop-color=`"$c2`"/></linearGradient></defs>"
}

function New-CourseCard($tr, $c, $colors) {
    $c1 = $colors[0]; $c2 = $colors[1]
    $pct = Get-Pct $c
    $s = Svg-Open 820 130 $c1 $c2
    $s += "<rect x=`"0.5`" y=`"0.5`" width=`"819`" height=`"129`" rx=`"14`" fill=`"#0d1117`" stroke=`"#30363d`"/>"
    $s += "<rect x=`"0`" y=`"0`" width=`"8`" height=`"130`" rx=`"4`" fill=`"url(#g)`"/>"
    $s += "<text x=`"32`" y=`"38`" font-size=`"21`" font-weight=`"700`" fill=`"#f0f6fc`">$(Esc (Cut $c.title 62))</text>"
    $s += "<text x=`"32`" y=`"60`" font-size=`"12.5`" font-weight=`"600`" letter-spacing=`"1`" fill=`"$c1`">$(Esc ($tr.ToUpper())) &#183; $(Esc ($c.status.ToUpper().Replace('_',' ')))</text>"
    if ($null -ne $pct) {
        $bw = [Math]::Round(620 * $pct / 100)
        $s += "<rect x=`"32`" y=`"76`" width=`"620`" height=`"14`" rx=`"7`" fill=`"#21262d`"/>"
        if ($bw -gt 0) { $s += "<rect x=`"32`" y=`"76`" width=`"$([Math]::Max(14,$bw))`" height=`"14`" rx=`"7`" fill=`"url(#g)`"/>" }
        $s += "<text x=`"690`" y=`"90`" font-size=`"24`" font-weight=`"700`" fill=`"#f0f6fc`">$pct%</text>"
        $s += "<text x=`"690`" y=`"108`" font-size=`"12`" fill=`"#8b949e`">$($c.done)/$($c.total) $(Esc $c.unit)</text>"
    } else {
        $s += "<text x=`"32`" y=`"90`" font-size=`"15`" fill=`"#c9d1d9`">$($c.done) $(Esc $c.unit) done</text>"
    }
    $s += "<text x=`"32`" y=`"116`" font-size=`"13`" fill=`"#8b949e`">$(Esc (Cut $c.why 100))</text>"
    $s += "</svg>"
    return $s
}

function New-TrackCard($t, $stats, $colors) {
    $c1 = $colors[0]; $c2 = $colors[1]
    $circ = 2 * [Math]::PI * 40
    $arc = [Math]::Round($circ * $stats.pct / 100, 1)
    $s = Svg-Open 420 150 $c1 $c2
    $s += "<rect x=`"0.5`" y=`"0.5`" width=`"419`" height=`"149`" rx=`"14`" fill=`"#0d1117`" stroke=`"#30363d`"/>"
    $s += "<rect x=`"28`" y=`"20`" width=`"36`" height=`"4`" rx=`"2`" fill=`"url(#g)`"/>"
    $s += "<text x=`"28`" y=`"48`" font-size=`"20`" font-weight=`"700`" fill=`"#f0f6fc`">$(Esc (Cut $t.title 26))</text>"
    $s += "<text x=`"28`" y=`"68`" font-size=`"12`" fill=`"#8b949e`">$(Esc (Cut $t.goal 46))</text>"
    $s += "<circle cx=`"350`" cy=`"68`" r=`"40`" fill=`"none`" stroke=`"#21262d`" stroke-width=`"9`"/>"
    if ($arc -gt 0) { $s += "<circle cx=`"350`" cy=`"68`" r=`"40`" fill=`"none`" stroke=`"url(#g)`" stroke-width=`"9`" stroke-linecap=`"round`" stroke-dasharray=`"$arc $([Math]::Round($circ,1))`" transform=`"rotate(-90 350 68)`"/>" }
    $s += "<text x=`"350`" y=`"74`" font-size=`"17`" font-weight=`"700`" fill=`"#f0f6fc`" text-anchor=`"middle`">$($stats.pct)%</text>"
    $s += "<text x=`"28`" y=`"114`" font-size=`"24`" font-weight=`"700`" fill=`"$c1`">$($stats.active)</text><text x=`"28`" y=`"134`" font-size=`"11`" fill=`"#8b949e`">LEARNING</text>"
    $s += "<text x=`"128`" y=`"114`" font-size=`"24`" font-weight=`"700`" fill=`"$c1`">$($stats.done)</text><text x=`"128`" y=`"134`" font-size=`"11`" fill=`"#8b949e`">FINISHED</text>"
    $s += "<text x=`"228`" y=`"114`" font-size=`"24`" font-weight=`"700`" fill=`"$c1`">$($stats.projects)</text><text x=`"228`" y=`"134`" font-size=`"11`" fill=`"#8b949e`">PROJECTS</text>"
    $s += "</svg>"
    return $s
}

function New-Banner($nTracks, $nActive, $nProjects, $nDone) {
    $s = "<svg xmlns=`"http://www.w3.org/2000/svg`" width=`"900`" height=`"220`" viewBox=`"0 0 900 220`" font-family=`"Segoe UI, Helvetica, Arial, sans-serif`"><defs><linearGradient id=`"bg`" x1=`"0`" y1=`"0`" x2=`"1`" y2=`"1`"><stop offset=`"0`" stop-color=`"#0f172a`"/><stop offset=`"0.6`" stop-color=`"#1e1b4b`"/><stop offset=`"1`" stop-color=`"#312e81`"/></linearGradient><linearGradient id=`"tx`" x1=`"0`" y1=`"0`" x2=`"1`" y2=`"0`"><stop offset=`"0`" stop-color=`"#22d3ee`"/><stop offset=`"1`" stop-color=`"#a78bfa`"/></linearGradient></defs>"
    $s += "<rect width=`"900`" height=`"220`" rx=`"18`" fill=`"url(#bg)`"/>"
    $s += "<circle cx=`"800`" cy=`"40`" r=`"120`" fill=`"#a78bfa`" opacity=`"0.12`"/><circle cx=`"860`" cy=`"190`" r=`"90`" fill=`"#22d3ee`" opacity=`"0.12`"/><circle cx=`"700`" cy=`"210`" r=`"50`" fill=`"#ec4899`" opacity=`"0.10`"/>"
    $s += "<text x=`"48`" y=`"90`" font-size=`"50`" font-weight=`"800`" fill=`"url(#tx)`">Learning Hub</text>"
    $s += "<text x=`"50`" y=`"122`" font-size=`"18`" fill=`"#c7d2fe`">What I'm learning, why, and what I've built.</text>"
    $chips = @(@($nTracks, 'tracks'), @($nActive, 'learning now'), @($nDone, 'finished'), @($nProjects, 'projects'))
    $x = 48
    foreach ($ch in $chips) {
        $s += "<rect x=`"$x`" y=`"152`" width=`"150`" height=`"44`" rx=`"12`" fill=`"#ffffff`" opacity=`"0.08`"/>"
        $s += "<text x=`"$($x + 16)`" y=`"181`"><tspan font-size=`"22`" font-weight=`"700`" fill=`"#ffffff`">$($ch[0])</tspan><tspan font-size=`"13`" fill=`"#c7d2fe`"> $($ch[1])</tspan></text>"
        $x += 164
    }
    $s += "</svg>"
    return $s
}

# ---- gather data ----
$assets = Join-Path $Root 'assets'
New-Item -ItemType Directory -Force $assets | Out-Null
Get-ChildItem $assets -Filter *.svg -ErrorAction SilentlyContinue | Remove-Item -Force

$tracks = @()
$allProjects = @()
$allCourses = @()

foreach ($td in (Get-ChildItem $TracksDir -Directory -ErrorAction SilentlyContinue)) {
    $t = Read-Json (Join-Path $td.FullName 'track.json')
    if (-not $t) { continue }
    $colors = Get-Colors $t.name
    $courses = @()
    $nProj = 0
    $cdir = Join-Path $td.FullName 'courses'
    foreach ($cd in (Get-ChildItem $cdir -Directory -ErrorAction SilentlyContinue)) {
        $c = Read-Json (Join-Path $cd.FullName 'course.json')
        if (-not $c) { continue }
        $projects = @(Read-Json (Join-Path $cd.FullName 'projects.json'))
        $nProj += $projects.Count
        $notes = @(Get-ChildItem (Join-Path $cd.FullName 'notes') -Filter *.md -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'README.md' })
        $cardName = "course-$($t.name)-$($cd.Name).svg"
        Write-Text (Join-Path $assets $cardName) (New-CourseCard $t.title $c $colors)
        $obj = [pscustomobject]@{ track = $t.name; trackTitle = $t.title; slug = $cd.Name; c = $c; projects = $projects; notes = $notes.Count; card = $cardName }
        $courses += $obj
        $allCourses += $obj
        foreach ($p in $projects) {
            $allProjects += [pscustomobject]@{ track = $t.name; course = $cd.Name; courseTitle = $c.title; p = $p }
        }
        # course README
        $md = "![progress](../../../../assets/$cardName)`n`n"
        $md += "# $($c.title)`n`n"
        $md += "$($icon[$c.status]) **Status:** $($c.status) | **Started:** $($c.started) | **Updated:** $($c.updated)`n`n"
        if ($c.url) { $md += "**Link:** $($c.url)`n`n" }
        $md += "**Why I'm taking it:** $($c.why)`n`n**Progress:** ``$(Get-Bar $c)```n`n"
        if ($c.note) { $md += "> **Note:** $($c.note)`n`n" }
        if ($c.replaced_by) { $md += "**Replaced by:** $($c.replaced_by)`n`n" }
        $md += "## Projects`n`n"
        if ($projects.Count -gt 0) { foreach ($p in $projects) { $md += "- [$($p.name)]($($p.repo)) ($($p.status)): $($p.summary)`n" } } else { $md += "_None yet._`n" }
        $md += "`n## Notes`n`n[Open notes folder](notes/) ($($notes.Count) note files)`n"
        Write-Text (Join-Path $cd.FullName 'README.md') $md
    }

    $active = @($courses | Where-Object { $_.c.status -eq 'in_progress' })
    $done = @($courses | Where-Object { $_.c.status -eq 'done' })
    $others = @($courses | Where-Object { $_.c.status -ne 'in_progress' })

    # overall % of track: average over in-progress/done courses that have a total (done counts 100)
    $vals = @()
    foreach ($x in ($courses | Where-Object { $_.c.status -in 'in_progress', 'done' })) {
        if ($x.c.status -eq 'done') { $vals += 100 } else { $pc = Get-Pct $x.c; if ($null -ne $pc) { $vals += $pc } }
    }
    $trackPct = 0
    if ($vals.Count -gt 0) { $trackPct = [int][Math]::Round(($vals | Measure-Object -Average).Average) }
    $stats = [pscustomobject]@{ pct = $trackPct; active = $active.Count; done = $done.Count; projects = $nProj }
    $trackCard = "track-$($t.name).svg"
    Write-Text (Join-Path $assets $trackCard) (New-TrackCard $t $stats $colors)

    $md = "![track](../../assets/$trackCard)`n`n# $($t.title)`n`n"
    if ($t.goal) { $md += "**Goal:** $($t.goal)`n`n" }
    $md += "## Currently learning`n`n"
    if ($active.Count -gt 0) {
        foreach ($a in $active) { $md += "[![$($a.c.title)](../../assets/$($a.card))](courses/$($a.slug)/)`n`n" }
    } else { $md += "_Nothing in progress._`n" }
    if ($others.Count -gt 0) {
        $md += "`n## Paused, finished and dropped`n`n| Course | Status | Note |`n|---|---|---|`n"
        foreach ($o in $others) { $md += "| [$($o.c.title)](courses/$($o.slug)/) | $($icon[$o.c.status]) $($o.c.status) | $($o.c.note) |`n" }
    }
    Write-Text (Join-Path $td.FullName 'README.md') $md

    $status = [ordered]@{
        track = $t.name; title = $t.title; updated = (Get-Date -Format 'yyyy-MM-dd'); percent = $trackPct
        courses = @($courses | ForEach-Object { [ordered]@{ slug = $_.slug; title = $_.c.title; status = $_.c.status; percent = (Get-Pct $_.c); why = $_.c.why } })
    }
    Write-Json $status (Join-Path $td.FullName 'status.json')
    $tracks += [pscustomobject]@{ t = $t; courses = $courses; active = $active.Count; done = $done.Count; card = $trackCard }
}

$nActive = @($allCourses | Where-Object { $_.c.status -eq 'in_progress' }).Count
$nDone = @($allCourses | Where-Object { $_.c.status -eq 'done' }).Count
Write-Text (Join-Path $assets 'banner.svg') (New-Banner $tracks.Count $nActive $allProjects.Count $nDone)

# ---- Hub README ----
$md = "<p align=`"center`"><img src=`"assets/banner.svg`" alt=`"Learning Hub`" width=`"100%`"></p>`n`n"
$md += "## Now learning`n`n"
$now = @($allCourses | Where-Object { $_.c.status -eq 'in_progress' } | Sort-Object { $_.c.updated } -Descending)
if ($now.Count -gt 0) {
    foreach ($n in $now) { $md += "[![$($n.c.title)](assets/$($n.card))](tracks/$($n.track)/courses/$($n.slug)/)`n`n" }
} else { $md += "_Nothing yet. Start with ``scripts\new-track.ps1`` then ``scripts\new-course.ps1``._`n" }

$md += "`n## Tracks`n`n"
if ($tracks.Count -gt 0) {
    $md += "<p>`n"
    foreach ($tr in $tracks) { $md += "<a href=`"tracks/$($tr.t.name)/`"><img src=`"assets/$($tr.card)`" alt=`"$(Esc $tr.t.title)`" width=`"49%`"></a>`n" }
    $md += "</p>`n"
} else { $md += "_No tracks yet._`n" }

$md += "`n## Recent projects`n`n"
$recent = @($allProjects | Sort-Object { $_.p.added } -Descending | Select-Object -First 8)
if ($recent.Count -gt 0) {
    $md += "| Project | From course | Status | Added |`n|---|---|---|---|`n"
    foreach ($r in $recent) { $md += "| [$($r.p.name)]($($r.p.repo)): $($r.p.summary) | [$($r.courseTitle)](tracks/$($r.track)/courses/$($r.course)/) | $($r.p.status) | $($r.p.added) |`n" }
} else { $md += "_No projects linked yet._`n" }

$arch = @($allCourses | Where-Object { $_.c.status -in 'paused', 'done', 'dropped' })
if ($arch.Count -gt 0) {
    $md += "`n## Paused, finished and dropped`n`n| Course | Track | Status | Note |`n|---|---|---|---|`n"
    foreach ($a in $arch) { $md += "| [$($a.c.title)](tracks/$($a.track)/courses/$($a.slug)/) | $($a.trackTitle) | $($icon[$a.c.status]) $($a.c.status) | $($a.c.note) |`n" }
}
$md += "`n---`n<sub>Auto-generated by ``scripts/build-hub.ps1`` on $(Get-Date -Format 'yyyy-MM-dd'). New here? Read the [full guide](docs/GUIDE.md).</sub>`n"
Write-Text (Join-Path $Root 'README.md') $md
Write-Host 'Hub rebuilt.'
