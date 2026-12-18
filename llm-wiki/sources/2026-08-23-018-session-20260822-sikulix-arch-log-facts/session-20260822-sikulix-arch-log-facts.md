---
title: SikuliX 本機架構與 Log 讀取陷阱
date: 2026-08-22
cwd: <CLAUDECODE-ROOT>
topics: [sikulix, game-automation, ops, log-reading]
status: raw
---

## §A 關鍵問題

SikuliX 排查時有兩個隱性事實反覆被誤判：java 跑在哪台機器、log 的時間戳代表什麼。

---

## §B 結論・決策・解法

**1. SikuliX 跑在本機 <HOME-MACHINE>，不是 ASUS-BX303U**

- SikuliX java.exe 是本機（<HOME-MACHINE>）的 process
- 它透過 Chrome Remote Desktop 的 Chrome 視窗操控 ASUS-BX303U 的畫面
- kill java.exe → 用本機 PowerShell 直接操作，不需要 RunCMD 或遠端連線
- MuMu 模擬器跑在 ASUS-BX303U，kill 本機 java 不會關掉遠端 MuMu
- 判斷 SikuliX 是否在跑：`Get-WmiObject Win32_Process -Filter "Name='java.exe'"` 在本機執行即可

**2. Log LastWriteTime ≠ 腳本最後寫入時間**

- Log 寫入路徑：ASUS-BX303U 本機 → NAS → Dropbox cloud → 本機 <HOME-MACHINE> Dropbox sync
- 實際延遲：可達 2+ 小時
- 陷阱：`LastWriteTime` 反映 Dropbox 同步到本機的時間，不是腳本最後一次寫 log 的時間；`Get-Content -Tail` 讀到的內容可能是 2 小時前的資料
- 正確判斷腳本是否在跑（不依賴 log）：
  ```powershell
  # 方法 1：lock file 存在 = 有腳本在跑
  Test-Path "<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\RemoteRun_lock.txt"
  # 方法 2：java process 的啟動時間
  Get-WmiObject Win32_Process -Filter "Name='java.exe'" |
    Select-Object ProcessId, @{N='Started';E={$_.ConvertToDateTime($_.CreationDate)}}
  ```

---

## §C 長期事實

| 項目 | 值 |
|---|---|
| SikuliX java 執行位置 | 本機 <HOME-MACHINE>（非 ASUS-BX303U） |
| 遠端操控方式 | Chrome Remote Desktop（Chrome 視窗） |
| MuMu 執行位置 | ASUS-BX303U（遠端） |
| Log sync 路徑 | ASUS-BX303U → NAS → Dropbox cloud → <HOME-MACHINE> |
| Log 延遲 | 最大 2+ 小時 |
| 可靠的腳本狀態判斷 | lock file + java process CreationDate |

---

## §D 踩雷

**SikuliX 架構誤判**
觸發條件：看到 SikuliX 相關問題，直覺找 ASUS-BX303U 上的 process
現象：誤以為需要 RunCMD 才能 kill，或找不到 process
修法：java.exe 在本機，直接用本機 PowerShell `Get-WmiObject` 即可

**Log 時間假象**
觸發條件：`Get-Content -Tail` 讀 log → 看到舊時間戳 → 誤以為腳本 2 小時前就停了
現象：LastWriteTime 顯示「現在」但 tail 內容是 2 小時前的資料
修法：不用 log 時間判斷腳本狀態，改用 lock file 或 java CreationDate
