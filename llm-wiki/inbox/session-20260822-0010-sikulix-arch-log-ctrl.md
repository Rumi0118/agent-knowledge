---
title: SikuliX 本機架構、Log 讀取陷阱、停止重啟流程
date: 2026-08-22
cwd: <CLAUDECODE-ROOT>
topics: [sikulix, game-automation, log-reading, ops]
status: raw
---

## §A 關鍵問題

SikuliX 排查時反覆踩到三個隱性問題：架構誤判（以為 java 跑在遠端）、Log 讀到舊資料、停止重啟沒有固化的指令。

---

## §B 結論・決策・解法

**1. 架構事實：SikuliX 跑在本機 <HOME-MACHINE>，不是 ASUS-BX303U**

- SikuliX java.exe 是本機 process，透過 Chrome Remote Desktop 的 Chrome 視窗操控遠端
- kill java.exe → 用本機 PowerShell 直接 `Stop-Process`，不需要 RunCMD 或遠端連線
- MuMu 模擬器視窗跑在 ASUS-BX303U，kill 本機 java 不會關掉遠端 MuMu
- 影響：所有「為什麼 SikuliX 看不到遊戲」的診斷，都從「遠端 java process」改成「本機 java process + 遠端 Chrome RDP 視窗」

**2. Log 讀取陷阱：LastWriteTime ≠ 腳本最後寫入時間**

- Log 路徑：`<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\`
- 寫入路徑：ASUS-BX303U → NAS → Dropbox cloud → 本機 Dropbox sync
- 實際延遲：可達 2+ 小時
- 陷阱：`Get-Content -Tail` 讀到的是 2 小時前的資料，`LastWriteTime` 反映 Dropbox 同步到本機的時間，而非腳本最後寫入時間
- 正確判斷腳本是否在跑的方法（不依賴 log）：
  ```powershell
  # 方法 1：確認 java process 存在且帶 sikuli 特徵
  Get-WmiObject Win32_Process -Filter "Name='java.exe'" | Select-Object ProcessId, CommandLine
  # 方法 2：確認 lock file 存在
  Test-Path "<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\RemoteRun_lock.txt"
  # 方法 3：看 java process 啟動時間
  Get-WmiObject Win32_Process -Filter "Name='java.exe'" | Select-Object ProcessId, @{N='Started';E={$_.ConvertToDateTime($_.CreationDate)}}
  ```

**3. SikuliX 停止 / 重啟 PokeCard 標準流程**

```powershell
# ── STOP ──────────────────────────────────────────────────────────────
# Step 1: 找出所有 SikuliX PokeCard java process
Get-WmiObject Win32_Process -Filter "Name='java.exe'" | Select-Object ProcessId, CommandLine

# Step 2: Kill（替換實際 PID）
Stop-Process -Id <PID1>, <PID2> -Force

# Step 3: 清 semaphore lock
Remove-Item "<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\RemoteRun_lock.txt" -ErrorAction SilentlyContinue

# ── START ─────────────────────────────────────────────────────────────
Start-Process cmd -ArgumentList "/c `"<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\SKL\PokeCard.bat`""

# ── 確認已啟動 ─────────────────────────────────────────────────────────
Start-Sleep -Seconds 5
Test-Path "<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\RemoteRun_lock.txt"
# 應回傳 True
```

**正確操作分工**：
- 使用者自己操作 → 用 **game-scheduler tray**（⏹ 停止執行中腳本 / ▶ 立即執行 PokeCard），不需要額外 script
- Claude 代操（使用者要 Claude 直接處理）→ 才用上方 PowerShell 指令，因為 Claude 能跑 PowerShell 但無法點 tray icon

---

## §C 長期事實

| 項目 | 值 |
|---|---|
| SikuliX bat 路徑 | `<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\SKL\PokeCard.bat` |
| Lock file 路徑 | `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\RemoteRun_lock.txt` |
| Log 目錄 | `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\` |
| java 特徵 | CommandLine 含 `-Dsikuli.FromCommandLine` 和 `PokeCard.sikuli` |

---

## §D 踩雷

**SikuliX 架構誤判（以為 java 在遠端）**
觸發條件：問「為什麼腳本卡住」→ 直覺找 ASUS-BX303U 上的 process
現象：本機 PowerShell 找不到遠端 java → 誤以為沒有 process 在跑
修法：java.exe 在本機，直接 `Get-WmiObject Win32_Process -Filter "Name='java.exe'"` 即可

**Log sync 延遲假象**
觸發條件：用 `Get-Content -Tail` 讀 log → 看到舊時間戳 → 誤以為腳本 2 小時前就停了
現象：LastWriteTime 顯示「現在」但 tail 內容是 14:12，實際腳本跑到 16:36
修法：不用 log 時間判斷腳本狀態，改用 lock file 或 java process CreationDate

**兩個 java.exe 同時跑 PokeCard**
觸發條件：上次 session 的 java 還在（用不同 JDK 路徑）→ bat 重啟又起一個
現象：Stop-Process 只殺一個 → 另一個繼續跑 → 行為不一致
修法：重啟前先 `Get-WmiObject` 列出所有 PID，確認全部 kill 再啟動
