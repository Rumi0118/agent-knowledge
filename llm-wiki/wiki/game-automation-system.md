---
title: Game Automation System
type: entity
tags: [game, sikulix, ankulua, automation, powershell]
created: 2026-08-20
sources:
  - sources/2026-08-20-001-memory-import/project_sikulix_game_automation.md
  - sources/2026-08-20-001-memory-import/project_sikulix_stray_ide_process.md
  - sources/2026-08-20-001-memory-import/project_nikke_runcmd_dependency.md
  - sources/2026-08-26-028-memory-home-project-sikulix-game-automation/memory-home-project_sikulix_game_automation.md
  - sources/2026-08-26-029-memory-home-project-nikke-runcmd-dependency/memory-home-project_nikke_runcmd_dependency.md
  - sources/2026-08-26-030-memory-home-project-sikulix-stray-ide-process/memory-home-project_sikulix_stray_ide_process.md
  - sources/2026-08-26-031-memory-home-project-game-scheduler-semaphore-design/memory-home-project_game_scheduler_semaphore_design.md
  - sources/2026-08-20-002-skill-knowledge-import/game-scheduler-KNOWLEDGE.md
  - sources/2026-08-20-002-skill-knowledge-import/game-scheduler-PURPOSE.md
  - sources/2026-08-20-002-skill-knowledge-import/game-automation-ops-KNOWLEDGE.md
  - sources/2026-08-20-002-skill-knowledge-import/game-sikulix-nikke-KNOWLEDGE.md
  - sources/2026-08-23-004-session-20260820-0000-q2-gamelog-compress-recovery/
  - sources/2026-08-23-005-session-20260821-0900-nikke-check-tool-ops-wiki/
  - sources/2026-08-23-006-session-20260821-1824-nas-log-backup-path-fix/
  - sources/2026-08-23-008-session-20260822-0000-pokecard-sikulix-bugs/
  - sources/2026-08-23-009-session-20260823-0000-nikke-openbox-cleanup/
  - sources/2026-08-25-026-session-20260825-0044-pokecard-semaphore-fix/session-20260825-0044-pokecard-semaphore-fix.md
  - sources/2026-08-25-027-session-20260825-1219-pokecard-reboot-bat-window/session-20260825-1219-pokecard-reboot-bat-window.md
updated: 2026-10-20
status: active
---

## Overview

兩套按鍵自動化系統並存，管理 4 款遊戲，24hr 常駐在家用機桌機上運作。
SikuliX 系統透過 Chrome Remote Desktop 控制遠端筆電上的遊戲畫面；Ankulua 系統直接控制家用機本機的 Nox 模擬器。

## 系統架構

### SikuliX 系統

- **根目錄**：`<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\`（路徑名含「Dropbox」是歷史遺留，家用機**無 Dropbox 客戶端**，這是純本機資料夾）
- **RebootV4.sikuli**：檔案仍在（`SKL\RebootV4.bat` 2026-08-04、`RebootV4.py` 2026-07-31）；2026-12-06 實測行程、排程工作、啟動資料夾、Run 機碼皆無 RebootV4，觸發時機由 game-scheduler.ps1 負責。看到它在跑也不要停（見 skill game-sikulix-index「RebootV4 Is Not an Obstacle」）
- **libs/common.py**：共用邏輯（含 `pic_click()` 統一點擊函式）
- **libs/utility.sikuli**：共用步驟（含圖片操作）

現役遊戲（透過 Chrome Remote Desktop 控制遠端筆電）：
| 遊戲 | Script | 執行環境 |
|---|---|---|
| Nikke | `Nikke.sikuli` | 遠端筆電 PC 版 |
| GF2（少女前線2） | `GF2.sikuli` | 遠端筆電 PC 版 |
| PokeCard | `PokeCard.sikuli` | 遠端筆電 MUMU 模擬器 |

保留但非現役：`GF.sikuli`（舊版少女前線）、`MobiDownload.sikuli`、`Mp3Edit.sikuli`、`module.sikuli`、`sample.sikuli`

已封存到 `_archived/`：`RebootSyno`、`RouterFTI`、`SynoHelp`、`tempV4`、`SevenKnightsReBirth`（使用者已退坑，2026-07-20 確認封存）

### SKL 打包機制

穩定腳本打包成 `.skl`，用 `<Name>.bat` 觸發。部署流程：改 `.sikuli` 原始碼 → `Compress-Archive` 重打包覆蓋 `.skl` → 解壓驗證 → git commit（只 add 真正改到的檔案，不用 `-A`）→ push origin+nas。流程固化於 SKILL `game-sikulix-skl-deploy`。

### Ankulua 系統（本機）

- 遊戲：GirlsFrontline（舊版少女前線），跑在**家用機本機 Nox 模擬器**
- 狀態：持續維護中（2026-12 起走 `/game-fix --all`，每天排程正式流程為前提；詳見專案 `project/repeatable/game-automation/ankulua-gf/STATE.md`）
- 外層：`Ankulua.sikuli\Ankulua.py` 由 game-scheduler 每 5 分鐘觸發，負責 Nox／AnkuLua 行程復原（2026-12-05 起，觀察中）
- Code：`<DROPBOX-ROOT>\Game\Ankulua\GirlsFrontline\*.lua`

### game-scheduler.ps1

- 位置：`<DROPBOX-ROOT>\Game\game-scheduler\game-scheduler.ps1`（家用機純本機路徑）
- WinForms tray app，開機啟動，右鍵選單管理
- 每 **5 分鐘**觸發：Ankulua / Bahamut / Nikke / GF2；PokeCard 平常手動觸發（凌晨 01 時當天 daily_reward 完成記號不存在才補跑，v1.5.2 2026-12-15）
- **重要**：每次更新後必須 deploy ps1 到 Dropbox 目錄並驗證啟動（見 [[Claude Tool Rules]] 的 test-before-delivery 規則）
- **Semaphore 設計（雙層鎖）**：RemoteRun_lock.txt 由 Python script（wait→lock→release）和 scheduler（Watch-RunningProcess 清殘留鎖、Stop-GameScripts 強制清）**雙層共管**。Python 確保正常流程 lock/release 成對；scheduler 在 crash 或強制停止後清理殘留。（2026-08-26 確認：game script 仍保有 wait/lock/release 呼叫，注釋「呼叫已移除」是設計意圖，未落地）

**CMD 視窗政策（v1.3.4+）**：

| 遊戲 | WindowStyle | 理由 |
|---|---|---|
| Ankulua | Hidden | 每 5 分鐘觸發，視窗過於頻繁干擾 |
| Nikke / GF2 / Bahamut / PokeCard | Normal | 可見視窗方便確認誰在跑、手動終止 |

**Deploy 協作規則（2026-08-23 確認）**：使用者明確要求功能變更時，`deploy.ps1` 是標準流程步驟，**不需要再確認**——功能請求本身即為 go-ahead。只有在使用者未明確同意的情況下主動部署，才需確認。

## 架構事實更正（2026-08-20）

**⚠️ 重要**：家用機**未安裝 Dropbox 客戶端**。`D:\Dropbox\...` 是純本機資料夾，路徑名是歷史遺留。

**SikuliX 本機架構（容易誤判的事實）**：
- `java.exe`（SikuliX）跑在**本機 <HOME-MACHINE>**，不是遠端 ASUS-BX303U
- SikuliX 透過 Chrome Remote Desktop 的 Chrome **視窗**操控 ASUS-BX303U 畫面
- kill java.exe → 本機 PowerShell 直接執行，**不需 RunCMD 或遠端連線**
- MuMu 模擬器跑在 ASUS-BX303U，kill 本機 java 不會關掉遠端 MuMu

實際 log 流向：
```
家用機 D:\Dropbox\...\0AutoLog
   ↓ push-log.ps1 robocopy /MIR（每 10 分鐘）→ <NAS-DROPBOX-ROOT>\Game\（NAS Dropbox 客戶端上傳）
   ↓ ≥1 天舊檔由 game-scheduler Invoke-SyncAndArchive 封存到 NAS <NAS-SMB>\OldData\00 Old Game Log\Record（2026-11-27 B10 起）
