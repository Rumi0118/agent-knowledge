---
title: game-scheduler 暫停診斷 + CMD 視窗可見性改版（v1.3.4/v1.3.5）
date: 2026-08-23
cwd: <CLAUDECODE-ROOT>
topics: [game-scheduler, powershell, window-style, debugging]
status: raw
---

## §A 關鍵問題

game-scheduler 已暫停，但 log 仍顯示「Nikke running」和「SyncArchive job started」——判斷是否真的還在觸發；同時新增功能：排程觸發時顯示 CMD 視窗。

## §B 結論・決策・解法

**根因（暫停後仍有 log）**
`Invoke-Tick` 的執行順序是：
```
Invoke-SyncCleanup
Invoke-SyncAndArchive    ← paused 檢查之前
Watch-RunningProcess     ← paused 檢查之前
if ($script:Paused) { return }
```
所以即使暫停，每次 tick 仍會：
- `Watch-RunningProcess` 回報已觸發遊戲的存活狀態（`Nikke running PID=xxx`）
- `Invoke-SyncAndArchive` 啟動同步 job
這是 **by design**，不是 bug。遊戲不會被重新觸發。

**v1.3.4（2026-08-23）**
- `Invoke-Bat`：`-WindowStyle Hidden` → `-WindowStyle Normal`（觸發遊戲時顯示 CMD 視窗）
- 修 ERROR Pause bug：`Write-SchedLog ("Scheduler " + (if ...))` → `$state = if ...; Write-SchedLog "Scheduler $state"`（WinForms event handler 中 `(if ...)` 解析失敗）

**v1.3.5（2026-08-23）**
- Ankulua 改回 `-WindowStyle Hidden`（每 5 分鐘觸發，視窗干擾太頻繁）
- 其他遊戲（Nikke / GF2 / Bahamut / PokeCard）維持 `Normal`

**Deploy 協作規則確認**
使用者明確要求功能變更時，`deploy.ps1` 是標準流程步驟，**不需再確認**——功能請求本身即為 go-ahead。見 [[Game Automation System]] 的「Deploy 協作規則」。

**備份**
- work-script 備份同步：`<WORK-SCRIPT>\game-scheduler\game-scheduler.ps1` 補齊（版本落差：缺 SyncArchive / Watch-RunningProcess / 5 min 間隔等大量功能，2026-08-23 修復）
- commit `873881c`（workflow-backup GitHub+NAS）：work-script sync + wiki 更新

## §C 長期事實

- game-scheduler 觸發間隔：**5 分鐘**（wiki 原記載 15 分鐘，2026-08-23 更正）
- `$script:Paused` 純 in-memory，程式重啟後重置為 `false`（暫停狀態不持久化）
- CMD WindowStyle 政策（v1.3.5 起）：

| 遊戲 | WindowStyle |
|---|---|
| Ankulua | Hidden（高頻，每 5 分鐘） |
| Nikke / GF2 / Bahamut / PokeCard | Normal |

- `gs-watcher.ps1`（開機自動啟動，PID 在本機常駐）：只記錄 scheduler 消失/出現事件與 exit code，**不會重啟 scheduler**
- SKILL.md 是 game-scheduler 唯一 source，`work-script/game-scheduler/game-scheduler.ps1` 是備份同步副本

## §D 踩雷

- **暫停後 log 仍顯示「Nikke running」** → 誤以為遊戲被重新觸發 → 根因：`Watch-RunningProcess` 在 `if ($script:Paused)` 之前執行，回報的是已在跑的 process 狀態，非新觸發
- **ERROR Pause: 無法辨識 'if'** → `$menuPause.add_Click` handler 中 `(if ($script:Paused) { ... })` inline 在 WinForms event handler 解析失敗 → 改為兩行：`$state = if (...) { ... }; Write-SchedLog "Scheduler $state"`（暫停本身不受影響：`$script:Paused = $true` 在 error 行之前就已執行）
