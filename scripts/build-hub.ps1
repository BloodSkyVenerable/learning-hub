# RETRO BRANCH: "Quest log" pixel design.
# Regenerates README.md (hub), tracks/<t>/README.md, course READMEs, status.json and SVG cards in assets/
# XP rule: every progress step (course "done" count) = 10 XP. Player level = 1 + total XP / 500. Guild level = 1 + track XP / 200.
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
$statusLabel = @{ in_progress = 'ACTIVE QUEST'; paused = 'ON HOLD'; done = 'CLEARED'; dropped = 'ABANDONED' }
$palette = @('#ffd23f', '#2dd4bf', '#ff3d7f', '#a78bfa')
$XP_PER_STEP = 10
$XP_PER_LEVEL = 500
$XP_PER_GUILD_LEVEL = 200
$mono = "'Courier New', Consolas, Menlo, monospace"
$stars = @(@(80, 40, 3), @(300, 24, 3), @(520, 60, 3), @(700, 30, 3), @(820, 90, 3), @(620, 22, 2), @(180, 16, 2), @(440, 14, 2), @(860, 20, 2))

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
function Get-Color($name) {
    $sum = 0; foreach ($ch in $name.ToCharArray()) { $sum += [int]$ch }
    return $palette[$sum % $palette.Count]
}

function Svg-Head($w, $h) {
    $s = "<svg xmlns=`"http://www.w3.org/2000/svg`" width=`"$w`" height=`"$h`" viewBox=`"0 0 $w $h`" font-family=`"$mono`" shape-rendering=`"crispEdges`">"
    $s += "<rect width=`"$w`" height=`"$h`" fill=`"#1b1035`"/>"
    foreach ($st in $stars) { if ($st[0] -lt $w -and $st[1] -lt $h) { $s += "<rect x=`"$($st[0])`" y=`"$($st[1])`" width=`"$($st[2])`" height=`"$($st[2])`" fill=`"#ffffff`" opacity=`"0.45`"/>" } }
    return $s
}
function Pixel-Box($x, $y, $w, $h, $col) {
    return "<rect x=`"$x`" y=`"$y`" width=`"$w`" height=`"$h`" fill=`"$col`"/><rect x=`"$($x + 4)`" y=`"$($y + 4)`" width=`"$($w - 8)`" height=`"$($h - 8)`" fill=`"#241647`"/>"
}
function Segs($x, $y, $n, $filled, $sw, $gap, $h, $col) {
    $s = ''
    for ($i = 0; $i -lt $n; $i++) {
        $fill = '#3b2a66'; if ($i -lt $filled) { $fill = $col }
        $s += "<rect x=`"$($x + $i * ($sw + $gap))`" y=`"$y`" width=`"$sw`" height=`"$h`" fill=`"$fill`"/>"
    }
    return $s
}
function Get-Level($xp) { return 1 + [int][Math]::Floor($xp / $XP_PER_LEVEL) }

function New-Banner($nT, $nQ, $nC, $nL, $xp) {
    $lv = Get-Level $xp
    $into = $xp % $XP_PER_LEVEL
    $filled = [int][Math]::Floor($into * 20 / $XP_PER_LEVEL)
    $s = Svg-Head 900 190
    $s += "<text x=`"43`" y=`"73`" font-size=`"44`" font-weight=`"bold`" fill=`"#ff3d7f`">QUEST LOG</text>"
    $s += "<text x=`"40`" y=`"70`" font-size=`"44`" font-weight=`"bold`" fill=`"#ffd23f`">QUEST LOG</text>"
    $s += "<rect x=`"716`" y=`"30`" width=`"144`" height=`"46`" fill=`"#ffd23f`"/><rect x=`"720`" y=`"34`" width=`"136`" height=`"38`" fill=`"#1b1035`"/>"
    $s += "<text x=`"788`" y=`"61`" text-anchor=`"middle`" font-size=`"22`" font-weight=`"bold`" fill=`"#ffd23f`">LV $('{0:00}' -f $lv)</text>"
    $s += "<text x=`"40`" y=`"112`" font-size=`"13`" fill=`"#a78bfa`">XP $into / $XP_PER_LEVEL</text>"
    $s += (Segs 200 100 20 $filled 24 4 14 '#2dd4bf')
    $s += "<text x=`"40`" y=`"168`"><tspan font-size=`"24`" font-weight=`"bold`" fill=`"#ffd23f`">$nT</tspan><tspan font-size=`"13`" fill=`"#a78bfa`"> GUILDS</tspan></text>"
    $s += "<text x=`"230`" y=`"168`"><tspan font-size=`"24`" font-weight=`"bold`" fill=`"#2dd4bf`">$nQ</tspan><tspan font-size=`"13`" fill=`"#a78bfa`"> ACTIVE QUESTS</tspan></text>"
    $s += "<text x=`"490`" y=`"168`"><tspan font-size=`"24`" font-weight=`"bold`" fill=`"#ff3d7f`">$nC</tspan><tspan font-size=`"13`" fill=`"#a78bfa`"> CLEARED</tspan></text>"
    $s += "<text x=`"660`" y=`"168`"><tspan font-size=`"24`" font-weight=`"bold`" fill=`"#a78bfa`">$nL</tspan><tspan font-size=`"13`" fill=`"#a78bfa`"> LOOT</tspan></text>"
    $s += "<text x=`"860`" y=`"112`" text-anchor=`"end`" font-size=`"13`" fill=`"#a78bfa`">TOTAL $xp XP</text>"
    $s += "</svg>"
    return $s
}

