---
name: game-sikulix-index
description: Load first for ANY game automation task -- system architecture, active scripts, key paths, critical rules, and which functional SKILL to go to next. Use before analysing or editing Nikke.py / GF2.py / PokeCard.py / common.py / game-scheduler.ps1.
license: MIT
version: v1.3.7
metadata:
  hermes:
    tags: [sikulix, game-automation, index, reference, nikke, gf2, gf, ankulua, nox, mumu]
    category: dev
    related_skills: [game-log-bridge]
---

# game-sikulix-index

## Loading

When this asset is loaded, before doing any work:

1. Read `README.md` to confirm what this asset is for and what "done" looks like.
2. If the current task conflicts with any goal bullet in README.md, stop and clarify with the user before proceeding.

> **Purpose: consult before any game automation task for a fast system orientation.**
> This SKILL is an index, not an SOP — concrete steps live in each functional SKILL; this file only answers "where" and "what".

---

## System Architecture

| Layer | Component | Description |
|---|---|---|
| Remote connection (NIKKE/GF2/PokeCard) | Chrome Remote Desktop (CRD) | NIKKE/GF2/PokeCard connect to the remote laptop via CRD to control the respective app or emulator |
| Local emulator (GF only) | Nox emulator | GF connects directly to the local Nox emulator, no CRD |
| Laptop emulator (PokeCard only) | MUMU emulator | PokeCard runs inside MUMU emulator on the remote laptop (Android environment) |
| Local click engine | SikuliX 1.1.0 | Runs on the home desktop (<HOME-MACHINE>), matches screenshots and controls game windows |
| Automation framework | Ankulua | Ankulua scripts run inside Nox; SikuliX/Ankulua intersection is the SikuliX click on the Ankulua app icon / start button, present in both `RebootV4.py` and `Ankulua.py` (see section below) (2026-10-14 實測) |
| Watchdog | RebootV4.py | Scheduler watchdog script (running status: see "RebootV4 Is Not an Obstacle" section; 2026-10-14 實測); NIKKE/GF2 are triggered by game-scheduler.ps1 `Invoke-Tick` via `Invoke-Bat` (2026-10-14 實測); Ankulua/Bahamut click responsibility moved to independent SKLs |
| PS scheduler | game-scheduler.ps1 | Replaces RebootV4's "when to trigger" logic; WinForms tray resident, auto-ticks every 5 minutes (`$IntervalMin = 5`; 2026-10-14 實測) |

**Current flow (legacy):** RebootV4 5-min loop → calls game scripts conditionally → scripts screenshot-click in their own environment → log written to Dropbox/0AutoLog → push-log.ps1 (Task Scheduler `GameLogBridge_Push`, every 10 min) mirrors (`/MIR` only) to `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog`; ≥1-day-old logs are archived to NAS by game-scheduler `Invoke-SyncAndArchive` (2026-11-27 B10; `GameLogBridge_Pull` disabled); game-scheduler.ps1 also runs its own separate `Invoke-SyncAndArchive` (three NAS steps in code order Pull→Archive→Push, called in each tick; game-scheduler.ps1:370, 2026-11-06 實測).

**Current flow (new architecture, deployed):** game-scheduler.ps1 tray resident → auto-tick every 5 min (`$IntervalMin = 5`; 2026-10-14 實測) → evaluate trigger conditions → invoke `.bat` to launch independent SikuliX SKL (non-blocking) → SKLs coexist safely via semaphore.

---

## Active Scripts

