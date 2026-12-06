# Quest Log generator: handcrafted 16-bit / handheld dev HUD style.
# Regenerates README.md (hub), tracks/<t>/README.md, course READMEs, status.json and SVG cards in assets/
# XP rule: every progress step (course "done" count) = 10 XP. Player level = 1 + total XP / 500. Guild level = 1 + track XP / 200.
# NOTE: keep this file ASCII-only (Windows PowerShell 5.1 reads BOM-less files as ANSI).
. "$PSScriptRoot\common.ps1"

$full = [string][char]0x2588
$empty = [string][char]0x2591
$dot = [string][char]0x00B7
$icon = @{
    in_progress = [char]::ConvertFromUtf32(0x1F7E2)
    paused      = [char]::ConvertFromUtf32(0x23F8)
    done        = [char]::ConvertFromUtf32(0x2705)
    dropped     = [char]::ConvertFromUtf32(0x1F6D1)
}
$statusLabel = @{ in_progress = 'active'; paused = 'paused'; done = 'done'; dropped = 'dropped' }
$guildColors = @{ cs = '#7aa2c7'; backend = '#6abf69'; roblox = '#d47a6a' }
$fallbackColors = @('#7aa2c7', '#6abf69', '#d47a6a', '#d9a659')
$XP_PER_STEP = 10
$XP_PER_LEVEL = 500
$XP_PER_GUILD_LEVEL = 200
$mono = "ui-monospace, 'Cascadia Mono', 'SF Mono', Menlo, Consolas, monospace"

# 5x7 bitmap pixel font
$glyphs = @{
    'A' = @('.###.','#...#','#...#','#####','#...#','#...#','#...#')
    'B' = @('####.','#...#','#...#','####.','#...#','#...#','####.')
    'C' = @('.####','#....','#....','#....','#....','#....','.####')
    'D' = @('####.','#...#','#...#','#...#','#...#','#...#','####.')
    'E' = @('#####','#....','#....','####.','#....','#....','#####')
    'F' = @('#####','#....','#....','####.','#....','#....','#....')
    'G' = @('.####','#....','#....','#..##','#...#','#...#','.####')
    'H' = @('#...#','#...#','#...#','#####','#...#','#...#','#...#')
    'I' = @('.###.','..#..','..#..','..#..','..#..','..#..','.###.')
    'J' = @('..###','...#.','...#.','...#.','#..#.','#..#.','.##..')
    'K' = @('#...#','#..#.','#.#..','##...','#.#..','#..#.','#...#')
    'L' = @('#....','#....','#....','#....','#....','#....','#####')
    'M' = @('#...#','##.##','#.#.#','#.#.#','#...#','#...#','#...#')
    'N' = @('#...#','##..#','#.#.#','#..##','#...#','#...#','#...#')
    'O' = @('.###.','#...#','#...#','#...#','#...#','#...#','.###.')
    'P' = @('####.','#...#','#...#','####.','#....','#....','#....')
    'Q' = @('.###.','#...#','#...#','#...#','#.#.#','#..#.','.##.#')
    'R' = @('####.','#...#','#...#','####.','#.#..','#..#.','#...#')
    'S' = @('.####','#....','#....','.###.','....#','....#','####.')
    'T' = @('#####','..#..','..#..','..#..','..#..','..#..','..#..')
    'U' = @('#...#','#...#','#...#','#...#','#...#','#...#','.###.')
    'V' = @('#...#','#...#','#...#','#...#','.#.#.','.#.#.','..#..')
    'W' = @('#...#','#...#','#...#','#.#.#','#.#.#','##.##','#...#')
    'X' = @('#...#','#...#','.#.#.','..#..','.#.#.','#...#','#...#')
    'Y' = @('#...#','#...#','.#.#.','..#..','..#..','..#..','..#..')
    'Z' = @('#####','....#','...#.','..#..','.#...','#....','#####')
    '0' = @('.###.','#..##','#.#.#','#.#.#','##..#','#...#','.###.')
    '1' = @('..#..','.##..','..#..','..#..','..#..','..#..','.###.')
    '2' = @('.###.','#...#','....#','..##.','.#...','#....','#####')
    '3' = @('####.','....#','....#','.###.','....#','....#','####.')
    '4' = @('#...#','#...#','#...#','#####','....#','....#','....#')
    '5' = @('#####','#....','####.','....#','....#','#...#','.###.')
    '6' = @('.###.','#....','#....','####.','#...#','#...#','.###.')
    '7' = @('#####','....#','...#.','..#..','.#...','.#...','.#...')
    '8' = @('.###.','#...#','#...#','.###.','#...#','#...#','.###.')
    '9' = @('.###.','#...#','#...#','.####','....#','....#','.###.')
    ' ' = @('.....','.....','.....','.....','.....','.....','.....')
    '.' = @('.....','.....','.....','.....','.....','..#..','..#..')
    '-' = @('.....','.....','.....','#####','.....','.....','.....')
    '/' = @('....#','...#.','...#.','..#..','.#...','.#...','#....')
    ':' = @('.....','..#..','..#..','.....','..#..','..#..','.....')
}