Dropbox cloud → 使用者手機 Dropbox App 瀏覽
```

**bridge script runtime log 統一位置（2026-08-21）**：
`<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\push-log_run.log`（push-log.ps1）
`<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\pull-scripts_run.log`（pull-scripts.ps1）
→ 走 NAS Cloud Sync，遠端手機可查。舊位置（work-script 目錄下）的孤兒 log 已刪除。

**NAS 磁碟機對應表（2026-08-21 確認）**：

| 磁碟機 | UNC 路徑 | 用途 |
|---|---|---|
| `R:` | `<NAS-SMB>\download` | 主要工作區（含 CloudData/ImageShare/Dropbox 層） |
| `O:` | `<NAS-SMB>\OldData` | 舊資料歸檔（Game Log 封存在此） |
| `Z:` | `<NAS-SMB>\Private` | Git bare repo（workflow-backup, game-automation） |

**dropbox-game-bridge 正確路徑**：`<NAS-DROPBOX-ROOT>\Game\`（2026-08-21 更正，舊路徑 `D:\DropboxRealSync` 是 Dropbox Smart Sync placeholder，從未實際同步）

**push-log.ps1 頻率歷程**：2 分鐘 → 10 分鐘（2026-08-21 更改，原因：NAS Cloud Sync 每次 robocopy 都觸發 OAuth re-auth，頻率過高導致 NAS Dropbox sync auth 被撤銷）

## Log 機制

- `Ankulua\0AutoLog\` — 基本 log（給人讀）
- `Ankulua\0AutoLog\Detail\` — 詳盡 debug log（截圖 2-4MB 每張，累積快）；`pic_click` 的 Found/Not Found/Failed **只寫這裡**，基本 log 看不到
- `Ankulua\0AutoLog\Keep\` — 含敏感資訊，不進 Git

**新記錄插在檔案最前面**（不是 append），最新記錄在檔案開頭。

查詢工具：`game-log-query.ps1`（`<WORK-SCRIPT>\game-log-query\`），7 個 action 包括 `hotspots`（找耗時缺口）。

## Log 壓縮與封存

- **壓縮 script**：`<WORK-SCRIPT>\compress-game-logs\compress-game-logs.ps1`
- **SFX 封存目錄**：`<NAS-SMB>\OldData\00 Old Game Log\2026\`
  - Q2 封存：`2604-06.exe`（9,438.6 MB），2026-08-20 完成
  - Q3 預計 auto-trigger：game-scheduler 在 2026-10-01 觸發

**SFX 組裝必須用 `cmd copy /b`**（不能用 `[System.IO.File]::ReadAllBytes()`）：
```cmd
cmd /c "copy /b part1 + part2 output.exe"
```
原因：9GB+ 檔案用 `ReadAllBytes()` 會 OOM；`cmd copy /b` 串流組裝，無記憶體上限。

**踩雷**：
- PowerShell 中 `\d` regex 字元觸發 permission-lifecycle hook，改用 `[0-9]` 代替
- Bash 工具執行含中文的 .ps1 → `$var` 被 POSIX sh 提前解析為空字串；改用 PowerShell 工具呼叫 .ps1

## Git 備份

- 工作目錄：`<DROPBOX-ROOT>\Game\`（`.git` 是指向外部的文字檔）
- git-dir 實際位置：`<GIT-DATA-ROOT>\game-automation.git`（用 `--separate-git-dir` 建立，避開 Dropbox 干擾）
- 遠端：GitHub 私人 repo `<GITHUB-ACCOUNT>/game-automation` + NAS bare repo `<NAS-WORK-SHARE>\claude-game-automation.git`
- **禁止 `git add -A` 或 `git add .`**：只 add 真正改到的檔案

## Skills 目錄 Junction

`.claude/skills/game-scheduler/` 是 directory junction，指向 `<DROPBOX-ROOT>\Game\game-scheduler\`。Claude Code 讀 skill 時直接讀 Dropbox 版本，永遠是最新版，不需手動同步副本。（用 `cmd /c mklink /J` 建立；不需 admin）

## gs-watcher（2026-08-19）

game-scheduler 的外部監視程序 `gs-watcher.ps1`，在 game-scheduler 之外獨立存活：

- `WaitForExit()` 拿到 exit code：`0`=正常退出，`1`=被外部強殺（taskkill /F / Task Manager），`-1073741510`=Ctrl+Break
- log：`0AutoLog\gs-watcher_yyyy-MM-dd_Log.txt`（prepend 格式，最新在最上面）
- 持久化：Startup 捷徑 `GameScheduler-Watcher.lnk`（登入時自動啟動）
- 關鍵診斷行：`EXITED PID=xxx exitCode=1` → 被外部強殺；`ALERT: GS missing PID=xxx` → poll 偵測到消失

**hard-kill 調查（2026-08-19）**：game-scheduler 在 17:04 消失，確認非 Sleep/Hibernate/crash，疑似 Claude Code 自動更新（17:05 `claude.exe Application Hang (Quiesce 類型 = 更新)`）觸發 process kill，但時間差 1 分鐘無法直接證實。下次消失時靠 gs-watcher 的 exitCode 確認原因。

**Claude Code 自動更新特徵（Windows Event Log）**：
- Application Event 1002（`claude.exe Application Hang`，Quiesce 類型）
- System Event 7040（Claude 服務停用）
- System Event 7045（新服務安裝）
- 三者在數秒內同時出現 = 更新事件

**enable-process-audit.ps1**：`<DROPBOX-ROOT>\Game\game-scheduler\enable-process-audit.ps1`
→ 右鍵以 admin 執行一次，啟用 Security Event 4689（記錄誰殺掉哪個 process），一次永久有效。

**WMI Win32_ProcessStopTrace 需要 admin**；不需 admin 的 exit code 替代方案（gs-watcher 用此法）：
```powershell
$proc = Get-Process -Id $pid -ErrorAction SilentlyContinue
$proc.WaitForExit()   # 在 Start-Job 裡執行，不阻塞主 loop
$ec = $proc.ExitCode
```

## Game Scheduler Exit Logging（三層機制）

| 情境 | log 訊息 |
|---|---|
| 使用者點「離開」 | `GameScheduler exiting (user request)` |
| Run() 本身 exception | `GameScheduler CRASHED: <message>` |
| Menu click handler exception | `ERROR <名稱>: <message>`（繼續跑，不傳播） |
| Hard kill（taskkill /F 等）| **無 log**（gs-watcher 的 exitCode 才有記錄） |

診斷流程：看 `game-scheduler_yyyy-MM-dd_Log.txt` 頭部。有 `exiting`→使用者退出；有 `CRASHED`→exception；有 `ERROR`→哪個 handler 炸；什麼都沒有→hard kill，改看 gs-watcher log。

## Scheduler 暫停行為說明

`Invoke-Tick` 執行順序（2026-08-23 確認）：
```
Invoke-SyncCleanup      ← 暫停時仍執行
Invoke-SyncAndArchive   ← 暫停時仍執行
Watch-RunningProcess    ← 暫停時仍執行（回報現有 process 狀態）
if ($script:Paused) { return }   ← 暫停在這裡 skip 觸發
```

**即使暫停，每次 tick 仍會**：
- `Watch-RunningProcess` 回報已觸發遊戲的存活狀態（`Nikke running PID=xxx`）
- `Invoke-SyncAndArchive` 啟動同步 job

→ 暫停後 log 仍顯示「Nikke running」或「SyncArchive job started」是**正常現象，不是 bug**；遊戲不會被重新觸發。

`$script:Paused` 是純 in-memory 變數，程式重啟後重置為 `false`（暫停狀態不持久化）。

## 診斷工具

### gf2txt-1sec-diagnosis
- 適用：Nikke.bat 和 GF2.bat（這兩支 bat 有 `echo [%date% %time%] Done. >> D:\GF2.txt`）
- Done 在 **1 秒內**出現 = SikuliX 從未啟動（bat 中途失敗）；正常執行歷時數十分鐘；完全沒有 Done = bat 還在跑或根本沒被呼叫
- Bahamut / Ankulua / PokeCard 的 bat 無此行，不能用此方法

### finish-semaphore-pattern
- 路徑格式：`Ankulua\0AutoLog\Detail\<Project>_<Project>_<date>_Log.txt`
- **辨識關鍵**：Project 名稱重複兩次（`GF2_GF2_20260820`），一般 detail log 是 `GF2_20260820`（不重複）
- 建立時機：session 完整跑完時由 `common.Semaphore()` 寫入；中途崩潰/watchdog 重啟不建立
- EveningResetDate（時間 ≥ 17:30；2026-12-15 起，2026-10-16 起為 18:30，原為 ≥21 時）重置 semaphore：同時刪本機和 NAS 兩份，避免 SyncArchive robocopy 把 NAS 的舊版拉回來覆蓋（race condition fix）

### screenshot-naming-convention
- 格式：`<game>-<element>.png`（全小寫，連字號，**無 flow 名稱**）
- game 前綴：`nikke` / `gf2` / `pokecard` / `bahamut` / `ankulua` / `rebootv4` / `common`
- 改名策略：維護時摸到哪個 sikuli 資料夾就順手改，不批量——先肉眼確認再改名，只 add 改名的檔案，commit 格式 `rename: <game> <old> → <new>`

### gf2-task-toggle
GF2.py 底部有使用者手動切換任務的注解區塊（BackTitle / LimitEvent / exit 等），每次切換後 git diff 顯示此段有變動是**正常行為**，不是資料損毀；不要自行「修正」。

## 已知問題

### 空白 SikuliX IDE 搶焦點

（2026-12-04 補記）使用者 2026-09-08 澄清：長期開著的空白 IDE 是自己看 code／截圖用的工具，開著本身不是異常；只有打包部署同一份 `.sikuli`、或它搶走滑鼠鍵盤時才需處理（`project/repeatable/game-automation/gf2/items/done-f5-blank-sikulix-ide.md`；nikke `done-blank-sikulix-ide-f5.md` 11-09 結案）。下一句的 RebootV4 成因是它退役前的歷史敘述。

RebootV4 重啟機制偶爾開出無 `-r` 參數的空白 IDE，造成打包衝突或點擊失準。排查：

```powershell
Get-CimInstance Win32_Process -Filter "Name='java.exe' or Name='javaw.exe'" | Select-Object ProcessId, CreationDate, CommandLine
```

找無 `-r` 的 `javaw.exe -jar sikulix.jar`，先問使用者同意再 `Stop-Process`。

**IDE 版本**：這台機器是 **1.1.0**——依據 `Sikulix-new\sikulix.jar` 的 manifest（`Main-Class: org.sikuli.ide.SikuliIDE`）與 jar 內 `Settings/sikulixversion.txt` 的 `sikulixvused=1.1.0`。

**行程特徵**：`javaw.exe -jar ...\Sikulix-new\sikulix.jar`，命令列裡完全沒有 `-r`。這個空白 IDE 會卡住不動並搶走前景視窗焦點。

**兩種症狀的具體字串**：

| 症狀 | 錯誤訊息 |
|---|---|
| (a) 打包衝突 | 同時跑 `Compress-Archive` 打包 `.skl` 時，目標 `.py` 報 `being used by another process` |
| (b) 點擊失準 | log 出現 `RobotDesktop: checkMousePosition... Mouse actions are blocked generally or by the frontmost application` |

症狀 (b) 的實際案例：2026-07-26 debug NIKKE「挑戰」樣板圖時，`NikkeCap6` 重現腳本實測踩到。

**確認規則**：不因為「已知重複發生」而跳過向使用者確認。完整終止＋復原流程（含備份 `.skl` 還原時機）見 skill `game-sikulix-template-recapture` §7.1。

### RunCMD 依賴 CMD 視窗
> **2026-12-01 更正**：`RunCMD` 樣板 `1734311968999.png` 是遠端工作列搜尋（放大鏡）圖示，指令打進 Windows 搜尋框執行，不需要 CMD 視窗；`RunCMD("notepad")` 實測開出記事本。下面「CMD 視窗」說法與 08-14 的時間線是舊誤讀，真正的前置條件是遠端輸入法為英文（注音會把字轉成注音）、Edge 未蓋住 launcher／遊戲視窗；已用 `utility.RemotePrepNew()` 處理（見 nikke `runtime/OPERATION-DETAILS.md`）。

`utility.RunCMD()`（`utility.sikuli/utility.py:105`）的實作是「在遠端桌面 ASUS BX303U 上找到 CMD 視窗圖片 `1734311968999.png`，再用 `slow_type` 打字輸入指令」：

```python
def RunCMD(cmd, idle):
    if (common.pic_click(img("1734311968999.png"), sec=60)):
        common.slow_type(cmd)
        type(Key.ENTER)
    else:
        common.write_log('RunCMD Fail:' + cmd)  # ← CMD 視窗不在就直接跳過