| Script | Game | Status | Notes |
|---|---|---|---|
| `RebootV4.py` | — | File present, mtime 2026-07-31 23:03 (running status: see "RebootV4 Is Not an Obstacle" section; 2026-10-14 實測) | Main control flow; periodically restarts Nox; triggers game scripts conditionally |
| `Nikke.py` | NIKKE (Victory Goddess) | Active | CRD to remote laptop, controls PC app; modules: MissionSpe/Balalink/InfinitePass/FrontlineBase |
| `GF2.py` | Girls' Frontline 2: Exilium | Active | Completes daily tasks; CRD to remote laptop, controls PC app (not Android/Nox) |
| `PokeCard.py` | Pokemon TCG Pocket | Active | CRD to remote laptop, MUMU emulator on laptop; `RunSelfPVP(win_target)` runs self-PVP for all configured accounts in a single `Game_run()` loop (accounts interleaved); `RunPool(target, win_target, run_account1, run_account2)` runs the selected accounts one after another |
| `RemoteReboot.py` | (scheduler utility) | Active | game-scheduler 每日 04:00 清理後觸發；OpenRemote + `utility.RebootRemoteByChrome()` 重開遠端筆電；自己持鎖。bat：`SKLRemoteReboot.bat` |
| `GF.py` | Girls' Frontline 1 | Low-frequency | Simple repetitive tasks; direct Nox local connection, no CRD |
| `libs/common.py` | — | Shared | Base library for all scripts (pic_click, Semaphore, CapturePic, etc.) |

**Before starting: scan target script for local function overrides**

Each `.py` script may define local functions that shadow `common.py` (e.g. `Ending()`, `DropboxEnd()`); `import` does not warn you. Before editing, search for local `def` in the target script:

```powershell
# Scan for local def in target script
Select-String -Path "<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\<script>.sikuli\<script>.py" -Pattern "^def "
```

---

## SikuliX / Ankulua Intersection

SikuliX and Ankulua **do not share a framework**. The only intersection: SikuliX clicks the Ankulua app icon and floating start button (done in both `RebootV4.py` and `Ankulua.py`; 2026-10-14 實測), then Ankulua runs autonomously.

```python
# Key image matches in RebootV4.py to launch Ankulua
pic_click("1697446410799.png")                          # Ankulua app icon
pic_click(Pattern("1697446584877.png").similar(0.80))  # Ankulua floating start button
```

