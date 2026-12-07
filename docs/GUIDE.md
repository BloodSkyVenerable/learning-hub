# Learning Hub: Complete Guide

This guide explains how to set up and control everything in this repo: tracks, courses, progress, notes and projects. Commands are for **Windows PowerShell**.

## Contents
1. [Chapter 1: Setting up the system](#chapter-1-setting-up-the-system)
2. [Chapter 2: Setting up any course or material](#chapter-2-setting-up-any-course-or-material)
3. [Chapter 3: Adding and updating progress](#chapter-3-adding-and-updating-progress)
4. [Chapter 4: Adding and managing courses](#chapter-4-adding-and-managing-courses)
5. [Chapter 5: Notes](#chapter-5-notes)
6. [Chapter 6: Projects](#chapter-6-projects)
7. [Chapter 7: Tracks](#chapter-7-tracks)
8. [Chapter 8: Publishing to GitHub](#chapter-8-publishing-to-github)
9. [Chapter 9: How it works under the hood](#chapter-9-how-it-works-under-the-hood)
10. [Chapter 10: Editing files by hand](#chapter-10-editing-files-by-hand)
11. [Chapter 11: Troubleshooting](#chapter-11-troubleshooting)
12. [Cheat sheet](#cheat-sheet)

---

## Chapter 1: Setting up the system

### 1.1 The idea
- One **hub** repo (this one) shows what you are learning now, progress cards, and recent projects.
- The hub has **tracks** (areas such as `cs`, `backend`, `unity`).
- Each track has **courses** (any course, book, playlist or self-study topic).
- Each course has **progress**, **notes** and **projects**. Projects are links to your other GitHub repos.
- Nothing is predefined. You add, pause, drop or replace courses whenever you want.

### 1.2 What you need installed
| Tool | Why | Check |
|---|---|---|
| Windows PowerShell 5.1 or newer | runs the scripts | `$PSVersionTable.PSVersion` |
| Git | saves and publishes your work | `git --version` |
| A GitHub account | hosts the dashboard | https://github.com |

Optional: the GitHub CLI (`winget install GitHub.cli`, then `gh auth login`) for easier sign-in.

### 1.3 One-time setup on a machine

**Step 1. Get the repo.**
- First time on this machine:
  ```powershell
  cd d:\
  git clone https://github.com/BloodSkyVenerable/learning-hub.git
  cd learning-hub
  ```
- If you already have the folder, `cd` into it.

**Step 2. Tell Git who you are** (once per machine):
```powershell
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
```

**Step 3. Allow the scripts to run.** Windows blocks `.ps1` files by default. Pick one:
- **Option A (permanent for your user):**
  ```powershell
  Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
  ```
  Then run scripts as `.\scripts\name.ps1`.
- **Option B (no settings change):** prefix every script with
  ```powershell
  powershell -ExecutionPolicy Bypass -File scripts\name.ps1
  ```
  All examples in this guide use the short form `.\scripts\name.ps1`. Use Option B's prefix if you did not choose Option A.

**Step 4. If `git` is not recognised** after installing, either restart PowerShell, or use the full path for the session:
```powershell
$g = "C:\Program Files\Git\cmd\git.exe"
& $g --version
```
(Then write `& $g` wherever this guide says `git`.)

**Step 5. Sign in to GitHub** the first time you push. Git Credential Manager opens a browser window. Choose "Sign in with your browser". Never type your password or share a token in chat.

**Step 6. Check it works.**
```powershell
cd d:\github_progress
.\scripts\build-hub.ps1
git status
```
You should see `Hub rebuilt.` and a clean (or nearly clean) status.

### 1.4 Folder map
```
learning-hub/
├── README.md                # the dashboard (generated, do not edit by hand)
├── assets/                  # generated SVG cards and banner (do not edit by hand)
├── docs/GUIDE.md            # this guide
├── scripts/                 # the tools
│   ├── common.ps1           # shared helpers (do not run directly)
│   ├── new-track.ps1
│   ├── new-course.ps1
│   ├── set-progress.ps1
│   ├── add-project.ps1
│   └── build-hub.ps1
├── tracks/
│   └── <track>/
│       ├── track.json       # you edit: title, goal
│       ├── README.md        # generated
│       ├── status.json      # generated
│       └── courses/
│           └── <course>/
│               ├── course.json     # you edit: title, link, why, status, progress
│               ├── projects.json   # you edit: linked repos
│               ├── README.md       # generated
│               └── notes/          # you write markdown notes here
└── .github/workflows/build.yml     # rebuilds the dashboard on GitHub
```

**Rule of thumb:** edit `*.json` files and `notes/`. Never edit a `README.md` in `tracks/` or the root one, because the build overwrites them.

### 1.5 The daily loop
1. Change something (progress, a note, a course).
2. The script rebuilds the READMEs for you. If you edited a file by hand, run `.\scripts\build-hub.ps1`.
3. Commit and push (see [Chapter 8](#chapter-8-publishing-to-github)).

---

## Chapter 2: Setting up any course or material

Use this checklist for every course, book, YouTube series, bootcamp, or self-made study plan. The system treats them all the same.

### 2.1 Decide five things
| # | Decision | Example | Notes |
|---|---|---|---|
| 1 | **Track** | `backend` | Which area does it belong to? If none fits, create a track ([Chapter 7](#chapter-7-tracks)). |
| 2 | **Slug** | `100-days-of-code` | Short folder name. Lowercase, no spaces, use `-`. Cannot be changed easily later. |
| 3 | **Title** | `100 Days of Code (Angela Yu)` | Shown on the dashboard. Can be changed any time. |
| 4 | **Why** | `Python fundamentals for backend work` | One sentence. This is shown on the dashboard, so be honest. |
| 5 | **Progress unit** | `100 days` | See table below. Optional. |

### 2.2 Choosing how to measure progress
| Material | `-Total` | `-Unit` |
|---|---|---|
| Video course | number of lessons or sections | `lessons` |
| Daily challenge | number of days | `days` |
| Book | number of chapters | `chapters` |
| Roadmap | number of roadmap sections | `roadmap sections` |
| Hours-based | total hours | `hours` |
| Open-ended or unknown | leave out | n/a (shows only "N done") |

If you do not know the total, skip `-Total`. You can set it later with `set-progress.ps1 -Total N`.

### 2.3 Create it
```powershell
.\scripts\new-course.ps1 -Track <track> -Slug <slug> -Title "<title>" -Url "<link>" -Why "<why>" -Total <n> -Unit <unit>
```
Required: `-Track`, `-Slug`, `-Title`, `-Why`. Optional: `-Url`, `-Total`, `-Unit` (default `lessons`).

### 2.4 Optional extras for a new course
- Create a `notes\syllabus.md` file listing every section as `- [ ]` boxes (copy the syllabus of the course or roadmap). See [Chapter 5](#chapter-5-notes).
- Link a project when you build one ([Chapter 6](#chapter-6-projects)).
- If it replaces another course, mark the old one ([4.5](#45-replace-a-course)).

### 2.5 Worked examples
**A video course on Udemy**
```powershell
.\scripts\new-course.ps1 -Track unity -Slug unity-csharp-basics -Title "Unity C# Basics" -Url "https://www.udemy.com/course/..." -Why "Learn C# scripting before building games" -Total 40 -Unit lessons
```
**A book with no strict plan**
```powershell
.\scripts\new-course.ps1 -Track cs -Slug sicp -Title "SICP" -Why "Deepen my understanding of programs" -Total 5 -Unit chapters
```
**A topic you study from many sources**
```powershell
.\scripts\new-course.ps1 -Track backend -Slug docker -Title "Docker" -Why "Deploy my APIs"
```

---

## Chapter 3: Adding and updating progress

Command: `.\scripts\set-progress.ps1 -Track <track> -Course <slug> [options]`

| Option | What it does | Example |
|---|---|---|
| `-Add N` | adds N (use a negative number to subtract) | `-Add 1` |
| `-Done N` | sets the exact count | `-Done 12` |
| `-Total N` | changes the total | `-Total 120` |
| `-Status X` | `in_progress`, `paused`, `done`, `dropped` | `-Status paused` |
| `-Note "text"` | adds or replaces the note shown on the dashboard | `-Note "Back in Jan"` |
| `-ReplacedBy slug` | records the replacement course | `-ReplacedBy other` |

### 3.1 Common cases
**You finished one more lesson or day:**
```powershell
.\scripts\set-progress.ps1 -Track backend -Course 100-days-of-code -Add 1
```
**You are catching up and have done 12 so far:**
```powershell
.\scripts\set-progress.ps1 -Track backend -Course 100-days-of-code -Done 12
```
**You made a mistake and want to undo one:**
```powershell
.\scripts\set-progress.ps1 -Track backend -Course 100-days-of-code -Add -1
```
**The course turned out longer than planned:**
```powershell
.\scripts\set-progress.ps1 -Track cs -Course dsa-datacamp -Total 12
```

### 3.2 What happens automatically
- The `updated` date is set to today.
- If `done` reaches `total` and you did not pass `-Status`, the status becomes `done`.
- The course page, track page, `status.json` and the hub README are rebuilt.

### 3.3 Statuses
| Status | Meaning | Where it shows |
|---|---|---|
| `in_progress` | you are studying it now | "Now learning" on the hub and track pages |
| `paused` | stopped for now, will return | "Paused, finished and dropped" |
| `done` | finished | same section |
| `dropped` | stopped for good | same section, with your note |

Pausing and resuming:
```powershell
.\scripts\set-progress.ps1 -Track cs -Course dsa-datacamp -Status paused -Note "Exams until Jan 10"
.\scripts\set-progress.ps1 -Track cs -Course dsa-datacamp -Status in_progress -Note ""
```

### 3.4 Progress without numbers
If the course has no total, `-Add 1` still counts, and the dashboard shows "N <unit> done" with no bar.

---

## Chapter 4: Adding and managing courses

### 4.1 Add a course
See [Chapter 2](#chapter-2-setting-up-any-course-or-material).

### 4.2 Change a course's details
Edit `tracks\<track>\courses\<slug>\course.json` in any editor:
```json
{
    "title": "100 Days of Code",
    "url": "https://www.udemy.com/course/100-days-of-code/",
    "why": "Build solid Python fundamentals",
    "status": "in_progress",
    "done": 0,
    "total": 100,
    "unit": "days",
    "started": "2026-12-06",
    "updated": "2026-12-06",
    "replaced_by": "",
    "note": ""
}
```
Then run `.\scripts\build-hub.ps1` to refresh the pages.

### 4.3 Pause, finish or drop
Use `-Status`, with `-Note` to explain ([3.3](#33-statuses)). A dropped course is never deleted. Its notes and projects stay as history.

### 4.4 Finish a course
```powershell
.\scripts\set-progress.ps1 -Track cs -Course dsa-datacamp -Status done -Note "Finished, built 2 projects"
```

### 4.5 Replace a course
When you switch mid-way:
```powershell
# 1. Start the new course
.\scripts\new-course.ps1 -Track cs -Slug mit-6006 -Title "MIT 6.006" -Why "More rigorous than the first course"
# 2. Close the old one and point to the new one
.\scripts\set-progress.ps1 -Track cs -Course dsa-datacamp -Status dropped -Note "Switching to a harder course" -ReplacedBy mit-6006
```

### 4.6 Move a course to another track
1. Move the folder: `Move-Item tracks\cs\courses\<slug> tracks\backend\courses\<slug>`
2. Run `.\scripts\build-hub.ps1`.

### 4.7 Rename a course
- **Title only:** edit `title` in `course.json`, then rebuild.
- **Folder name (slug):** `Rename-Item tracks\<track>\courses\<old> <new>`, then rebuild. Links from old commits are not updated.

### 4.8 Delete a course
Only if you really do not want the history:
```powershell
Remove-Item tracks\<track>\courses\<slug> -Recurse -Force
.\scripts\build-hub.ps1
```
Dropping is usually better than deleting.

---

## Chapter 5: Notes

### 5.1 Where
`tracks\<track>\courses\<slug>\notes\` holds plain markdown files. The build counts them (excluding `README.md`) and shows the count on the course page.

### 5.2 How
1. Create a file, e.g. `notes\day-01-variables.md`.
2. Write in markdown.
3. Run `.\scripts\build-hub.ps1` (so the count updates), then commit and push.

### 5.3 Naming convention
Use sortable names so they show in order on GitHub:
- `day-01-variables.md`, `day-02-loops.md`
- `ch03-trees.md`
- `syllabus.md`, `questions.md`, `cheatsheet.md`

### 5.4 Suggested note template
```markdown
# Topic title
Date: 2026-12-06 | Source: lesson 5

## Key ideas
- ...

## Code
...

## Questions / confusing parts
- ...

## Next
- ...
```

### 5.5 Tracking a syllabus
Make `notes\syllabus.md` with checkboxes:
```markdown
- [x] 1. Complexity
- [ ] 2. Arrays
```
GitHub renders checkboxes. Update progress with `set-progress.ps1` at the same time to keep the bar in sync.

### 5.6 Images and files
Put them in `notes\assets\` and link with `![alt](assets/pic.png)`. Keep files small (the repo is public).

---

## Chapter 6: Projects

Projects live in **their own GitHub repos**. The hub only stores a link.

### 6.1 Link a project
1. Build the project in its own repo (for example `https://github.com/BloodSkyVenerable/blog-api`).
2. Run:
   ```powershell
   .\scripts\add-project.ps1 -Track backend -Course 100-days-of-code -Name "Blog API" -Repo https://github.com/BloodSkyVenerable/blog-api -Summary "FastAPI blog" -Status active
   ```
   `-Status` is `active` (default), `done` or `paused`.
3. Commit and push the hub.

The project appears on the course page and in "Recent projects" on the hub (latest 8, newest first).

### 6.2 Edit or remove a project
Edit `tracks\<track>\courses\<slug>\projects.json`:
```json
[
  { "name": "Blog API", "repo": "https://github.com/...", "summary": "FastAPI blog", "status": "done", "added": "2026-12-06" }
]
```
Change `status`, `summary`, or delete the whole `{ ... }` block (watch the commas), then rebuild.

### 6.3 A project that spans several courses
Add it to each course with `add-project.ps1` (same repo, different course).

---

## Chapter 7: Tracks

### 7.1 Create a track
```powershell
.\scripts\new-track.ps1 -Name ai -Title "Artificial Intelligence" -Goal "Understand and build ML systems"
```
`-Name` is the folder name (lowercase, no spaces). Tracks start empty.

### 7.2 Edit a track
Edit `tracks\<name>\track.json` (`title`, `goal`), then rebuild.

### 7.3 Remove or rename a track
- **Remove:** `Remove-Item tracks\<name> -Recurse -Force`, then rebuild.
- **Rename the folder:** `Rename-Item tracks\old new`, edit `"name"` inside `track.json` to match, then rebuild.

---

## Chapter 8: Publishing to GitHub

### 8.1 The three commands
```powershell
git add -A
git commit -m "progress: day 5 of 100 days"
git push
```

### 8.2 Good commit messages
- `progress: backend 100-days day 5`
- `course: add unity-csharp-basics to unity`
- `notes: cs dsa arrays`
- `project: link blog-api`

### 8.3 What happens next
1. GitHub receives your push.
2. The **Build hub** workflow runs (Actions tab). It rebuilds the READMEs and commits any changes with `[skip ci]`.
3. The dashboard at https://github.com/BloodSkyVenerable/learning-hub refreshes.

### 8.4 The workflow runs when
- you push changes to `course.json`, `projects.json`, `track.json`, `notes/` or `scripts/`
- every day at about 03:00 UTC
- you start it manually: Actions → Build hub → Run workflow

### 8.5 If push says "rejected" or "behind"
The workflow's bot commit changed files on GitHub. Pull it first:
```powershell
git pull --rebase
git push
```

### 8.6 Working on two machines
Always `git pull` before you start and `git push` when you finish.

---

## Chapter 9: How it works under the hood

```mermaid
flowchart LR
    A["You edit course.json, notes, projects.json"] --> B["build-hub.ps1"]
    B --> C["Course README"]
    B --> D["Track README + status.json"]
    B --> E["Hub README dashboard"]
    E --> F["git push"]
    F --> G["GitHub Actions rebuilds"]
    G --> H["Dashboard on GitHub"]
```

| Script | Purpose |
|---|---|
| `new-track.ps1` | creates `tracks/<name>/` with `track.json` |
| `new-course.ps1` | creates the course folder, `course.json`, `projects.json`, `notes/` |
| `set-progress.ps1` | edits `course.json` fields |
| `add-project.ps1` | appends to `projects.json` |
| `build-hub.ps1` | reads all JSON and writes every README plus `status.json` |
| `common.ps1` | JSON and path helpers used by the others |

Every script finishes by calling `build-hub.ps1`, so the READMEs are always current after a command. If you edit JSON by hand, run it yourself.

**Dashboard sections (retro quest-log theme)**
- *Active quests*: courses with `in_progress`, most recently updated first.
- *Guilds*: one card per track, with level, progress and counts.
- *Loot*: the 8 most recently added projects.
- *Quest archive*: paused, finished and dropped courses, with notes.

**XP and levels**
- Every progress step (a course's `done` count) is worth 10 XP.
- Player level = 1 + total XP / 500. Guild (track) level = 1 + track XP / 200.
- To change the rules, edit `$XP_PER_STEP`, `$XP_PER_LEVEL` and `$XP_PER_GUILD_LEVEL` at the top of `scripts/build-hub.ps1`, then run the script.

**Colours:** each track gets one of four border colours, chosen from the track name. The card art lives in `assets/` and is regenerated on every build.

---

## Chapter 10: Editing files by hand

You may edit these:
- `course.json`, `track.json`, `projects.json`
- anything in `notes/`
- scripts, if you know PowerShell

Do not edit (they are overwritten):
- `README.md` at the root, in tracks, and in courses
- `status.json`

JSON rules:
- Text is in double quotes. Numbers have no quotes.
- No trailing comma after the last item.
- Save as UTF-8.
- Valid `status` values: `in_progress`, `paused`, `done`, `dropped`.

After hand edits: `.\scripts\build-hub.ps1`, then publish.

---

## Chapter 11: Troubleshooting

| Problem | Fix |
|---|---|
| "running scripts is disabled" | Use [Step 3 of chapter 1](#13-one-time-setup-on-a-machine) (Option A or B). |
| `git` not recognised | Restart PowerShell or use the full path ([Step 4](#13-one-time-setup-on-a-machine)). |
| "Track '...' not found" | Check the spelling against the folder names in `tracks\`. |
| "Course '...' not found" | Use the **folder name** (slug), not the title. |
| "Course '...' already exists" | Pick another slug. |
| Dashboard did not change | Did you push? Open the Actions tab and check the run. |
| Push rejected | `git pull --rebase`, then `git push`. |
| No sign-in window | Run the push in your own terminal, or install `gh` and run `gh auth login`. |
| Strange characters (`â–ˆ`) in the console | Display issue only. The files are fine and GitHub shows blocks correctly. |
| JSON error after hand edit | Check commas and quotes. A JSON validator helps. |
| Workflow failed | Actions → open the run → read the red step. Usually a JSON typo. |
| Mistake in progress | `set-progress.ps1 -Done <correct number>`. |

---

## Cheat sheet

```powershell
# one-time
cd d:\github_progress

# add a track
.\scripts\new-track.ps1 -Name ai -Title "AI" -Goal "..."

# add a course
.\scripts\new-course.ps1 -Track ai -Slug ml-basics -Title "ML Basics" -Why "..." -Url "..." -Total 30 -Unit lessons

# progress
.\scripts\set-progress.ps1 -Track ai -Course ml-basics -Add 1
.\scripts\set-progress.ps1 -Track ai -Course ml-basics -Done 10
.\scripts\set-progress.ps1 -Track ai -Course ml-basics -Status paused -Note "why"
.\scripts\set-progress.ps1 -Track ai -Course ml-basics -Status dropped -Note "why" -ReplacedBy other

# project
.\scripts\add-project.ps1 -Track ai -Course ml-basics -Name "X" -Repo https://github.com/... -Summary "..."

# rebuild after hand edits
.\scripts\build-hub.ps1

# publish
git add -A; git commit -m "message"; git push
```