function New-CourseCard($trackTitle, $trackName, $c) {
    $col = Get-Color $trackName
    $pct = Get-Pct $c
    $xp = [int]$c.done * $XP_PER_STEP
    $s = Svg-Head 820 130
    $s += (Pixel-Box 0 0 820 130 $col)
    $s += "<text x=`"28`" y=`"36`" font-size=`"18`" font-weight=`"bold`" fill=`"#ffffff`">&#9733; $(Esc (Cut $c.title.ToUpper() 56))</text>"
    $s += "<text x=`"792`" y=`"22`" text-anchor=`"end`" font-size=`"10`" font-weight=`"bold`" fill=`"$col`">$($statusLabel[$c.status])</text>"
    $s += "<text x=`"28`" y=`"58`" font-size=`"12`" fill=`"#a78bfa`">GUILD: $(Esc (Cut $trackTitle.ToUpper() 30))</text>"
    $s += "<text x=`"28`" y=`"78`" font-size=`"12`" fill=`"#a78bfa`">OBJECTIVE: $(Esc (Cut $c.why 84))</text>"
    if ($null -ne $pct) {
        $filled = [int][Math]::Floor($pct / 10)
        $s += (Segs 28 92 10 $filled 52 4 18 $col)
        $s += "<text x=`"792`" y=`"108`" text-anchor=`"end`" font-size=`"15`" font-weight=`"bold`" fill=`"$col`">$($c.done)/$($c.total)  +$xp XP</text>"
        $s += "<text x=`"792`" y=`"58`" text-anchor=`"end`" font-size=`"20`" font-weight=`"bold`" fill=`"#ffffff`">$pct%</text>"
    } else {
        $s += (Segs 28 92 10 0 52 4 18 $col)
        $s += "<text x=`"792`" y=`"108`" text-anchor=`"end`" font-size=`"15`" font-weight=`"bold`" fill=`"$col`">$($c.done) $(Esc ($c.unit.ToUpper()))  +$xp XP</text>"
        $s += "<text x=`"792`" y=`"58`" text-anchor=`"end`" font-size=`"12`" fill=`"#a78bfa`">NO GOAL SET</text>"
    }
    $s += "</svg>"
    return $s
}

function New-TrackCard($t, $stats) {
    $col = Get-Color $t.name
    $lv = 1 + [int][Math]::Floor($stats.xp / $XP_PER_GUILD_LEVEL)
    $initial = $t.title.Substring(0, 1).ToUpper()
    $filled = [int][Math]::Floor($stats.pct / 10)
    $s = Svg-Head 420 150
    $s += (Pixel-Box 0 0 420 150 $col)
    $s += "<rect x=`"22`" y=`"20`" width=`"34`" height=`"34`" fill=`"$col`"/>"
    $s += "<text x=`"39`" y=`"46`" text-anchor=`"middle`" font-size=`"22`" font-weight=`"bold`" fill=`"#1b1035`">$(Esc $initial)</text>"
    $s += "<text x=`"68`" y=`"34`" font-size=`"15`" font-weight=`"bold`" fill=`"#ffffff`">$(Esc (Cut $t.title.ToUpper() 22))</text>"
    $s += "<text x=`"68`" y=`"52`" font-size=`"11`" fill=`"#a78bfa`">MISSION: $(Esc (Cut $t.goal 34))</text>"
    $s += "<text x=`"398`" y=`"34`" text-anchor=`"end`" font-size=`"15`" font-weight=`"bold`" fill=`"$col`">LV $lv</text>"
    $s += (Segs 22 70 10 $filled 32 4 14 $col)
    $s += "<text x=`"22`" y=`"122`"><tspan font-size=`"18`" font-weight=`"bold`" fill=`"$col`">$($stats.active)</tspan><tspan font-size=`"10`" fill=`"#a78bfa`"> ACTIVE</tspan></text>"
    $s += "<text x=`"150`" y=`"122`"><tspan font-size=`"18`" font-weight=`"bold`" fill=`"$col`">$($stats.done)</tspan><tspan font-size=`"10`" fill=`"#a78bfa`"> CLEARED</tspan></text>"
    $s += "<text x=`"290`" y=`"122`"><tspan font-size=`"18`" font-weight=`"bold`" fill=`"$col`">$($stats.projects)</tspan><tspan font-size=`"10`" fill=`"#a78bfa`"> LOOT</tspan></text>"
    $s += "<text x=`"398`" y=`"108`" text-anchor=`"end`" font-size=`"10`" fill=`"#a78bfa`">$($stats.pct)% | $($stats.xp) XP</text>"
    $s += "</svg>"
    return $s
}