function Draw-PixelText($text, $x, $y, $px, $fill, $shadow) {
    $up = ([string]$text).ToUpper()
    $sbMain = New-Object System.Text.StringBuilder
    $sbShad = New-Object System.Text.StringBuilder
    $shOff = [Math]::Max(1, [int][Math]::Floor($px / 2))
    $cx = $x
    foreach ($ch in $up.ToCharArray()) {
        $key = [string]$ch
        if (-not $glyphs.ContainsKey($key)) { $key = ' ' }
        $rows = $glyphs[$key]
        for ($r = 0; $r -lt 7; $r++) {
            $line = $rows[$r]
            $c = 0
            while ($c -lt 5) {
                if ($line[$c] -eq '#') {
                    $run = 1
                    while (($c + $run) -lt 5 -and $line[$c + $run] -eq '#') { $run++ }
                    $rx = $cx + $c * $px
                    $ry = $y + $r * $px
                    $rw = $run * $px
                    if ($shadow) {
                        [void]$sbShad.Append("<rect x=`"$($rx + $shOff)`" y=`"$($ry + $shOff)`" width=`"$rw`" height=`"$px`"/>")
                    }
                    [void]$sbMain.Append("<rect x=`"$rx`" y=`"$ry`" width=`"$rw`" height=`"$px`"/>")
                    $c += $run
                } else {
                    $c++
                }
            }
        }
        $cx += 6 * $px
    }
    $out = ''
    if ($shadow) { $out += "<g fill=`"$shadow`">$($sbShad.ToString())</g>" }
    $out += "<g fill=`"$fill`">$($sbMain.ToString())</g>"
    return $out
}

function Draw-PixelFrame($w, $h, $accent) {
    $s = "<rect x=`"4`" y=`"0`" width=`"$($w - 8)`" height=`"$h`" fill=`"#0a0d0c`"/>"
    $s += "<rect x=`"0`" y=`"4`" width=`"$w`" height=`"$($h - 8)`" fill=`"#0a0d0c`"/>"
    $s += "<rect x=`"2`" y=`"2`" width=`"$($w - 4)`" height=`"$($h - 4)`" fill=`"#0a0d0c`"/>"
    $s += "<rect x=`"4`" y=`"2`" width=`"$($w - 8)`" height=`"$($h - 4)`" fill=`"#3b4844`"/>"
    $s += "<rect x=`"2`" y=`"4`" width=`"$($w - 4)`" height=`"$($h - 8)`" fill=`"#3b4844`"/>"
    $s += "<rect x=`"4`" y=`"4`" width=`"$($w - 8)`" height=`"$($h - 8)`" fill=`"#0a0d0c`"/>"
    $s += "<rect x=`"5`" y=`"5`" width=`"$($w - 10)`" height=`"$($h - 10)`" fill=`"#141918`"/>"
    $s += "<rect x=`"5`" y=`"5`" width=`"$($w - 10)`" height=`"1`" fill=`"#52625d`"/>"
    $s += "<rect x=`"5`" y=`"5`" width=`"1`" height=`"$($h - 10)`" fill=`"#52625d`"/>"
    if ($accent) {
        $s += "<rect x=`"5`" y=`"6`" width=`"4`" height=`"$($h - 12)`" fill=`"$accent`"/>"
    }
    return $s
}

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
function Clean-Why($s) {
    $clean = ([string]$s) -replace '\s*\(https?://[^)]+\)', ''
    $clean = $clean -replace '\s+', ' '
    return $clean.Trim()
}
function Get-Color($name) {
    if ($guildColors.ContainsKey($name)) { return $guildColors[$name] }
    $sum = 0; foreach ($ch in $name.ToCharArray()) { $sum += [int]$ch }
    return $fallbackColors[$sum % $fallbackColors.Count]
}

function Svg-Head($w, $h) {
    return "<svg xmlns=`"http://www.w3.org/2000/svg`" width=`"$w`" height=`"$h`" viewBox=`"0 0 $w $h`" font-family=`"$mono`" shape-rendering=`"crispEdges`">"
}
function Segs($x, $y, $n, $filled, $sw, $gap, $h, $col) {
    $s = ''
    for ($i = 0; $i -lt $n; $i++) {
        $fill = '#1c2321'; if ($i -lt $filled) { $fill = $col }
        $s += "<rect x=`"$($x + $i * ($sw + $gap))`" y=`"$y`" width=`"$sw`" height=`"$h`" fill=`"$fill`"/>"
    }
    return $s
}
function Get-Level($xp) { return 1 + [int][Math]::Floor($xp / $XP_PER_LEVEL) }

function New-Banner($nT, $nQ, $nC, $nL, $xp) {
    $lv = Get-Level $xp
    $into = $xp % $XP_PER_LEVEL
    $filled = [int][Math]::Floor($into * 20 / $XP_PER_LEVEL)
    $s = Svg-Head 900 136
    $s += (Draw-PixelFrame 900 136 '')
    $s += (Draw-PixelText 'QUEST LOG' 24 20 4 '#e2dfd4' '#0a0d0c')
    $s += "<text x=`"24`" y=`"64`" font-size=`"11.5`" fill=`"#7f8c84`">bloodskyvenerable // save 01</text>"
    $s += "<rect x=`"774`" y=`"20`" width=`"102`" height=`"28`" fill=`"#0a0d0c`"/><rect x=`"775`" y=`"21`" width=`"100`" height=`"26`" fill=`"#1c2321`" stroke=`"#3b4844`" stroke-width=`"1`"/>"
    $s += (Draw-PixelText ("LV " + ('{0:00}' -f $lv)) 796 27 2 '#d9a659' '#0a0d0c')
    $s += "<text x=`"762`" y=`"39`" text-anchor=`"end`" font-size=`"11.5`" fill=`"#7f8c84`">$into / $XP_PER_LEVEL xp</text>"
    $s += "<rect x=`"24`" y=`"80`" width=`"852`" height=`"14`" fill=`"#0a0d0c`"/><rect x=`"25`" y=`"81`" width=`"850`" height=`"12`" fill=`"#141918`"/>"
    $s += (Segs 31 83 20 $filled 40 2 8 '#6abf69')
    $s += "<text x=`"24`" y=`"116`" font-size=`"12`">"
    $s += "<tspan fill=`"#e2dfd4`" font-weight=`"700`">$nT</tspan><tspan fill=`"#7f8c84`"> guilds</tspan>"
    $s += "<tspan fill=`"#52625d`">  &#183;  </tspan>"
    $s += "<tspan fill=`"#e2dfd4`" font-weight=`"700`">$nQ</tspan><tspan fill=`"#7f8c84`"> active</tspan>"
    $s += "<tspan fill=`"#52625d`">  &#183;  </tspan>"
    $s += "<tspan fill=`"#e2dfd4`" font-weight=`"700`">$nC</tspan><tspan fill=`"#7f8c84`"> done</tspan>"
    $s += "<tspan fill=`"#52625d`">  &#183;  </tspan>"
    $s += "<tspan fill=`"#e2dfd4`" font-weight=`"700`">$nL</tspan><tspan fill=`"#7f8c84`"> projects</tspan>"
    $s += "</text>"
    $s += "<text x=`"876`" y=`"116`" text-anchor=`"end`" font-size=`"12`" font-weight=`"700`" fill=`"#d9a659`">$xp xp total</text>"
    $s += "</svg>"
    return $s
}

function New-CourseCard($trackTitle, $trackName, $c) {
    $col = Get-Color $trackName
    $pct = Get-Pct $c
    $xp = [int]$c.done * $XP_PER_STEP
    $why = Clean-Why $c.why
    $s = Svg-Head 820 96
    $s += (Draw-PixelFrame 820 96 $col)
    $s += "<rect x=`"22`" y=`"19`" width=`"6`" height=`"6`" fill=`"$col`"/>"
    $s += "<text x=`"36`" y=`"27`" font-size=`"14.5`" font-weight=`"700`" fill=`"#e2dfd4`">$(Esc (Cut $c.title 62))</text>"
    if ($null -ne $pct) {
        $s += "<text x=`"796`" y=`"27`" text-anchor=`"end`"><tspan font-size=`"11`" fill=`"$col`">[$($trackName)]</tspan><tspan font-size=`"14`" font-weight=`"700`" fill=`"#e2dfd4`">  $pct%</tspan></text>"
    } else {
        $s += "<text x=`"796`" y=`"27`" text-anchor=`"end`"><tspan font-size=`"11`" fill=`"$col`">[$($trackName)]</tspan><tspan font-size=`"12`" fill=`"#7f8c84`">  open</tspan></text>"
    }
    $s += "<text x=`"36`" y=`"48`" font-size=`"12`" fill=`"#7f8c84`">$(Esc (Cut $why 90))</text>"
    $s += "<rect x=`"36`" y=`"63`" width=`"574`" height=`"14`" fill=`"#0a0d0c`"/><rect x=`"37`" y=`"64`" width=`"572`" height=`"12`" fill=`"#141918`"/>"
    if ($null -ne $pct) {
        $filled = [int][Math]::Floor($pct / 10)
        $s += (Segs 40 66 10 $filled 53 4 8 $col)
        $xpCol = '#52625d'; $xpTxt = '0 xp'
        if ($xp -gt 0) { $xpCol = '#d9a659'; $xpTxt = "+$xp xp" }
        $s += "<text x=`"796`" y=`"74`" text-anchor=`"end`" font-size=`"11.5`"><tspan fill=`"#7f8c84`">$($c.done)/$($c.total) $(Esc $c.unit)</tspan><tspan fill=`"$xpCol`">  $xpTxt</tspan></text>"
    } else {
        $s += (Segs 40 66 10 0 53 4 8 $col)
        $xpCol = '#52625d'; $xpTxt = '0 xp'
        if ($xp -gt 0) { $xpCol = '#d9a659'; $xpTxt = "+$xp xp" }
        $s += "<text x=`"796`" y=`"74`" text-anchor=`"end`" font-size=`"11.5`"><tspan fill=`"#7f8c84`">$($c.done) $(Esc $c.unit)</tspan><tspan fill=`"$xpCol`">  $xpTxt</tspan></text>"
    }
    $s += "</svg>"
    return $s
}

function New-TrackCard($t, $stats) {
    $col = Get-Color $t.name
    $lv = 1 + [int][Math]::Floor($stats.xp / $XP_PER_GUILD_LEVEL)
    $initial = $t.title.Substring(0, 1).ToUpper()
    $filled = [int][Math]::Floor($stats.pct / 10)
    $s = Svg-Head 420 116
    $s += (Draw-PixelFrame 420 116 $col)
    $s += "<rect x=`"20`" y=`"16`" width=`"22`" height=`"22`" fill=`"#0a0d0c`"/><rect x=`"21`" y=`"17`" width=`"20`" height=`"20`" fill=`"#1c2321`" stroke=`"#3b4844`" stroke-width=`"1`"/>"
    $s += "<text x=`"31`" y=`"32`" text-anchor=`"middle`" font-size=`"13`" font-weight=`"700`" fill=`"$col`">$(Esc $initial)</text>"
    $s += "<text x=`"50`" y=`"32`" font-size=`"14`" font-weight=`"700`" fill=`"#e2dfd4`">$(Esc (Cut $t.title 25))</text>"
    $s += "<text x=`"400`" y=`"32`" text-anchor=`"end`" font-size=`"12`" font-weight=`"700`" fill=`"#d9a659`">lv.$lv</text>"
    $s += "<text x=`"20`" y=`"54`" font-size=`"11.5`" fill=`"#7f8c84`">$(Esc (Cut $t.goal 48))</text>"
    $s += "<rect x=`"20`" y=`"66`" width=`"380`" height=`"14`" fill=`"#0a0d0c`"/><rect x=`"21`" y=`"67`" width=`"378`" height=`"12`" fill=`"#141918`"/>"
    $s += (Segs 22 69 10 $filled 34 4 8 $col)
    $s += "<text x=`"20`" y=`"100`" font-size=`"11.5`">"
    $s += "<tspan fill=`"#e2dfd4`" font-weight=`"700`">$($stats.active)</tspan><tspan fill=`"#7f8c84`"> active</tspan>"
    $s += "<tspan fill=`"#52625d`"> &#183; </tspan>"
    $s += "<tspan fill=`"#e2dfd4`" font-weight=`"700`">$($stats.done)</tspan><tspan fill=`"#7f8c84`"> done</tspan>"
    $s += "<tspan fill=`"#52625d`"> &#183; </tspan>"
    $s += "<tspan fill=`"#e2dfd4`" font-weight=`"700`">$($stats.projects)</tspan><tspan fill=`"#7f8c84`"> projects</tspan>"
    $s += "</text>"
    $s += "<text x=`"400`" y=`"100`" text-anchor=`"end`" font-size=`"12`" font-weight=`"700`" fill=`"#e2dfd4`">$($stats.pct)%</text>"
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
        $md += "$($icon[$c.status]) $($statusLabel[$c.status]) | started $($c.started) | updated $($c.updated)`n`n"
        if ($c.url) { $md += "**link:** $($c.url)`n`n" }
        $md += "**why:** $($c.why)`n`n**progress:** ``$(Get-Bar $c)```n`n"
        if ($c.note) { $md += "> $($c.note)`n`n" }
        if ($c.replaced_by) { $md += "**replaced by:** $($c.replaced_by)`n`n" }
        $md += "## projects`n`n"
        if ($projects.Count -gt 0) { foreach ($p in $projects) { $md += "- [$($p.name)]($($p.repo)) ($($p.status)): $($p.summary)`n" } } else { $md += "_none yet_`n" }
        $md += "`n## notes`n`n[notes/](notes/) ($($notes.Count) files)`n"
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
    if ($t.goal) { $md += "$($t.goal)`n`n" }
    $md += "### active`n`n"
    if ($active.Count -gt 0) {
        foreach ($a in $active) { $md += (Img '../../assets' $a.card $a.c.title '100%' "courses/$($a.slug)/") + "`n`n" }
    } else { $md += "_none right now_`n" }
    if ($others.Count -gt 0) {
        $md += "`n### archive`n`n| course | status | note |`n|---|---|---|`n"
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
$md += "### active`n`n"
$now = @($allCourses | Where-Object { $_.c.status -eq 'in_progress' } | Sort-Object { $_.c.updated } -Descending)
if ($now.Count -gt 0) {
    foreach ($n in $now) { $md += (Img 'assets' $n.card $n.c.title '100%' "tracks/$($n.track)/courses/$($n.slug)/") + "`n`n" }
} else { $md += "_nothing yet $dot start with ``scripts\new-track.ps1`` and ``scripts\new-course.ps1``_`n" }

$md += "`n### guilds`n`n"
if ($tracks.Count -gt 0) {
    $md += "<p>`n"
    foreach ($tr in $tracks) { $md += (Img 'assets' $tr.card $tr.t.title '49%' "tracks/$($tr.t.name)/") + "`n" }
    $md += "</p>`n"
} else { $md += "_none yet_`n" }

$md += "`n### projects`n`n"
$recent = @($allProjects | Sort-Object { $_.p.added } -Descending | Select-Object -First 8)
if ($recent.Count -gt 0) {
    $md += "| project | course | status | added |`n|---|---|---|---|`n"
    foreach ($r in $recent) { $md += "| [$($r.p.name)]($($r.p.repo)) - $($r.p.summary) | [$($r.courseTitle)](tracks/$($r.track)/courses/$($r.course)/) | $($r.p.status) | $($r.p.added) |`n" }
} else { $md += "_none yet_`n" }

$arch = @($allCourses | Where-Object { $_.c.status -in 'paused', 'done', 'dropped' })
if ($arch.Count -gt 0) {
    $md += "`n### archive`n`n| course | guild | status | note |`n|---|---|---|---|`n"
    foreach ($a in $arch) { $md += "| [$($a.c.title)](tracks/$($a.track)/courses/$($a.slug)/) | $($a.trackTitle) | $($icon[$a.c.status]) $($statusLabel[$a.c.status]) | $($a.c.note) |`n" }
}
$md += "`n---`n<sub>[guide](docs/GUIDE.md) $dot updated $(Get-Date -Format 'yyyy-MM-dd')</sub>`n"
Write-Text (Join-Path $Root 'README.md') $md
Write-Host 'Hub rebuilt.'