**GF daily tasks Ankulua script** (`<DROPBOX-ROOT>\Game\Ankulua\GirlsFrontline\`): runs autonomously inside Nox via Ankulua, unrelated to SikuliX. Not expanded in this index.

**`restartNox()` is defined in `RebootV4.py` (:105)**, and `Ankulua.sikuli/Ankulua.py` has its own copy `restartNox_inner()` (:78; called at :196, :199, :202, :225, :232; 2026-12-11 實測). GF's Ankulua Lua scripts (inside `GirlsFrontline/`) do **not** contain `restartNox()` — Nox restart is provided by the outer layer. For GF-related Nox restart issues, check `Ankulua.sikuli/Ankulua.py` first, then `RebootV4.py`, not the Lua scripts.

---

## Schedule Responsibility Split (New Architecture)

Previously RebootV4 handled both "when to trigger" and "screen click execution". The new architecture separates them:

| Responsibility | Old architecture | New architecture (deployed) |
|---|---|---|
| When to trigger | RebootV4 5-min loop | game-scheduler.ps1 (tray resident, every 5 min; `$IntervalMin = 5`, 2026-10-14 實測) |
| Ankulua clicks | RebootV4 embedded SikuliX call | Ankulua.sikuli independent SKL (acquire semaphore → execute → release) |
| Bahamut clicks | RebootV4 embedded | Bahamut.sikuli independent SKL (writes finish semaphore on completion) |
| NIKKE / GF2 scheduling | RebootV4 embedded | game-scheduler.ps1 `Invoke-Tick` triggers Nikke and GF2 via `Invoke-Bat`, skipping a project whose finish semaphore for today exists (2026-10-14 實測) |

**Not yet migrated to game-scheduler:**
- `restartNox()` — force-restarts Nox emulator; defined in `RebootV4.py`, not moved to game-scheduler (no `restartNox` in `game-scheduler.ps1`). `Ankulua.py` carries its own `restartNox_inner()`, so the Ankulua loop does not depend on RebootV4 for it (2026-11-06 實測).

**SKL paths:**
- `SKL\Ankulua.skl` + `SKL\Ankulua.bat`
- `SKL\Bahamut.skl` + `SKL\Bahamut.bat`
- `SKL\PokeCard.skl` + `SKL\PokeCard.bat` (manual trigger only)
- `<DROPBOX-ROOT>\Game\game-scheduler\game-scheduler.ps1`

**Semaphore role in the new architecture:**
- Ankulua SKL must acquire semaphore (`RemoteRun_lock.txt`) before any screen operation.
- Bahamut SKL writes a finish semaphore (`Detail\Bahamut_Bahamut_{yyyy-MM-dd}_Log.txt`) after completion so game-scheduler can determine whether today's run is done.
- game-scheduler does not wait on or queue for the semaphore (queue layer removed in v1.4.0). `Invoke-Bat` only blocks launching the same project twice (`Test-GameRunning` → log `skip: already running`); waiting is done by each game script's own `common.Semaphore(..., "wait")`, which has no timeout. When it tracks no running process and the lock file exists, the scheduler clears an orphan lock (if no `java.exe -r` process is running; otherwise it logs a WARNING). (2026-10-14 實測)

**Related sub-plans:**
- Main plan: `~/.claude/plans/glittery-hopping-forest.md` (2026-10-14 實測: file not found)
- Sub-plans: `plan-ankulua-sikuli.md`, `plan-bahamut-sikuli.md`, `plan-game-scheduler-ps.md`, `plan-task-scheduler-setup.md`, `plan-rebootv4-trim.md`

---

## Key Paths

| Purpose | Path |
|---|---|
| Script root | `<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\` |
| Shared library | `<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\libs\common.py` |
| Live log (Dropbox) | `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\` |
| Detail log | `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail\` |
| Log mirror (push-log.ps1 `$dst`) | `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog\` (2026-10-14 實測: the former `<DROPBOX-REAL-ROOT>\...` path does not exist) |
| NAS archived log | `<NAS-SMB>\OldData\00 Old Game Log\Record\` |
| game-automation git-dir | `<GIT-DATA-ROOT>\game-automation.git` |
| game-automation working-tree | `<DROPBOX-ROOT>\Game\` |
| Semaphore lock file | `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\RemoteRun_lock.txt` |
| push-log script | `<WORK-SCRIPT>\dropbox-game-bridge\push-log.ps1` |
| log query tool | `<WORK-SCRIPT>\game-log-query\game-log-query.ps1` |
| game-scheduler | `<DROPBOX-ROOT>\Game\game-scheduler\game-scheduler.ps1` |

**game-automation git usage** (paths differ from a standard repo):
```bash
# Must specify git-dir and work-tree
git --git-dir="<GIT-DATA-ROOT>/game-automation.git" --work-tree="<DROPBOX-ROOT>/Game" <command>
# Set for current shell
export GIT_DIR="<GIT-DATA-ROOT>/game-automation.git"
export GIT_WORK_TREE="<DROPBOX-ROOT>/Game"
```

---

## Critical Rules (Read Before Starting)

### git add: Staged Files Only

The game-automation working-tree is a live Dropbox folder. `git status` often shows unrelated changes (GirlsFrontline images, PokeCard.py side edits, `utility$py.class`, etc.).

```bash
# Correct: stage only files changed in this task
git add GF2.sikuli/GF2.py GF2.sikuli/GF2.skl

# Wrong:
git add -A   # or git add .
```

Always run `git status` before committing to confirm only expected changes are staged.

### pic_click: Random Click Within Matched Region

`common.pic_click(pattern)` clicks a **random point** within the matched image region, not a fixed coordinate. If the crop is larger than the actual clickable area, it can click outside or on adjacent elements. Always use `pic_click(pattern)` in production scripts; never hardcode `click(Location(x, y))` from probe scripts.

### SikuliX 一律用 64 位元 Java

使用者 2026-11-08：「先試試看用 64位元的 如果可行就都用新的就好」（當天實跑可行）。任何載入 `SKL\sikulix.jar` 的指令（含自己寫的離線比對工具）用 `SKL\runsikulix.cmd` 或 `<JDK64-DIR>\bin\java.exe`，不用 32 位元 Java：會弄壞所有腳本共用的 `%APPDATA%\Sikulix\SikulixLibs_*`（發生過 2026-11-06、11-08、12-05）。2026-12-05 使用者裁示移除 32 位元 Java 8，目前 PATH 與 `.jar` 雙擊都指向 64 位元；Java 若被重裝或自動裝回，先查 `where java`。復原步驟：`game-fix/references/sop-run-validate.md`；先前事故：game-scheduler `items/done-scheduler-launch-native-lib-collision-20261106.md`。

### Semaphore Lock Mechanism

Any CRD open/close operation (`OpenRemote()`/`CloseRemote()`) must acquire the `RemoteRun_lock.txt` lock first; release it in `try/finally`. This lets scripts coexist safely with other scripts holding the lock, and with RebootV4 if it is started (its running status: see "RebootV4 Is Not an Obstacle" section; 2026-10-14 實測).

### RebootV4 Is Not an Obstacle

RebootV4 is not something to stop. 2026-10-14 實測: no RebootV4 was found in (a) running processes' CommandLine, (b) Task Scheduler Actions, (c) startup folders (user and all-users), (d) Run keys (HKCU / HKLM); `SKL\RebootV4.bat` (mtime 2026-08-04 04:32) and `RebootV4.sikuli\RebootV4.py` (mtime 2026-07-31 23:03) still exist, and `restartNox` is still defined in the latter. If RebootV4 is detected during agent work, do not stop it. Correct approach:
- Scheduling tasks: wait for game-scheduler.ps1 poll window (every 5 min; `$IntervalMin = 5`, 2026-10-14 實測); do not try to stop RebootV4
- Ankulua screen operations: confirm semaphore is free (`RemoteRun_lock.txt` absent), then trigger
- Any screen-requiring operation: use semaphore mechanism to coexist with other scripts (and with RebootV4 if it is started)

### SikuliX Screenshot Naming

SikuliX IDE defaults to numeric timestamp filenames (e.g. `1756267837785-1.png`). Naming convention: `<game>-<element>.png` (e.g. `nikke-lobby.png`, `gf2-buy-button.png`). **Do not batch-rename all at once**; rename only images you open during maintenance, one at a time. Commit message format: `rename: <game> <old> -> <new>`. Full SOP in `game-automation-ops`.

### RunCMD/RebootRemote Depends on a Pre-Opened Remote CMD Window

`utility.RunCMD()` (`libs/utility.py:105`, shared — not Nikke-specific) finds a CMD window on the remote desktop by image match and types into it. **After the remote machine reboots, that CMD window does not come back automatically**, so `RunCMD` silently fails (`RunCMD Fail: <cmd>` in the log), and since `Reboot.bat` also depends on `RunCMD`, `RebootRemote` fails too — the failure can compound for hours until someone manually reopens the CMD window on the remote desktop.

Diagnostic log keyword: `RunCMD Fail:` repeating every ~80s across Nikke/GF2/PokeCard logs = this known dependency, not a new bug. Known but deliberately unfixed (decided 2026-08-14). Full incident timeline, verified caller list, and possible fix directions: wiki page **Game Automation System** § RunCMD 依賴 CMD 視窗.

### Must Confirm Before Terminating Process

When a blank SikuliX IDE process (no `-r` arg) is holding the semaphore lock — even if it matches the known RebootV4 restart artifact — always confirm with the user before terminating the process.

---

## Available Tools (SKILLs)

### Loadable now

| SKILL | Capability | When to use |
|---|---|---|
| `game-log-bridge` | 3-tier log archival architecture + push-log.ps1 explanation | Checking log mechanism, diagnosing log backlog |
| `game-scheduler-index` | game-scheduler trigger rules/paths/update flow index | Before modifying game-scheduler.ps1 |

### Parked in `skills/_inbox/` — NOT loadable via `Skill()` (2026-08-27)

These four have broken frontmatter (no `name`/`description`, or the file is a
raw script), so they were parked pending repair. **Read the file directly by
path; `Skill("<name>")` will not resolve.**

| Parked SKILL | Capability | Read at |
|---|---|---|
| `game-automation-ops` | Scheduling diagnosis SOP, bat fix checklist, finish semaphore explanation, per-game known issues, SikuliX screenshot naming SOP | `skills/_inbox/game-automation-ops/SKILL.md` |
| `game-sikulix-nikke` | Nikke.py KNOWLEDGE INDEX + function-level CODE INDEX (1321 lines) | `skills/_inbox/game-sikulix-nikke/SKILL.md` |
| `game-sikulix-gf2` (2026-11-09 已升為正式 skill，`Skill("game-sikulix-gf2")` 可載入) | GF2.py KNOWLEDGE INDEX + function-level CODE INDEX | `skills/game-sikulix-gf2/SKILL.md` |
| `game-scheduler` | game-scheduler.ps1 source (the SKILL.md *is* the script) | `skills/_inbox/game-scheduler/SKILL.md` |

### Moved out of skills/ entirely

- `game-sikulix-screen-capture` — content now lives in the wiki page **Game Automation System** (screenshot limits, CRD open/close validation, lock boundary). Original preserved at `skills/_inbox/_done/game-sikulix-screen-capture/`.

---

## Reference Resources

| Resource | Location | Content |
|---|---|---|
| System background | `llm-wiki/wiki/game-automation-system.md` | 4-game automation architecture + log mechanism baseline, incident history, open long-term TODOs (Git backup scope/NAS log archive/image cleanup) |
| Cross-session collab protocol | `commands/game-shared-change-guard.md` | Checklist before editing common.py/game-scheduler.ps1, cross-script causal claims, or "already fixed" claims |
| wait-click fail reduction tracking | `plans/game-wait-click-fail-reduction/game-wait-click-fail-reduction.md` | Ongoing audit+fix Contract for `pic_click(method="wait")` Failed events across all 5 scripts |
| Log query tool | `<WORK-SCRIPT>\game-log-query\game-log-query.ps1` | Query daily summary, exceptions, cross-day reports |
| Home device list | `project/repeatable/home-life/home-devices/` | Desktop specs, ASUS TS10 VivoStick, Nox install status |
| Schedule split main plan | `~/.claude/plans/glittery-hopping-forest.md` (2026-10-14 實測: file not found) | RebootV4 schedule responsibility split architecture, 5 sub-task status |
| game-scheduler README | `<DROPBOX-ROOT>\Game\game-scheduler\README.md` | Tray scheduler operation, autostart setup, manual trigger guide |

### Common log query commands

```powershell
# Today's summary (check for exceptions)
& "<WORK-SCRIPT>\game-log-query\game-log-query.ps1" -Action summary

# Exceptions on a specific date
& "<WORK-SCRIPT>\game-log-query\game-log-query.ps1" -Action exception -Date 2026-07-31

# Latest log status
Get-ScheduledTask -TaskName "GameLogBridge_Push" | Select-Object State, LastRunTime, LastTaskResult
```

---

## KNOWLEDGE INDEX

No known errors or caveats recorded yet for this asset.

---

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `README.md` — understand the intended outcome.
2. Check the personal LLM wiki for any prior caveat matching the current task.
3. Use the capabilities listed in this SKILL to reach the outcome.
4. Self-review against `README.md`'s goal-form bullets before declaring done.
5. If a new error or caveat surfaces that future runs should avoid, record it via `/wiki-save` to the personal LLM wiki instead of an asset-local file.
6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
7. Deliver only when the goal bullets are satisfied.