function Img($prefix, $name, $alt, $width, $link) {
    $w = ''
    if ($width) { $w = " width=`"$width`"" }
    $p = "<img src=`"$prefix/$name.svg`" alt=`"$(Esc $alt)`"$w>"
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
$totalXp = 0

foreach ($td in (Get-ChildItem $TracksDir -Directory -ErrorAction SilentlyContinue)) {
    $t = Read-Json (Join-Path $td.FullName 'track.json')
    if (-not $t) { continue }
    $courses = @()
    $nProj = 0
    $trackXp = 0
    $cdir = Join-Path $td.FullName 'courses'
    foreach ($cd in (Get-ChildItem $cdir -Directory -ErrorAction SilentlyContinue)) {
        $c = Read-Json (Join-Path $cd.FullName 'course.json')
        if (-not $c) { continue }
        $projects = @(Read-Json (Join-Path $cd.FullName 'projects.json'))
        $nProj += $projects.Count
        $trackXp += [int]$c.done * $XP_PER_STEP
        $notes = @(Get-ChildItem (Join-Path $cd.FullName 'notes') -Filter *.md -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'README.md' })
        $cardName = "course-$($t.name)-$($cd.Name)"
        Write-Text (Join-Path $assets "$cardName.svg") (New-CourseCard $t.title $t.name $c)
        $obj = [pscustomobject]@{ track = $t.name; trackTitle = $t.title; slug = $cd.Name; c = $c; projects = $projects; notes = $notes.Count; card = $cardName }
        $courses += $obj
        $allCourses += $obj
        foreach ($p in $projects) {
            $allProjects += [pscustomobject]@{ track = $t.name; course = $cd.Name; courseTitle = $c.title; p = $p }
        }
        # course README
        $md = (Img '../../../../assets' $cardName $c.title '100%' $null) + "`n`n"
        $md += "# $($c.title)`n`n"
        $md += "$($icon[$c.status]) **Status:** $($c.status) | **Started:** $($c.started) | **Updated:** $($c.updated)`n`n"
        if ($c.url) { $md += "**Link:** $($c.url)`n`n" }
        $md += "**Why I'm taking it:** $($c.why)`n`n**Progress:** ``$(Get-Bar $c)```n`n"
        if ($c.note) { $md += "> **Note:** $($c.note)`n`n" }
        if ($c.replaced_by) { $md += "**Replaced by:** $($c.replaced_by)`n`n" }
        $md += "## Loot (projects)`n`n"
        if ($projects.Count -gt 0) { foreach ($p in $projects) { $md += "- [$($p.name)]($($p.repo)) ($($p.status)): $($p.summary)`n" } } else { $md += "_None yet._`n" }
        $md += "`n## Notes`n`n[Open notes folder](notes/) ($($notes.Count) note files)`n"
        Write-Text (Join-Path $cd.FullName 'README.md') $md
    }
    $totalXp += $trackXp

    $active = @($courses | Where-Object { $_.c.status -eq 'in_progress' })
    $done = @($courses | Where-Object { $_.c.status -eq 'done' })
    $others = @($courses | Where-Object { $_.c.status -ne 'in_progress' })

    $vals = @()
    foreach ($x in ($courses | Where-Object { $_.c.status -in 'in_progress', 'done' })) {
        if ($x.c.status -eq 'done') { $vals += 100 } else { $pc = Get-Pct $x.c; if ($null -ne $pc) { $vals += $pc } }
    }
    $trackPct = 0
    if ($vals.Count -gt 0) { $trackPct = [int][Math]::Round(($vals | Measure-Object -Average).Average) }
    $stats = [pscustomobject]@{ pct = $trackPct; active = $active.Count; done = $done.Count; projects = $nProj; xp = $trackXp }
    $trackCard = "track-$($t.name)"
    Write-Text (Join-Path $assets "$trackCard.svg") (New-TrackCard $t $stats)

    $md = (Img '../../assets' $trackCard $t.title $null $null) + "`n`n# $($t.title)`n`n"
    if ($t.goal) { $md += "**Mission:** $($t.goal)`n`n" }
    $md += "## Active quests`n`n"
    if ($active.Count -gt 0) {
        foreach ($a in $active) { $md += (Img '../../assets' $a.card $a.c.title '100%' "courses/$($a.slug)/") + "`n`n" }
    } else { $md += "_No active quests._`n" }
    if ($others.Count -gt 0) {
        $md += "`n## Quest archive`n`n| Quest | Status | Note |`n|---|---|---|`n"
        foreach ($o in $others) { $md += "| [$($o.c.title)](courses/$($o.slug)/) | $($icon[$o.c.status]) $($statusLabel[$o.c.status]) | $($o.c.note) |`n" }
    }
    Write-Text (Join-Path $td.FullName 'README.md') $md

    $status = [ordered]@{
        track = $t.name; title = $t.title; updated = (Get-Date -Format 'yyyy-MM-dd'); percent = $trackPct; xp = $trackXp
        courses = @($courses | ForEach-Object { [ordered]@{ slug = $_.slug; title = $_.c.title; status = $_.c.status; percent = (Get-Pct $_.c); why = $_.c.why } })
    }
    Write-Json $status (Join-Path $td.FullName 'status.json')
    $tracks += [pscustomobject]@{ t = $t; courses = $courses; active = $active.Count; done = $done.Count; card = $trackCard }
}

$nActive = @($allCourses | Where-Object { $_.c.status -eq 'in_progress' }).Count
$nDone = @($allCourses | Where-Object { $_.c.status -eq 'done' }).Count
Write-Text (Join-Path $assets 'banner.svg') (New-Banner $tracks.Count $nActive $nDone $allProjects.Count $totalXp)

# ---- Hub README ----
$md = "<p align=`"center`">" + (Img 'assets' 'banner' 'Quest Log' '100%' $null) + "</p>`n`n"
$md += "## Active quests`n`n"
$now = @($allCourses | Where-Object { $_.c.status -eq 'in_progress' } | Sort-Object { $_.c.updated } -Descending)
if ($now.Count -gt 0) {
    foreach ($n in $now) { $md += (Img 'assets' $n.card $n.c.title '100%' "tracks/$($n.track)/courses/$($n.slug)/") + "`n`n" }
} else { $md += "_Nothing yet. Start with ``scripts\new-track.ps1`` then ``scripts\new-course.ps1``._`n" }

$md += "`n## Guilds`n`n"
if ($tracks.Count -gt 0) {
    $md += "<p>`n"
    foreach ($tr in $tracks) { $md += (Img 'assets' $tr.card $tr.t.title '49%' "tracks/$($tr.t.name)/") + "`n" }
    $md += "</p>`n"
} else { $md += "_No guilds yet._`n" }

$md += "`n## Loot (recent projects)`n`n"
$recent = @($allProjects | Sort-Object { $_.p.added } -Descending | Select-Object -First 8)
if ($recent.Count -gt 0) {
    $md += "| Project | From quest | Status | Added |`n|---|---|---|---|`n"
    foreach ($r in $recent) { $md += "| [$($r.p.name)]($($r.p.repo)): $($r.p.summary) | [$($r.courseTitle)](tracks/$($r.track)/courses/$($r.course)/) | $($r.p.status) | $($r.p.added) |`n" }
} else { $md += "_No loot yet. Go build something._`n" }

$arch = @($allCourses | Where-Object { $_.c.status -in 'paused', 'done', 'dropped' })
if ($arch.Count -gt 0) {
    $md += "`n## Quest archive`n`n| Quest | Guild | Status | Note |`n|---|---|---|---|`n"
    foreach ($a in $arch) { $md += "| [$($a.c.title)](tracks/$($a.track)/courses/$($a.slug)/) | $($a.trackTitle) | $($icon[$a.c.status]) $($statusLabel[$a.c.status]) | $($a.c.note) |`n" }
}
$md += "`n---`n<sub>XP rules: 10 XP per progress step. Player level = 1 + XP/500. Guild level = 1 + guild XP/200. Auto-generated by ``scripts/build-hub.ps1`` on $(Get-Date -Format 'yyyy-MM-dd'). Read the [full guide](docs/GUIDE.md).</sub>`n"
Write-Text (Join-Path $Root 'README.md') $md
Write-Host 'Hub rebuilt.'