```

遠端機器平常應該有一個 CMD 視窗常駐，但**重啟後 CMD 視窗不會自動恢復**。`Reboot.bat` 也依賴 RunCMD，因此一旦 CMD 視窗消失，**連 RebootRemote 也會連帶失效**。

**適用範圍（2026-09-04 查證，非 Nikke 專屬）**：`RunCMD`/`RebootRemote` 定義在共用的 `libs/utility.py`，grep 直接查證的實際呼叫者：

| 函式 | 呼叫的腳本 |
|---|---|
| `RunCMD` | `PokeCard.py` / `Nikke.py` / `NikkeArkCap.py` / `NikkeCheck.py` / `utility.py` 自身 |
| `RebootRemote` | `PokeCard.py` / `GF2.py` / `Nikke.py` / `NikkeMoneyTest.py` / `NikkeArkCap.py` / `NikkeCheck.py` / `utility.py` 自身 |

Nikke / GF2 / PokeCard 三支現役腳本都可能踩到這個缺陷，不限於下面 2026-08-14 這個 Nikke 專屬的觸發案例。（來源：`project/repeatable/game-automation/sikulix-runcmd-dependency/`，該專案骨架因無獨立治理目標已於 2026-09-09 拆解併入本頁）

**觸發場景實例（2026-08-14 早上，連續失敗約 7.5 小時）**：

| 時間 | 事件 |
|---|---|
| 04:30 | `BackTitle_WhileForceBreak` → 觸發 `RebootRemoteByChrome` |
| 04:40–12:01 | 重啟後 CMD 視窗沒恢復 → `RunCMD Fail` 持續約 7.5 小時 |
| 07:39 | `ExitAPP` 進入無限 right-click 迴圈（另一個 bug，同日修復） |
| 12:01 | CMD 視窗恢復 → `RunCMD` 成功 → NIKKE 重啟 |
| 13:57 | 正常完成 |

**診斷 log 關鍵字**：

| log 訊息 | 意義 |
|---|---|
| `RunCMD Fail: C:\NIKKE_HMT\Launcher\nikke_launcher_hmt.exe` | CMD 視窗不在 |
| `RunCMD Fail: C:\Tools\Reboot.bat` | RebootRemote 也受影響 |
| `RunCMD cmd: C:\NIKKE_HMT\...` | 成功（CMD 視窗已恢復） |

**決定暫不修（2026-08-14）**。根本修法方向：讓遠端機器開機自動開 CMD 視窗（startup folder），或讓 RunCMD 找不到視窗時用 Win+R 主動開一個。

### SikuliX 截圖的隱性失敗（2026-07-25 驗證）

SikuliX 截圖截的是**家用機（<HOME-MACHINE>）自己的螢幕**。Nikke/GF2/PokeCard 跑在遠端筆電、透過 CRD 操作，因此：

| CRD 視窗狀態 | 截圖結果 |
|---|---|
| 開著且可見 | 截得到遠端畫面 |
| 未開 | **只截到家用機桌面——靜默失敗，不報錯但內容是錯的** |

**已驗證的只有 CRD 連線視窗本身的開/關**，遠端遊戲畫面內容的判讀**尚未驗證**。

`utility.py` 的 `OpenRemote()`/`CloseRemote()` 在正確取得 semaphore 鎖的前提下確認可安全操作：`open` 後截圖顯示視窗標題「Chrome 遠端桌面 - ASUS-BX303U」；`close` 後恢復家用機桌面。測試時 RebootV4 常駐監測正在跑、未暫停，semaphore 保護有效。

**open 後截到空白灰色未判定為失敗**——可能是截圖時機早於 CRD 畫面渲染完成。

**鎖的邊界**：點擊/操作腳本（CRD 開關、遊戲流程）**必須先取 semaphore 鎖**；純截圖（`CapturePic`）是唯讀動作，**不需要鎖**。測試腳本殘留必須清除（見 `game-sikulix-run-validate` §A-4）。

### D:\DropboxRealSync 是死路

`D:\DropboxRealSync` 從未連接任何 Dropbox 客戶端（Dropbox Smart Sync placeholder），`push-log.ps1` 對它的 robocopy 已移除（2026-08-20）。正確路徑見「架構事實更正」→ NAS 磁碟機對應表。

## NikkeCheck.sikuli（驗證工具）

- **路徑**：`D:\...\Sikulix-new\NikkeCheck.sikuli\NikkeCheck.py`
- **用途**：常駐式視覺驗證工具，用於確認 Nikke 腳本改動後行為正確
- **入庫**：2026-08-23 commit `6fae35a` 正式納入 game-automation git（2026-08-21 建立但當時未 commit）

**操作規則**：
- 必須用 `OpenBoxEnter()` 圖片比對導航，**不得寫死座標**（`click(Location(x,y))`）
- SikuliX IDE cleanBundle 限制：**不能在 comment 裡用單引號（apostrophe `'`）**，否則打包失敗
- `SCRATCH` 變數是硬編碼的 session 識別字串，每次新 session 前必須手動更新

