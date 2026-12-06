# Regenerates README.md (hub), tracks/<t>/README.md, course READMEs, status.json and blueprint SVG cards (dark + light) in assets/
# NOTE: keep this file ASCII-only (Windows PowerShell 5.1 reads BOM-less files as ANSI).
. "$PSScriptRoot\common.ps1"

$full = [string][char]0x2588
$empty = [string][char]0x2591
$icon = @{
    in_progress = [char]::ConvertFromUtf32(0x1F7E2)
    paused      = [char]::ConvertFromUtf32(0x23F8)
    done        = [char]::ConvertFromUtf32(0x2705)
    dropped     = [char]::ConvertFromUtf32(0x1F6D1)
}

# ---------- blueprint themes ----------
$themes = [ordered]@{
    dark  = @{ bg = '#0d3b73'; grid = '#ffffff'; g1 = '0.09'; g2 = '0.20'; ink = '#ffffff'; ink2 = '#bae6fd'; hatch = '#7dd3fc'; accent = '#fde68a'; empty = '0.35' }
    light = @{ bg = '#f6f9fd'; grid = '#0d3b73'; g1 = '0.07'; g2 = '0.15'; ink = '#0d3b73'; ink2 = '#3b6ea8'; hatch = '#1d5fb4'; accent = '#c2410c'; empty = '0.45' }
}
$mono = "Consolas, 'Cascadia Mono', Menlo, 'Courier New', monospace"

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

function Svg-Head($w, $h, $th) {
    $s = "<svg xmlns=`"http://www.w3.org/2000/svg`" width=`"$w`" height=`"$h`" viewBox=`"0 0 $w $h`" font-family=`"$mono`">"
    $s += "<defs>"
    $s += "<pattern id=`"s`" width=`"20`" height=`"20`" patternUnits=`"userSpaceOnUse`"><path d=`"M20 0H0V20`" fill=`"none`" stroke=`"$($th.grid)`" stroke-opacity=`"$($th.g1)`"/></pattern>"
    $s += "<pattern id=`"b`" width=`"100`" height=`"100`" patternUnits=`"userSpaceOnUse`"><path d=`"M100 0H0V100`" fill=`"none`" stroke=`"$($th.grid)`" stroke-opacity=`"$($th.g2)`"/></pattern>"
    $s += "<pattern id=`"h`" width=`"8`" height=`"8`" patternUnits=`"userSpaceOnUse`" patternTransform=`"rotate(45)`"><line x1=`"0`" y1=`"0`" x2=`"0`" y2=`"8`" stroke=`"$($th.hatch)`" stroke-width=`"3`"/></pattern>"
    $s += "</defs>"
    $s += "<rect width=`"$w`" height=`"$h`" fill=`"$($th.bg)`"/><rect width=`"$w`" height=`"$h`" fill=`"url(#s)`"/><rect width=`"$w`" height=`"$h`" fill=`"url(#b)`"/>"
    return $s
}

function New-Banner($th, $nT, $nA, $nD, $nP) {
    $s = Svg-Head 900 240 $th
    $s += "<rect x=`"14`" y=`"14`" width=`"872`" height=`"212`" fill=`"none`" stroke=`"$($th.ink)`" stroke-width=`"2`"/><rect x=`"22`" y=`"22`" width=`"856`" height=`"196`" fill=`"none`" stroke=`"$($th.ink)`" stroke-width=`"0.8`"/>"
    $s += "<text x=`"44`" y=`"84`" font-size=`"40`" font-weight=`"bold`" letter-spacing=`"7`" fill=`"$($th.ink)`">LEARNING HUB</text>"
    $s += "<text x=`"46`" y=`"110`" font-size=`"12`" letter-spacing=`"3`" fill=`"$($th.ink2)`">GENERAL ARRANGEMENT &#8212; CURRENT STUDY PLAN</text>"
    $s += "<text x=`"866`" y=`"48`" text-anchor=`"end`" font-size=`"10`" letter-spacing=`"2`" fill=`"$($th.ink2)`">REV $(Get-Date -Format 'yyyy-MM-dd')</text>"
    $s += "<text x=`"866`" y=`"63`" text-anchor=`"end`" font-size=`"10`" letter-spacing=`"2`" fill=`"$($th.ink2)`">SHEET 1 OF 1</text>"
    $s += "<rect x=`"40`" y=`"148`" width=`"820`" height=`"56`" fill=`"none`" stroke=`"$($th.ink)`" stroke-width=`"1.2`"/>"
    $s += "<path d=`"M245 148V204M450 148V204M655 148V204`" stroke=`"$($th.ink)`" stroke-width=`"0.8`"/>"
    $cells = @(@('TRACKS', $nT), @('LEARNING NOW', $nA), @('FINISHED', $nD), @('PROJECTS', $nP))
    $x = 40
    foreach ($c in $cells) {
        $s += "<text x=`"$($x + 14)`" y=`"168`" font-size=`"10`" letter-spacing=`"2`" fill=`"$($th.ink2)`">$($c[0])</text>"
        $s += "<text x=`"$($x + 14)`" y=`"194`" font-size=`"24`" font-weight=`"bold`" fill=`"$($th.ink)`">$($c[1])</text>"
        $x += 205
    }
    $s += "</svg>"
    return $s
}

