# KNOWLEDGE — game-scheduler

Accumulated caveats surfaced while operating or debugging this tool. Newest entries at the top.

## gs-watcher（2026-08-19）

**What**: 獨立程序 `gs-watcher.ps1`，在 game-scheduler 之外監視其生死，記錄 exit code 和死亡時機。

**Why**: game-scheduler 被 hard kill 時自身 log 來不及寫，無法得知原因。gs-watcher 獨立生存，用 `WaitForExit()` 拿到 exit code：0=正常 exit（game-scheduler 自身也會 log）；1=被 taskkill /F 或 Task Manager 強殺；-1073741510=Ctrl+Break。

**log 路徑**: `0AutoLog\gs-watcher_yyyy-MM-dd_Log.txt`（prepend 格式）

**關鍵行**:
- `EXITED PID=xxx exitCode=1` → 被外部強殺（最重要的診斷線索）
- `ALERT: GS missing PID=xxx` → poll 偵測到消失（距 EXITED 最多 20 秒）

**持久化**: Startup 捷徑 `GameScheduler-Watcher.lnk`（`%APPDATA%\...\Startup\`）；登入時自動啟動。不使用系統排程，方便管理（可直接刪捷徑）。

**auditpol（選做）**: 若要知道「誰」發出 kill（Security Event 4689 Subject），需以系統管理員身份執行一次 `enable-process-audit.ps1`。此為補充，不在 Startup；gs-watcher 本身已足以診斷大多數情況。

## hard-kill-investigation-2026-08-19（2026-08-19）

**What**: 08-19 17:04 消失的完整調查結論。

**時間軸**:
- 16:19–16:36: SikuliX java.exe 連續 crash（JIntellitype.dll access violation 0xc0000005）
- 16:52: 第一次 game-scheduler 消失（無 exit log = hard kill）
- 16:54:23: 使用者重啟 game-scheduler
- 17:04:25: 最後一次 tick，正常
- 17:05:33: claude.exe Application Hang（Quiesce 類型 = Claude Code 自動更新）
- 17:05:41: CoworkVMService 停止（Claude 更新觸發）

**確認排除的原因**:
- Sleep/Hibernate：System Event Log 無 41/42/107 事件
- powershell.exe crash：Application Event Log 無 WER 1000 事件
- JIntellitype.dll 直接影響：crash 在 16:36 就停了，game-scheduler 17:04 仍正常

**疑似原因**: Claude Code 自動更新（17:05）前後有 process kill 動作，但時間差（17:04 vs 17:05）無法直接證實是更新 installer 殺掉 powershell 程序。Nox 也同時消失，符合多程序同時被終止的模式。下次消失時看 gs-watcher log 的 exitCode 確認。

**JIntellitype.dll 問題**: 這是 SikuliX 本身的 bug，與 game-scheduler 消失無關，需另外排查（SikuliX 升版或移除 JIntellitype）。

## skills-dir-junction（2026-08-18）

**What**: `.claude/skills/game-scheduler/` 是 directory junction，指向 `<DROPBOX-ROOT>\Game\game-scheduler\`。實體只有 Dropbox 那一份。

**Why**: 過去 `.claude/skills/` 維護獨立副本，與 deploy.ps1 部署的 Dropbox 版本各自更新，造成 SKILL.md 落後（14 KB vs 18 KB），下次讀 skill 就拿到舊資訊。Junction 讓 Claude Code 讀 skill 時直接從 Dropbox 讀，永遠是最新版，不需要手動同步。

**操作**: junction 用 `cmd /c mklink /J` 建立（不需 admin）；file symlink 需要 admin，跨磁碟也不支援 hard link，所以選 directory junction。

## exit-logging（2026-08-18）

**What**: 加了三層 exit 記錄機制，讓 scheduler 消失時 log 留下原因。

| 情境 | log 訊息 |
|---|---|
| 使用者點「離開」 | `GameScheduler exiting (user request)` + `GameScheduler stopped` |
| `Application::Run()` 本身 exception | `GameScheduler CRASHED: <message>` + `GameScheduler stopped` |
| menu click handler exception | `ERROR <Stop/Sync/Readme/Pause/Startup>: <message>` |
| 硬殺（taskkill /F、Task Manager）| 無 log（OS 直接終止，PowerShell 來不及執行任何 cleanup） |

**Why**: 原本 `Application::Run()` 完全沒有 try/catch，menu click handler 也沒有；只要其中一個丟出未捕捉的 exception，process 靜默退出，log 什麼都不留，無從診斷。

**Fix**: `$menuExit.add_Click` 在 `Application::Exit()` 前先寫 log；`Application::Run()` 包 try/catch；Stop/Sync/Readme/Pause/Startup 五個 click handler 分別包 try/catch。

**診斷流程**: scheduler 消失後，看 `game-scheduler_yyyy-MM-dd_Log.txt` 頭部（prepend 格式，最新在最上面）。有 `exiting (user request)` → 使用者主動退出；有 `CRASHED` → exception；有 `ERROR <名稱>` → 哪個 menu handler 炸了；頭部沒有任何停止訊息 → 硬殺（只能從 Event Log 或外部工具追查）。

## menu-handlers-no-try-catch（2026-08-18）

**What**: Stop/Sync/Readme/Pause/Startup 五個 menu click handler 原本沒有 try/catch。

**Why**: 這些 handler 裡的 exception 在 PowerShell WinForms 環境行為未定義，可能靜默呑掉、也可能讓整個 message loop 炸掉。最壞情況是 scheduler 無聲退出。

**Fix**: 每個 handler 加 `try/catch { Write-SchedLog "ERROR <Name>: $_" }`，exception 記錄後繼續跑，不傳播到 WinForms loop。

## EveningResetDate-vs-SyncArchive-race

**What**: Evening reset at hour >= 21 deletes local finish semaphore for Nikke/GF2 so they can run a second round. If a robocopy SyncArchive background job (NAS pull pass) started 1–2 seconds earlier, it can restore the just-deleted file from NAS, silently re-blocking the second round.

**Why**: SyncArchive (Invoke-SyncAndArchive) runs every Tick as a background Job with /XO. The NAS copy of the semaphore still existed when the job started, so pull pass sees local file missing and copies it back.

**Fix**: EveningResetDate block now deletes both the local file and the NAS copy ($NASGamePath\Ankulua\0AutoLog\Detail\<filename>) in the same reset pass. Deleting both eliminates the robocopy source, so no pull-pass race can restore it.

## tray-app-silent-crash

**What**: The game-scheduler tray process died silently at ~04:12 (observed 2026-08-16). No Windows Error Reporting entry, no reboot. The WinForms message loop absorbed the crash without logging anything.

**Why**: Invoke-Tick had no try/catch. An unhandled exception in the timer callback propagated up and killed the process silently.

**Fix**: Wrapped the entire Invoke-Tick body in try/catch. Exceptions now log as "ERROR in Tick: <message>" and the tray app keeps running.

## hour-lt-4-gate-preserved

EveningResetDate logic coexists with the existing "hour < 4 → skip" gate. The gate returns early before any game triggers (not before EveningResetDate). EveningResetDate only fires at hour >= 21, so the two conditions never conflict.