## PokeCard 腳本（PokeCard.sikuli）

**路徑**：`<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCard.sikuli\PokeCard.py`

### 停止 / 重啟 SikuliX（本機 PowerShell）

```powershell
# 停止（一般情況：PokeCard 未在跑）
Get-WmiObject Win32_Process -Filter "Name='java.exe'" | Select-Object ProcessId, CommandLine
Stop-Process -Id <PID> -Force
Remove-Item "<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\RemoteRun_lock.txt" -ErrorAction SilentlyContinue

# 重啟
Start-Process cmd -ArgumentList "/c `"<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\SKL\PokeCard.bat`""
```

重啟前先確認所有 PokeCard PID 都 kill（`Get-WmiObject` 確認無殘留）；同時跑兩個 java.exe 會互相干擾。

**⚠️ NIKKE 與 PokeCard 同時在跑時的停止規則**（source: sources/2026-08-25-026-...）

若 PokeCard 仍在跑，停止 NIKKE 時**不清鎖** `RemoteRun_lock.txt`。清鎖會讓 PokeCard 失去 semaphore 保護，game-scheduler 下一輪 tick 立即觸發新腳本。正確做法：只 kill 含 `Nikke.sikuli` CommandLine 的 java PID：

```powershell
Get-CimInstance Win32_Process -Filter "Name='java.exe'" |
  Where-Object { $_.CommandLine -like '*Nikke.sikuli*' } |
  Select-Object ProcessId, CommandLine
Stop-Process -Id <PID> -Force
```

### Bug 修復記錄（2026-08-22）

| Bug | 根因 | 修法 |
|---|---|---|
| find_games count 無法匹配 | `==` 判斷；RunSelfPVP 後有 2 個視窗，RunPool 期待 1 個 | 改 `>=`；加 post-assignment 驗證 all accounts 都有 region |
| RunPool 殘留視窗佔資源 | handle_exit 保留視窗供 RunPool 找，但 account2 一直開著 | Game_run() 前先關非本輪 account 的殘留 MuMu 視窗 |
| CRD 假陽性（0 場未打）| `region.exists(img, 0)` 在畫面未載入時就誤判 CRD gone | 等待時間 0 秒 → 15 秒 |
| BackTitle 永久 loop | RunningCheck 成功但畫面無進展時 15 分鐘 timeout 不觸發 reboot | 累計 `stuck_count`，達 2 次（30 分鐘）→ ExitAPP + region=None |
| handle_exit 跳過 ExitAPP | self_pvp 結束後不關視窗，讓 RunPool 的 find_games 直接找到 | 設 STATUS_IDLE 保留視窗（非 bug，是設計調整） |

### BackTitle() → RebootRemote()（NB 重開機機制）

（source: sources/2026-08-25-027-session-20260825-1219-pokecard-reboot-bat-window/session-20260825-1219-pokecard-reboot-bat-window.md）

- 程式碼位置：`PokeCard.py:296-304`
- 觸發條件：遊戲畫面 15 分鐘回不到主畫面（BackTitle timeout），且 `RunningCheck()` 確認遊戲視窗消失
- **reboot_count**：per-session in-memory 計數器，每次 java 重啟歸零，不持久化
- 最多觸發 3 次；`reboot_count > 3` → `STATUS_EXIT` 放棄重試
- Log 確認特徵：`BackTitle WhileForceBreak_Reboot #1`（或 #2、#3）

BackTitle 兩條出路（由 `reboot_count` 決定路由）：

| 路由 | 行為 | 影響範圍 |
|---|---|---|
| `region=None` | 下一輪走 `EnterGame` 重啟遊戲（重啟 MuMu 視窗） | 僅遠端 MuMu |
| `RebootRemote()` | `utility.RebootRemote()` 重開 ASUS-BX303U NB | **整台 NB 重開機** |

> NB 在使用者不知情下重開機 → 先查 PokeCard log 的 `BackTitle WhileForceBreak_Reboot #N`。

### PokeCard.bat CMD 視窗行為（2026-08-25 確認）

bat → runsikulix.cmd → java 全程同步呼叫（無 `start`）。java 跑時 CMD 視窗在；java 結束後 CMD 立刻消失（`exit /b`，無 `pause`）。看不到視窗 = java 早期崩潰退出，不代表「背景跑」。

**待完成（尚未 commit）**：在 `exit /b` 前加 `pause`，讓 CMD 在 java 結束後停住供確認。曾宣稱完成但未 git commit/push，查無 commit 記錄。

### Log 讀取注意