function New-CourseCard($th, $fig, $trackTitle, $c) {
    $pct = Get-Pct $c
    $s = Svg-Head 820 150 $th
    $s += "<rect x=`"6`" y=`"6`" width=`"808`" height=`"138`" fill=`"none`" stroke=`"$($th.ink)`" stroke-width=`"1.5`"/>"
    $label = "FIG. $fig  &#8212;  " + (Esc (Cut $c.title.ToUpper() 58)) + "  [" + (Esc (Cut $trackTitle.ToUpper() 18)) + "]"
    $s += "<text x=`"30`" y=`"30`" font-size=`"11`" letter-spacing=`"2`" fill=`"$($th.ink)`">$label</text>"
    if ($null -ne $pct) {
        $fw = [Math]::Round(620 * $pct / 100)
        $s += "<rect x=`"30`" y=`"62`" width=`"620`" height=`"28`" fill=`"none`" stroke=`"$($th.ink)`" stroke-width=`"1.5`"/>"
        if ($fw -gt 0) { $s += "<rect x=`"30`" y=`"62`" width=`"$fw`" height=`"28`" fill=`"url(#h)`" stroke=`"$($th.hatch)`" stroke-width=`"1.5`"/>" }
        $fx = 30 + $fw
        if ($fx -le 480) {
            $s += "<path d=`"M$fx 62L$($fx + 16) 46H$($fx + 54)`" fill=`"none`" stroke=`"$($th.accent)`"/><circle cx=`"$fx`" cy=`"62`" r=`"3`" fill=`"$($th.accent)`"/>"
            $s += "<text x=`"$($fx + 60)`" y=`"50`" font-size=`"12`" letter-spacing=`"2`" fill=`"$($th.accent)`">$pct% COMPLETE</text>"
        } else {
            $s += "<path d=`"M$fx 62L$($fx - 16) 46H$($fx - 54)`" fill=`"none`" stroke=`"$($th.accent)`"/><circle cx=`"$fx`" cy=`"62`" r=`"3`" fill=`"$($th.accent)`"/>"
            $s += "<text x=`"$($fx - 60)`" y=`"50`" text-anchor=`"end`" font-size=`"12`" letter-spacing=`"2`" fill=`"$($th.accent)`">$pct% COMPLETE</text>"
        }
        $s += "<line x1=`"30`" y1=`"112`" x2=`"650`" y2=`"112`" stroke=`"$($th.ink2)`"/><path d=`"M30 106V118M650 106V118`" stroke=`"$($th.ink2)`"/><path d=`"M30 112l9-4v8zM650 112l-9-4v8z`" fill=`"$($th.ink2)`"/>"
        $s += "<rect x=`"290`" y=`"103`" width=`"100`" height=`"18`" fill=`"$($th.bg)`"/><text x=`"340`" y=`"116`" text-anchor=`"middle`" font-size=`"11`" letter-spacing=`"2`" fill=`"$($th.ink2)`">$($c.total) $(Esc ($c.unit.ToUpper()))</text>"
        $s += "<text x=`"790`" y=`"92`" text-anchor=`"end`" font-size=`"40`" font-weight=`"bold`" fill=`"$($th.ink)`">$pct%</text>"
        $s += "<text x=`"790`" y=`"110`" text-anchor=`"end`" font-size=`"10`" letter-spacing=`"1`" fill=`"$($th.ink2)`">$($c.done) / $($c.total) $(Esc ($c.unit.ToUpper()))</text>"
    } else {
        $s += "<rect x=`"30`" y=`"62`" width=`"620`" height=`"28`" fill=`"none`" stroke=`"$($th.ink)`" stroke-width=`"1.5`" stroke-dasharray=`"6 4`" stroke-opacity=`"$($th.empty)`"/>"
        $s += "<text x=`"340`" y=`"81`" text-anchor=`"middle`" font-size=`"11`" letter-spacing=`"2`" fill=`"$($th.ink2)`">NO TOTAL SET</text>"
        $s += "<text x=`"790`" y=`"92`" text-anchor=`"end`" font-size=`"40`" font-weight=`"bold`" fill=`"$($th.ink)`">$($c.done)</text>"
        $s += "<text x=`"790`" y=`"110`" text-anchor=`"end`" font-size=`"10`" letter-spacing=`"1`" fill=`"$($th.ink2)`">$(Esc ($c.unit.ToUpper())) LOGGED</text>"
    }
    $s += "<text x=`"30`" y=`"136`" font-size=`"10.5`" fill=`"$($th.ink2)`">NOTE: $(Esc (Cut $c.why 100))</text>"
    $s += "</svg>"
    return $s
}

function New-TrackCard($th, $t, $stats) {
    $s = Svg-Head 420 170 $th
    $s += "<rect x=`"6`" y=`"6`" width=`"408`" height=`"158`" fill=`"none`" stroke=`"$($th.ink)`" stroke-width=`"1.5`"/>"
    $s += "<text x=`"24`" y=`"36`" font-size=`"15`" font-weight=`"bold`" letter-spacing=`"2`" fill=`"$($th.ink)`">$(Esc (Cut $t.title.ToUpper() 24))</text>"
    $s += "<text x=`"24`" y=`"54`" font-size=`"10.5`" fill=`"$($th.ink2)`">$(Esc (Cut $t.goal 50))</text>"
    # section-view dial
    $cx = 340; $cy = 86; $r = 38
    $s += "<path d=`"M$($cx - 52) ${cy}H$($cx + 52)M$cx $($cy - 52)V$($cy + 52)`" stroke=`"$($th.ink2)`" stroke-dasharray=`"8 3 2 3`"/>"
    if ($stats.pct -ge 100) {
        $s += "<circle cx=`"$cx`" cy=`"$cy`" r=`"$r`" fill=`"url(#h)`" stroke=`"$($th.hatch)`" stroke-width=`"1.5`"/>"
    } elseif ($stats.pct -gt 0) {
        $ang = 2 * [Math]::PI * $stats.pct / 100
        $ex = [Math]::Round($cx + $r * [Math]::Sin($ang), 1); $ey = [Math]::Round($cy - $r * [Math]::Cos($ang), 1)
        $large = 0; if ($ang -gt [Math]::PI) { $large = 1 }
        $s += "<path d=`"M$cx $cy L$cx $($cy - $r) A$r $r 0 $large 1 $ex $ey Z`" fill=`"url(#h)`" stroke=`"$($th.hatch)`" stroke-width=`"1.5`"/>"
    }
    $s += "<circle cx=`"$cx`" cy=`"$cy`" r=`"$r`" fill=`"none`" stroke=`"$($th.ink)`" stroke-width=`"1.5`"/>"
    $s += "<text x=`"$cx`" y=`"152`" text-anchor=`"middle`" font-size=`"13`" letter-spacing=`"2`" fill=`"$($th.accent)`">$($stats.pct)% DONE</text>"
    # mini title block
    $s += "<rect x=`"24`" y=`"84`" width=`"220`" height=`"56`" fill=`"none`" stroke=`"$($th.ink)`" stroke-width=`"1.2`"/><path d=`"M97 84V140M170 84V140`" stroke=`"$($th.ink)`" stroke-width=`"0.8`"/>"
    $cells = @(@('LEARNING', $stats.active), @('FINISHED', $stats.done), @('PROJECTS', $stats.projects))
    $x = 24
    foreach ($c in $cells) {
        $s += "<text x=`"$($x + 10)`" y=`"102`" font-size=`"9`" letter-spacing=`"1`" fill=`"$($th.ink2)`">$($c[0])</text>"
        $s += "<text x=`"$($x + 10)`" y=`"128`" font-size=`"22`" font-weight=`"bold`" fill=`"$($th.ink)`">$($c[1])</text>"
        $x += 73
    }
    $s += "</svg>"
    return $s
}

