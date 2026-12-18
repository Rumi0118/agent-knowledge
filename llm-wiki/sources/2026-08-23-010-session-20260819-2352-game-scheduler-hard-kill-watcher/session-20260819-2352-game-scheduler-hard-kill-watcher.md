---
title: game-scheduler hard kill 診斷 + gs-watcher 建立
date: 2026-08-19
cwd: <CLAUDECODE-ROOT>
topics: [game-scheduler, process-monitoring, hard-kill, gs-watcher]
status: raw
---

## §A 關鍵問題

game-scheduler 在 2026-08-19 多次消失（16:52、17:04），自身 log 無任何 exit 記錄（hard kill），需查明原因並加入機制讓下次能診斷 exit code 和死亡時機。

## §B 結論・決策・解法

**調查結果（2026-08-19）**
- 16:19–16:36：SikuliX java.exe 連續 crash（JIntellitype.dll access violation 0xc0000005）
- 16:52：game-scheduler 第一次消失，無 exit log = hard kill
- 16:54:23：使用者重啟 game-scheduler
- 17:04:25：最後一次 tick，正常
- 17:05:33：claude.exe Application Hang（Quiesce 類型 = Claude Code 自動更新）
- 17:05:41/43：System Event 7040（Claude 服務停用）+ 7045（新服務安裝）

**確認排除的原因**
- Sleep/Hibernate：System Event Log 無 41/42/107 事件
- powershell.exe crash：Application Event Log 無 WER 1000 事件
- JIntellitype.dll 直接影響：crash 在 16:36 就停了，game-scheduler 17:04 仍正常

**疑似原因**：Claude Code 自動更新（17:05）前後 ~30 秒有 hard kill，無直接證據確認是 installer 動作還是其他。Nox 也同時消失，符合 multi-process 同時終止的模式。

**建立 gs-watcher.ps1**（`<DROPBOX-ROOT>\Game\game-scheduler\gs-watcher.ps1`）
- 獨立監視程序，不依賴 game-scheduler 生存
- 用 `Start-Job + WaitForExit()` 捕捉 exit code（不需 admin）
- Poll 每 20 秒偵測消失時間
- log：`0AutoLog\gs-watcher_yyyy-MM-dd_Log.txt`（prepend 格式）

**Startup 捷徑**：`%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\GameScheduler-Watcher.lnk`  
→ 登入自啟，可直接刪 .lnk 停用，不用碰系統排程

**enable-process-audit.ps1**：`D:\Dropbox\...\game-scheduler\enable-process-audit.ps1`  
→ 右鍵以 admin 執行一次，啟用 Security Event 4689（記錄誰殺掉 process），一次永久有效

**KNOWLEDGE.md** 新增條目：`gs-watcher`、`hard-kill-investigation-2026-08-19`

## §C 長期事實

**gs-watcher log 診斷流程**
- `EXITED PID=xxx exitCode=1 (force-killed)` → 被 taskkill /F 或 Task Manager 強殺
- `EXITED PID=xxx exitCode=0 (normal exit)` → 正常退出（game-scheduler 自身 log 也有）
- `EXITED PID=xxx exitCode=-1073741510` → Ctrl+Break
- `ALERT: GS missing` → poll 偵測（距 EXITED 最多 20 秒）

**Claude Code 自動更新特徵（Windows Event Log）**
- Application Event 1002（claude.exe Application Hang，Quiesce 類型）
- System Event 7040（Claude 服務停用）
- System Event 7045（新服務安裝）
- 三者在數秒內同時出現 = 更新事件

**WMI Win32_ProcessStopTrace** 需要 admin；不需 admin 的 exit code 替代方案：
```powershell
$proc = Get-Process -Id $pid -ErrorAction SilentlyContinue
$proc.WaitForExit()   # 在 Start-Job 裡執行，不阻塞主 loop
$ec = $proc.ExitCode
```

## §D 踩雷

**ps1 含中文字串用 Write tool 直接建立 → Parse 失敗**
觸發條件：在 Big5 環境用 Write tool 建立含中文字串的 ps1 → `Unexpected token '}'` parse 錯誤（UTF-8 without BOM，PS 5.1 誤讀中文字元造成 brace mismatch）  
修法：一律用 `[System.IO.File]::WriteAllText($path, $content, (New-Object System.Text.UTF8Encoding $true))` 寫 UTF-8 BOM

**CimInstance 查詢含過濾字串的程序會自我匹配**
觸發條件：`Where-Object { $_.CommandLine -like '*game-scheduler.ps1*' }` 在 PowerShell session 裡執行，該 session 的 CommandLine 本身包含 "game-scheduler.ps1" 字串 → 查詢結果混入自己的 PID  
修法：用 `Where-Object { $_.ProcessId -ne $PID }` 排除當前 process，或在 Start-Job 裡執行查詢