- Log 路徑：`<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\`
- 透過 NAS → Dropbox sync，本機讀到的可能**延遲 2+ 小時**
- `LastWriteTime` 反映 Dropbox sync 時間，非腳本最後寫入時間
- 判斷腳本是否在跑：用 **java process 的 CreationDate** 或 **lock file 是否存在**，不依賴 log 內容時間

## Nikke 腳本已知問題（game-sikulix-nikke-KNOWLEDGE）

### 本地重複定義點擊函式
（歷史狀態；live 無本地定義（`grep` 輸出 0，2026-10-14 實測；範圍：`Nikke.sikuli`、`libs` 下非 `_archived` 的 `.py` 搜 `ClickRandom`））`Nikke.py` 曾本地重複定義 `ExistClickRandom`/`WaitClickRandom`/`WhileClickRandom`，完全沒有透過 `common.` 前綴呼叫共用 lib。掃描舊一代點擊函式呼叫量時，**只算 `common.X` 前綴會嚴重低估**——原掃描顯示 23 次，實際含本地 bare 呼叫共 226 處（10 倍差距）。

### bare 呼叫與 common. 呼叫行為不同
遷移到 `pic_click` 時（對照規則；live 無本地定義（`grep` 輸出 0，2026-10-14 實測），僅供對照舊程式碼使用），舊本地 bare 版（`click + sleep(2) + click(100,100)`）對應 `delay=2, click_away=True`；`common.` 前綴版（`sleep(3)，無額外點擊`）對應 `delay=3`。兩種語法看起來相同，實際參數對應完全不同。

### blocking-poll-timeout
`pic_click(method="exist"/"wait")` 底層是「阻塞輪詢到 timeout」語意——`sec` 給大值但圖片不存在時會空等滿秒才回傳。多處失敗後「整段重跑 `BackTitle()`」比「只重試失敗那一步」慢很多；這是 Nikke 加速計畫的根因。

### stage-needs-unique-feature-image
把流程從全域重試（`StepsRun`）改成單步重試（`common.run_flow + detect_stage`）的前提是**每個 stage 都有獨立特徵圖**。`FrontlineBaseRecycleRoomUpdate` 兩個 stage 共用同一張圖，無法安全拆分，維持原樣。

### undefined-function-infinitepassgetcheck（pre-existing bug）
`InfinitePass()`（`Nikke.py:247`，2026-11-06 實測，行號會隨編輯漂移，以 `grep -n "^def InfinitePass\b"` 為準）呼叫一個從未定義的 `InfinitePassGetCheck`，會直接 exception 崩潰。watchdog 能在幾分鐘內偵測並重啟。遇到時不要誤判為新改動造成。

### openbox-evolution（Nikke）

OpenBox 函式演進時間軸：

| 版本 | 函式 | 特性 |
|---|---|---|
| 原版 | `OpenBox()` + `OpenBoxItem()` | 每個 item 都 while-loop 回首頁再進入，導航重複 |
| 共用導航 | `OpenBoxEnter()` | 先 `exists()` 確認是否已在物品頁，不重複導航 |
| 優化版 | `OpenBoxItem2()` + `OpenBox2()` | 呼叫 `OpenBoxEnter()`，加入 SSR confirm 處理 |

- 2026-08-21：`OpenBox2()` 上線（Nikke.py 生產呼叫）
- 2026-08-23：刪除舊版（`OpenBox()` + `OpenBoxItem()`，約 87 行死碼），commit `6fae35a`
- 刪除後驗證：`grep OpenBox Nikke.py` 只剩 `OpenBoxEnter / OpenBoxItem2 / OpenBox2`

**掃描進行中（未完成）**：Nikke.py + GF2.py 的其他加速機會掃描，2026-08-23 因 /wiki-save 中斷，下次繼續。

### live-remote-probe-file-lock-race
即時連遠端環境用探測腳本驗證改動，即使走了 semaphore 鎖，semaphore **只保護「誰在操控畫面點擊」，不保護「同時寫檔案到 Detail 資料夾」**。2026-07-27 探測腳本執行期間跟 RebootV4 監控寫入同一 Detail 資料夾發生檔案鎖衝突，延誤了當輪 Nikke 排程啟動。**正確驗證方式**：部署後被動等真實排程跑，事後查 log。

### exitapp-rightclick-no-timeout（已修復）
`ExitAPP()`（`Nikke.py:1556`，2026-11-06 實測，行號會隨編輯漂移，以 `grep -n "^def ExitAPP"` 為準）右鍵點擊工作列圖示後找不到選單項目時，原本是無限 `while True`，會永久卡住。2026-08-14 以 `WhileForceBreak` 模式修復（`tmp > 10` 時改呼叫 `RebootRemote()`）。log 特徵：`ExitAPP right click WhileForceBreak`。

### nikke-window-layout-shift-black-border（2026-10-20，使用者回報＋截圖佐證；未修）
NIKKE 遊戲視窗有時會**版面偏移**：右邊、下面多出黑邊，**點擊沒反應**，樣板圖因黑邊**比對失敗**（`Failed` 一堆）；使用者的處理方式是 `ExitAPP()` 後重開遊戲，重開後恢復。2026-10-20 截圖對照：重開前（04:47～07:10 共 5 張，跨約 2.4 小時）返回／首頁鈕 y≈889、下方露黑條、上方資源列被切掉；07:12 重開後（07:16、09:11）y≈925、版面撐滿。**症狀只會表現成「一般的 `Failed`／`FailStreakBreak`／`BackTitle` 15 分鐘 timeout」，log 本身看不出是偏移**——看到某天 GetHeart、RecycleRoom 等反覆 Failed、而前一天同一組樣板正常時，先開截圖看返回鈕位置與下方是否有黑條，再下結論。成因（為何偏移）未知；腳本目前沒有偵測，只能靠 `BackTitle()` 15 分鐘 timeout 後 `ExitAPP()` 才會被動重開。細節與候選處理見 `project/repeatable/game-automation/nikke/items/todo-2026-10-20-nikke-window-black-border-layout-shift.md`。

### Invoke-Tick queue fix（2026-08-26；已被 2026-08-30 v1.4.0 取代，見本節「（2026-10-14 實測）」說明）

**症狀**：PokeCard 長時間持 semaphore 時，Nikke/GF2/Bahamut 自動排程被靜默 skip，當日任務不執行。

**根因**：`Invoke-Tick` 對 Nikke/GF2/Bahamut 的邏輯是 `if (Test-SemFree) { Invoke-Bat } else { skip }`，semaphore 忙時直接跳過，不排隊。

**修法**（SKILL.md 改動）：
1. `Invoke-Tick`：Nikke/GF2/Bahamut 改為直接呼叫 `Invoke-Bat`（移除 Test-SemFree 判斷），由 `Invoke-Bat` 內部處理 queue
2. `Invoke-Bat`：若 PendingGame 已是其他遊戲 → log "deferred"，不覆蓋 slot；同一遊戲重複呼叫 → 靜默 no-op
3. `pendingTimer`：移除 10 分鐘 timeout（每日任務不應超時取消）
4. Ankulua 例外：維持 skip（每 5 分鐘有機會，跳過幾輪無所謂）

**設計決策表（2026-08-26 確認）**：

| 遊戲 | 觸發頻率 | semaphore 忙碌時的行為 |
|---|---|---|
| Nikke / GF2 / Bahamut | 每日一次 | **排隊等待，no timeout**（`Invoke-Tick` 直接呼叫 `Invoke-Bat`，不先判斷 `Test-SemFree`） |
| Ankulua | 每 5 分鐘重試 | **skip**（`Invoke-Tick` 保留 `if (Test-SemFree)` 判斷，不排隊） |
| PokeCard | manual-only | **排隊**（tray click 觸發 pending 機制） |

**單一 pending slot 規則**：同一遊戲重複呼叫 → 靜默 no-op（**不重設 `PendingQueuedAt`**）；不同遊戲 → log "deferred"，不覆蓋 slot。

**理由**：每日一次的遊戲超時取消等於今天白費；Ankulua 跑 288 次/天，跳過幾輪無所謂。原始設計是 skip，2026-08-26 改為 queue（no timeout）。

（2026-10-14 實測）本節描述的是 2026-08-26 的設計，已被 2026-08-30 game-scheduler v1.4.0 取代：`PendingGame`／`PendingQueuedAt`／`Test-SemFree`／`pendingTimer` 與 `Invoke-Bat` 的 queued／deferred 分支已移除（來源：`CHANGELOG.md` v1.4.0 Removed；`game-scheduler.ps1` 以這些識別字 grep 無輸出）；現行 `Invoke-Bat` 只擋同專案重複啟動（log `skip: already running`），等鎖由各遊戲腳本自己的 `Semaphore(..., "wait")` 負責。修改 game-scheduler semaphore 行為前，先對照 `CHANGELOG.md` v1.4.0 與 `game-scheduler.ps1` 現行的 `Invoke-Bat`／`Invoke-Tick`，不要依本節的表。

**`common.Semaphore()` 實作（2026-08-26 確認源碼）**：

```python
def Semaphore(semaphore_file, action="exists"):
    # action="wait":    while os.path.exists(file): time.sleep(60)   # 無 timeout
    # action="lock":    open(file, 'w').write("lock")
    # action="release": os.remove(file) if exists