function Save-Themed($name, $scriptBlock) {
    foreach ($k in $themes.Keys) {
        $svg = & $scriptBlock $themes[$k]
        Write-Text (Join-Path $assets "$name-$k.svg") $svg
    }
}

function Pic($prefix, $name, $alt, $width, $link) {
    $w = ''
    if ($width) { $w = " width=`"$width`"" }
    $p = "<picture><source media=`"(prefers-color-scheme: dark)`" srcset=`"$prefix/$name-dark.svg`"><img src=`"$prefix/$name-light.svg`" alt=`"$(Esc $alt)`"$w></picture>"
    if ($link) { return "<a href=`"$link`">$p</a>" }
    return $p
}

# ---- gather data ----
$assets = Join-Path $Root 'assets'
New-Item -ItemType Directory -Force $assets | Out-Null
Get-ChildItem $assets -Filter *.svg -ErrorAction SilentlyContinue | Remove-Item -Force

$tracks = @()
$allProjects = @()
$allCourses = @()
$fig = 0

foreach ($td in (Get-ChildItem $TracksDir -Directory -ErrorAction SilentlyContinue)) {
    $t = Read-Json (Join-Path $td.FullName 'track.json')
    if (-not $t) { continue }
    $courses = @()
    $nProj = 0
    $cdir = Join-Path $td.FullName 'courses'
    foreach ($cd in (Get-ChildItem $cdir -Directory -ErrorAction SilentlyContinue)) {
        $c = Read-Json (Join-Path $cd.FullName 'course.json')
        if (-not $c) { continue }
        $fig++
        $projects = @(Read-Json (Join-Path $cd.FullName 'projects.json'))
        $nProj += $projects.Count
        $notes = @(Get-ChildItem (Join-Path $cd.FullName 'notes') -Filter *.md -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'README.md' })
        $cardName = "course-$($t.name)-$($cd.Name)"
        $figN = $fig
        Save-Themed $cardName { param($th) New-CourseCard $th $figN $t.title $c }
        $obj = [pscustomobject]@{ track = $t.name; trackTitle = $t.title; slug = $cd.Name; c = $c; projects = $projects; notes = $notes.Count; card = $cardName }
        $courses += $obj
        $allCourses += $obj
        foreach ($p in $projects) {
            $allProjects += [pscustomobject]@{ track = $t.name; course = $cd.Name; courseTitle = $c.title; p = $p }
        }
        # course README
        $md = (Pic '../../../../assets' $cardName $c.title '100%' $null) + "`n`n"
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
    $trackCard = "track-$($t.name)"
    Save-Themed $trackCard { param($th) New-TrackCard $th $t $stats }

    $md = (Pic '../../assets' $trackCard $t.title $null $null) + "`n`n# $($t.title)`n`n"
    if ($t.goal) { $md += "**Goal:** $($t.goal)`n`n" }
    $md += "## Currently learning`n`n"
    if ($active.Count -gt 0) {
        foreach ($a in $active) { $md += (Pic '../../assets' $a.card $a.c.title '100%' "courses/$($a.slug)/") + "`n`n" }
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
$nTracks = $tracks.Count
$nProjects = $allProjects.Count
Save-Themed 'banner' { param($th) New-Banner $th $nTracks $nActive $nDone $nProjects }

# ---- Hub README ----
$md = "<p align=`"center`">" + (Pic 'assets' 'banner' 'Learning Hub' '100%' $null) + "</p>`n`n"
$md += "## Now learning`n`n"
$now = @($allCourses | Where-Object { $_.c.status -eq 'in_progress' } | Sort-Object { $_.c.updated } -Descending)
if ($now.Count -gt 0) {
    foreach ($n in $now) { $md += (Pic 'assets' $n.card $n.c.title '100%' "tracks/$($n.track)/courses/$($n.slug)/") + "`n`n" }
} else { $md += "_Nothing yet. Start with ``scripts\new-track.ps1`` then ``scripts\new-course.ps1``._`n" }

$md += "`n## Tracks`n`n"
if ($tracks.Count -gt 0) {
    $md += "<p>`n"
    foreach ($tr in $tracks) { $md += (Pic 'assets' $tr.card $tr.t.title '49%' "tracks/$($tr.t.name)/") + "`n" }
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