```

`wait` 每 **60 秒** poll 一次、無 timeout、純阻塞。這個 poll 間隔是排查時序問題的關鍵事實。

**bat → SikuliX 是同步呼叫**：`<Game>.bat` → `runsikulix.cmd` → `java -jar sikulix.jar` 全程同步、**無 `start`**。因此 cmd.exe lifetime = SikuliX lifetime，scheduler 的 `$proc.HasExited` 能正確反映 SikuliX 是否結束。

**同批的其他改動**：`Update-TrayMenu` 新增 PendingGame 顯示（tray 顯示 `[Nikke 排隊]`）；SKILL.md 第 24-29 行的注釋從「scheduler 獨佔鎖，wait/lock/release 已移除」更正為「雙層鎖，Python 持有鎖生命週期，scheduler 補償清殘留」——**舊注釋與實際源碼不符**（PokeCard.py / Nikke.py 仍保有這些呼叫），曾導致誤判「scheduler 是唯一管理者」。scheduler SKILL.md 位於 `<DROPBOX-ROOT>\Game\game-scheduler\SKILL.md`。

**先讀 log 導致的誤判實例**：log 顯示 Nikke 在 21:05 取得 semaphore，但 PokeCard log 仍有 21:08 記錄，一度誤判為兩者同時運行；實際是 PokeCard 釋放後 Nikke 接手，PokeCard 另一輪重新啟動。

### PokeCard.py 缺少 Semaphore("wait")（已修復 2026-08-25）

**症狀**：NIKKE 與 PokeCard 同時在跑，兩支 SikuliX 腳本搶控同一個 CRD 畫面，game-scheduler log 亦顯示兩個 java.exe 並存。

**根因**：`PokeCard.py`（line 1028 附近）原始碼只有：
```python
common.Semaphore(semaphore_file, "lock")   # 直接寫鎖，不先等
```
`Semaphore("lock")` 的實作是直接 `open(file, 'w').write("lock")`，**不檢查鎖是否已存在**。當 NIKKE 持有鎖時，PokeCard 覆蓋鎖 → NIKKE 的 `finally` 執行 `release` 刪鎖 → PokeCard 失去保護 → 第三支腳本（game-scheduler 下一輪）可滑入。

**修法**：在 `lock` 前補 `wait`：
```python
common.Semaphore(semaphore_file, "wait")   # 等鎖消失
common.Semaphore(semaphore_file, "lock")
```
正確順序：`wait` → `lock` → … → `release`（finally）。Nikke.py / GF2.py 本來就有 `wait`；PokeCard.py 是漏網之魚。

**驗證**：`grep Semaphore PokeCard.py` 確認 `wait/lock/release` 三步都在。

## 引擎環境與輔助腳本

- `libs\` 內除了自己的 `common.py`/`utility.sikuli`，另有 SikuliX 引擎本身的第三方 binary（`sikulix.jar` 45MB＋一堆 `.dll`），非使用者自己的 code
- `SKL\` **另外自帶一整份獨立的引擎環境**：`sikulix.jar`（75MB 版本，與 libs 的不同）、`sikulixapi.jar`、`sikulixsetup-1.1.2.jar`、`cmd.exe`，以及大量 `debug.log`/`hs_err_pid*.log`/`replay_pid*.log`
- **AutoHotkeyScript**（`...\Game\AutoHotkeyScript\`）：輔助腳本，當初是為了協助 SikuliX 達成 SikuliX 本身做不到的步驟（例如 semaphore 操作）而寫。`Ankulua\0AutoLog\Keep\` 內的 `ArknightsStop.exe`、`GunStop.exe` 就是這裡編譯出來的執行檔

**`.skl` 的本質**：`SKL\<Name>.skl` 是對應 `<Name>.sikuli\` 資料夾內容打包成 zip、改副檔名的輸出（**實測位元組完全一致**）。改動流程必須是：改 `.sikuli` 原始碼 → 用 PowerShell `Compress-Archive`（這台機器沒裝 `zip` 指令）重新打包覆蓋 `.skl` → 解壓驗證 → git commit（只加真正改到的檔案，不能 `-A`）→ push `origin`＋`nas` 雙遠端。此流程已固化成 skill `game-sikulix-skl-deploy`。

## 歷史事故與修復

### 2026-08-04：排程全未啟動（bat 雙重根因）

凌晨排程 Nikke（04:00）、GF2（05:00）、Bahamut 全未啟動。

**雙重根本原因**：

1. **`cd` 未加 `/d` 旗標**——game-scheduler 以 `Start-Process cmd.exe` 呼叫 bat，cmd.exe 繼承 PowerShell 的 CWD（C: 磁碟）。舊寫法 `cd D:\...\SKL\` 只改 D: 的當前目錄，不切換作用磁碟，bat 繼續在 C: 跑，找不到 `runsikulix.cmd`，~1 秒結束。
2. **路徑短名執行問題**——即使 `cd /d` 成功，cmd.exe 仍無法以短名 `runsikulix.cmd` 在該路徑執行 .cmd 檔，必須用完整引號路徑。

**觸發時點**：commit `18be879`（2026-08-03 13:09）把 bat 從 `.skl` 格式改成 `..\Nikke.sikuli` 資料夾格式。舊 `.skl` 呼叫方式剛好繞開了這兩個問題。

**修復（commit `ba7e914`）**：6 個 bat（Nikke/GF2/Bahamut/Ankulua/PokeCard/RebootV4）統一改為
```
cd /d D:\...\Sikulix-new\SKL\
"D:\...\Sikulix-new\SKL\runsikulix.cmd" -r ..\<Name>.sikuli
```
註：Nikke.bat/GF2.bat 另有 `echo [%date% %time%] Done. >> D:\GF2.txt`；RebootV4.bat 用 `call` 關鍵字呼叫。

### 2026-08-08：Semaphore deadlock（歷史紀錄；Phase 1／2 的鎖設計已被取代，現行見「Invoke-Tick queue fix」小節的「（2026-10-14 實測）」說明）

**根本原因**：`Invoke-Bat` 在 `Start-Process` 啟動 cmd.exe **之前**就先執行 `Set-Content -Path $SemFile`（寫鎖）。遊戲 script 啟動後在最開頭呼叫 `Semaphore("wait")`，看到鎖 → 無限等待；同時 scheduler 等 process exit → deadlock。Ankulua 當天卡了 **66 分鐘**（701 行 `Semaphore detected, waiting for it to be released...`），Nikke/GF2 實質上沒跑。

**Phase 1（scheduler 端）**：移除 `Set-Content`（deadlock 根源）；開頭加 `Test-SemFree` 守衛（防手動觸發疊跑）；加 `try/catch` 包 `Start-Process`；鎖的生命週期改由 scheduler 透過 `$script:RunningProcess` process tracking 管理。

**Phase 2（5 個 game script 端）**：移除 Nikke/GF2/PokeCard/Ankulua/Bahamut 所有 `semaphore_file` 的 `wait`/`lock`/`release` 呼叫。

**技術陷阱**：
- Nikke/GF2/PokeCard 的 `finally:` 子句只有 release 一行 → 刪 release 後會留空 `finally:` → **Jython SyntaxError**，必須連 `finally:` 關鍵字一起刪
- Ankulua/Bahamut 有巢狀 `try:` 結構（外層管 semaphore、內層跑遊戲邏輯）。移除外層 finally 後，內層 `try:` 缺少 `except`/`finally` → SyntaxError。修法：移除內層 `try:` 關鍵字，把整塊 code 從 8 格縮排改回 4 格
- Bahamut 的 `common.Semaphore(finish_path, "lock")` **保留**——這是 finish semaphore（不同變數 `finish_path`，追蹤每日完成狀態），跟 running-lock 完全無關

**Ankulua semaphore 設計邏輯**：

| 情境 | 執行時間 | Semaphore 重要性 |
|---|---|---|
| Nox 已在跑 → 直接點擊 | ~12 秒 | 低（鎖快速釋放） |
| Nox 未在跑 → `restartNox_inner()` | ~3–4 分鐘 | 高（重啟期間絕不能讓其他 script 動 Nox） |

scheduler 持有鎖直到 process exit，天然處理兩種情況。Ankulua.py 本身不需要自己管鎖。

**驗證**：`12:44:25_Ankulua_Script start.`（無 waiting）✓、`12:48:44_Ankulua_Script done.` ✓、`[12:49:17] Ankulua finished (PID=12296)` ✓、第二輪 PID=2816 在 12 秒內完成 ✓。commit `66221b6`，7 個檔案。

（以下為當時記載的「RebootV4 完全退役」；2026-12-06 實測只證明 RebootV4 沒在跑，檔案仍在，不採「退役」說法，現況見上方 SikuliX 系統段。）RebootV4.py 的 `restartNox()` 舊版 semaphore 邏輯保留不動（純舊版參考）。

### 2026-09-06：三 session 交叉協作事故（催生共用資源協作流程）

**背景**：同一時間有 3 個 session 分別在處理 PokeCard 卡死、Nikke 卡死、game-scheduler 設計，三者都牽涉同一份共用環境（同一台家用機、同一個 CRD 遠端連線、同一份 `common.py`）。

**發生的問題**：
- PokeCard session 一度誤判 Nikke 卡死是 semaphore 競態（後來由 Nikke session 查出真正原因是遊戲客戶端資源載入失敗，跟鎖無關）
- PokeCard session 修改了共用的 `common.py`（`Semaphore("lock")` 原子性修復）卻沒有先確認有沒有其他 session 在動同一個環境就直接動手
- 兩次獨立 review 都抓到修復者自己沒看到的問題（`except OSError` 誤吞非鎖競態錯誤；`reboot_count>3` 終點被誤判成可重試；`secondary_timeout` 忘記重置）

使用者因此明確要求「不要單一 session 認定，偏差率很高，找另一個 session 討論」——由此固化出 `commands/game-shared-change-guard.md` 的協作流程（改共用檔案前後通知、跨腳本因果推論要送對方獨立查證、跨專案問題交給對的 project 但不斷聯、「已修好」宣稱要獨立驗證）。完整案例見 `../pokecard/runtime/PROCESS_LOG.md` 2026-09-06 session 2。

## Nikke 加速計畫（2026-07-27，第一輪試行）

**核心問題**：`pic_click(method="exist"/"while")` 的 `sec` 若給大值、圖片又真的不存在，SikuliX 的 `reg.exists(target,sec)` 底層是**阻塞輪詢到 timeout** 而非立即回傳，會空等浪費時間；`method="wait"` 失敗後，Nikke.py 多處（`GetRewardOpen`/`FrontlineBaseEnterBase`/`InfiniteEnter`/`MissionSpeEnter`）是整段重跑 `BackTitle()`（全域重試），而非只重試失敗那一步。

**`game-log-query.ps1` 新增 `hotspots` action（第 7 個）**：讀 `Detail\<Project>_<date>_Log.txt`，計算相鄰事件時間差找耗時缺口 Top N、統計 `Failed`/`Not Found` 排行。實作時發現**必須排除跨 run 閒置時間、以及 `Semaphore detected, waiting for it to be released...` 這類鎖排隊訊息**，否則排行榜會被「晚上沒在跑」「等鎖」的雜訊淹沒（已在 regex 加 `$BOUNDARY_LINE_PATTERN`）。新增 `-Top`/`-MinGapSeconds` 參數。

**選定目標**：排除 `BackTitle()`/`EnterGame()` 鏈後（使用者決定這輪先不碰 BackTitle——它是全域最常被呼叫的復原路徑，牽動面最大，即使量測顯示是熱點也留到下一輪），選定 `FrontlineBaseRecycleRoomUpdateEnter`/`FrontlineBaseRecycleRoomUpdate`（`Nikke.py:519-541`）：這是全檔案**唯一**已用 `StepsRun` 的地方，且被 `FrontlineBaseRecycleRoom()` 每天呼叫 8 次（`Nikke.py:569-583`），效益放大 8 倍。

**改寫內容**：`FrontlineBaseRecycleRoomUpdateEnter`（`Nikke.py:519`）把原本 3 步驟 `StepsRun` 改成 `common.run_flow(FLOW, lambda: FrontlineBaseEnterBase())`，3 個 stage（`Enter_recycle_room`/`Enter_upgrade_tab`/`Select_category`）各自對應一張只在該畫面出現的特徵圖。

**外層 `FrontlineBaseRecycleRoomUpdate` 的 `StepsRun` 維持不動**——它的 steps 有兩個 stage 共用同一張圖（`Item`），`detect_stage` 無法安全區分，不符合「每個 stage 要有獨立特徵圖」的前提，勉強拆開風險大於效益。

commit `f187a67`。

**驗證結果（2026-07-28）：已生效且運作正常**。跨兩輪排程的 Detail log 都出現 `run_flow`/`detect_stage` 專屬訊息（`check Enter_recycle_room`、`detect Enter_recycle_room`、`current stage = Enter_recycle_room`、`run Enter_upgrade_tab`、`run Select_category`），全天**完全沒有出現 `[StepsRun][FrontlineBaseRecycleRoomUpdateEnter]` 字樣**，證實新程式碼確實執行、未觸發回退路徑。

**同日發現兩個與此改動無關的既有問題**：
1. `07:11:09_Exception Error: global name 'InfinitePassGetCheck' is not defined`——`InfinitePass()`（`Nikke.py:262`）呼叫一個從未被定義的函式
2. 04:22、04:30 各出現 4 次 `CapturePic Error: Permission denied`，檔名疑似路徑被錯誤拼接成畸形字串（如 `042215_D:\Dropbox\Imag.png`）；這次沒跑任何探測腳本，成因與 live-remote-probe 那次不同，根因未查證

**尚未完成的下一步**：記錄「如何判斷某段是否適合套用 run_flow/detect_stage」的通用判斷準則（目前只有「每個 stage 需要獨立特徵圖」這個前提，外層那個「兩 stage 共用一張圖」的反例也值得記錄），供之後套用到 `GetRewardOpen`/`FrontlineBaseEnterBase`/`InfiniteEnter`/`MissionSpeEnter` 以及 `BackTitle()` 本身。

## 封存決策（2026-07-20）

### SevenKnight / SevenKnightsReBirth 退坑封存

使用者確認兩款都已退坑，原規劃的遷移階段 D（184 處 random click）取消，改為直接封存整套，全部用 `git mv` 保留歷史（commit `51d51e2`）：

- `Sikulix-new/SevenKnightsReBirth.sikuli/` → `Sikulix-new/_archived/SevenKnightsReBirth.sikuli/`
- `SKL/` 裡的 `SevenKnight.skl`、`SevenKnightsReBirth.bat`＋`.skl`、`RunSevenKnight.bat` → `Sikulix-new/_archived/SKL/`
- **過程中發現的殘留副本**（誤放在 `GF2.sikuli/` 和 `RebootV4.sikuli/` 裡的 `SevenKnightsReBirth.py`/`.html`，跟現役檔案完全無關）→ `Sikulix-new/_archived/residual-copies/`
- `AutoHotkeyScript/` 的 `7KReboot.ahk`、`7KStop.ahk` → `AutoHotkeyScript/_archived/`

封存過程完全沒有動到 `GF2.py`/`GF2.html`/`SKL/GF2.skl`，GF2 維持原封不動持續運作。

### 工具性質 .sikuli 資料夾逐一審核

依最新 log 活動時間＋圖片檔名時間戳比對，逐一與使用者確認去留：

| 資料夾 | 最後活動 | 決定 |
|---|---|---|
| `GF.sikuli` | 2025-12-11 | 留存 |
| `MobiDownload.sikuli` | 2025-01-15 | 留存 |
| `Mp3Edit.sikuli` | 2017-06-27 | 留存 |
| `RebootSyno.sikuli`（＋SKL 打包） | 2023-10-16 | **封存** |
| `RouterFTI.sikuli` | 2023-02-21 | **封存** |
| `SynoHelp.sikuli` | 無圖片 | **封存** |
| `module.sikuli` | 無圖片 | 留存 |
| `sample.sikuli` | 無圖片 | 留存 |
| `tempV4.sikuli` | 2022-10-02 | **封存** |

封存前逐一確認這 4 個都沒被其他現役腳本（尤其 `RebootV4.py`）引用，全部用 `git mv` 保留歷史（commit `b784eb4`）。

## Log 舊機制與散落 log

- **`Game\MoveLog.bat`**（舊機制）：script 觸發時用 `robocopy /mov` 把 `0AutoLog` 和 `0AutoLog\Detail` 搬到 NAS `<NAS-SMB>\OldData\00 Old Game Log\Record{\Detail}`（來源實際路徑是掛載磁碟 `R:\CloudData\...` 對應同一位置）。現行機制見「架構事實更正」的 `push-log.ps1`。
- 舊 log 到 NAS 後，早期是**手動**用壓縮軟體依分類壓縮節省空間（現已有 `compress-game-logs.ps1`）。
- **兩處散落、不在規劃內的 log**（暫不處理）：`Sikulix-new\debug.log`、`hs_err_pid*.log`（使用者確認沒在用）；`Ankulua\` 根目錄下的 `0AutoLog2025-10-31_Log.txt` 等，疑似舊資料被同步塞回來沒清乾淨。

## Git 備份細節補充

`.gitignore` 範圍：只保留 Sikulix-new 所有 `.sikuli` 資料夾＋libs 自己的 code（不含引擎 binary）＋SKL 打包輸出（不含引擎環境）、Ankulua 自己的 lua code＋image（不含 `0AutoLog`/`0ld Store`/`AllVersion` 舊版 archive）、AutoHotkeyScript 整個資料夾（排除 `debug.log`）。**約 108MB**。

`Ankulua/0ld Store/` 裡舊版 7Knights 安裝檔、`Sikulix.dota.v1.4/` 根目錄下的 `SevenKnightPath.txt`＋BlueStacks reg 檔本來就不在備份範圍內。

## 長期待辦（來自 2026-07-20 記錄）

1. ~~把 Game 資料夾整套備份到 Git~~（2026-07-20 已完成）；子項未做：把自己的共用 code 從沿用引擎資料夾名稱的 `libs` 搬到獨立位置
2. **NAS 舊 Game Log 依分類自動壓縮**——取代手動流程（已有 `compress-game-logs.ps1`，分類邏輯／觸發時機仍待確認）
3. **清查並封存用不到的圖片資源**——遊戲改版後部分圖片已無引用但未清理。Ankulua 那邊問題嚴重，Sikulix 那邊可能有。比對方式／封存位置未定。

## Claude 協作規則

### 任何遊戲腳本任務開始前必須先讀 game-sikulix-index

在開始分析 / 修改任何遊戲自動化腳本（Nikke.py / GF2.py / PokeCard.py / GF.py / common.py / RebootV4.py / game-scheduler.ps1 / Ankulua scripts）之前，**第一步必須**：

```python
Skill("game-sikulix-index")
```

**原因**：系統有多個容易混淆的層次（SikuliX 本機 vs Ankulua 本機 vs CRD 遠端；RebootV4 vs game-scheduler 職責分工；semaphore 生命週期）。不讀 skill 直接根據通用知識推斷，非常容易走錯路線、誤判根因，浪費大量 token。

**2026-08-25 教訓**：未先讀 skill 導致：誤以為 RebootV4 是根因（RebootV4 根本沒在跑）、誤解 "SemaPHOnE" 為函式名稱（實為使用者拼音）、多輪確認後才找到真正的問題（PokeCard.py 缺 `wait`）。

唯一豁免：使用者明確說「不用讀 skill」。

### game-scheduler 排查順序

收到「game-scheduler XXX 有問題」時，**按此順序，不可跳步**：

1. **SKILL.md** — 確認 scheduler 架構與設計注釋
2. **bat 檔** — 確認 SikuliX 是同步還是非同步啟動（有無 `start`？）
3. **common.py** — 確認 `Semaphore()` 實作細節與 poll 間隔
4. **scheduler log** — 事件時序重建
5. **game script log**

**Why**：上次 session 先讀 log 就下斷論，結論錯誤被使用者糾正多次。**bat 同步性與 Semaphore poll 間隔是關鍵事實，不查源碼不能猜。**

### 多 session 共用資源改動前後的協作流程

改 `common.py`／`game-scheduler.ps1`、形成跨腳本因果推論、或宣稱某改動「已修好」之前，走 `commands/game-shared-change-guard.md` 的檢查流程（2026-09-09 從已拆除的系統層專案分出，流程本身固化成 command，這裡只留背景與事故案例）。

**驗證「已修好」的判準**（2026-09-08 確立，跨全部遊戲腳本無例外）：關鍵是分辨這筆 log 是「被驗證對象本身」還是「遊戲行為的代理指標」——驗證腳本／檔案系統層級的機制（semaphore 有沒有搶成功、檔案有沒有正確建立/刪除）時，log 就是直接證據；驗證遊戲內行為/結果（買到東西、打贏戰鬥、任務完成）時，`pic_click Found`／腳本自己寫的完成訊息都只是代理指標，必須有遊戲畫面實際狀態佐證才能算數。判準完整表格見 `commands/game-shared-change-guard.md` §C。

## Relationships

- [[Dropbox Sync Layer]] — Dropbox 作為同步層的踩雷史與 `com.dropbox.ignored` 定案（已被現行 NAS 架構取代）
- [[Pic Click Migration]] — 2026-07-20 舊一代點擊函式 366 處全數遷移到 `pic_click` 的過程與教訓
- [[Home Infrastructure]] — 家用機桌機規格、Nox 衝突問題
- [[Claude Tool Rules]] — test-before-delivery、game scheduler deploy 規則
- [[Todo Management System]] — 遊戲自動化 TODO 加 `[遊戲點擊]` 分類標籤的規則在此

## Notes

- `pic_click(pattern)` 點擊時是**範圍內隨機選一點**，不是固定座標；生產腳本用 `pic_click(pattern)`，不要寫死 `click(Location(x,y))`
- NAS push v2.0.3 起 `-SessionId` 自動讀 `env:CLAUDE_CODE_SESSION_ID`，不需手動帶
- **改進時不必遷就遺留架構，可跳脫思考重新設計。** 這套系統從 2015 年就開始運作、一路調整過來，很多設計是「當初不懂技術細節、先求堪用」留下的產物，不是深思熟慮的最優解——例如另外用 AutoHotkeyScript 寫輔助腳本，只是因為同樣的指令當時在 SikuliX 裡跑不起來、原因也沒搞懂就繞道處理；`libs` 資料夾沿用引擎命名、SKL 與 libs 各帶一份不同版本引擎，都是同類痕跡。
  - **做法**：優先考慮「現在怎麼做比較好」，而不是「怎麼跟現有模式保持一致」；看到繞路或不合理的設計可直接提出更直接的做法，不必假設現狀是刻意決定
  - **邊界**：涉及會影響現行 24hr 運作中系統的改動，仍要照一般風險判斷跟使用者確認後才動手——**這不是「隨意重寫」的許可證**
