---
title: PokeCard SikuliX 多個 Bug 修復（find_games / BackTitle / RunPool / CRD）
date: 2026-08-22
cwd: <CLAUDECODE-ROOT>
topics: [sikulix, pokecard, game-automation, bug-fix]
status: raw
---

## §A 關鍵問題

PokeCard 腳本在 RunSelfPVP → RunPool 轉換後卡在 STATUS_HOME 無限 loop，同時存在 CRD 假陽性（account1 一場未打）、account2 視窗殘留（造成系統卡頓）、以及 BackTitle 永久無法自解的 loop。

---

## §B 結論・決策・解法

**1. find_games count 判斷修正**
- 舊：`count == expected_count`；新：`count >= expected_count`
- 加 post-assignment 驗證：確認所有啟用 account 都有 region，否則繼續等待
- 根因：RunPool 期待 1 個視窗但 RunSelfPVP 後有 2 個 → count ≠ 1 → timeout → EnterGame → 舊 region 錯誤 → BackTitle loop

**2. handle_exit 跳過 ExitAPP（self_pvp target）**
- self_pvp 結束後不關 MuMu 視窗，設 STATUS_IDLE 保留視窗讓 RunPool 的 find_games 直接找到
- 目標：避免 RunPool 重開視窗 → EnterGame 依賴 CMD 視窗的 RunCMD 流程

**3. RunPool 殘留視窗清除**
- 各 account 執行 Game_run() 前，先關掉其他非本輪 account 的殘留 MuMu 視窗（ExitAPP + region = None）
- 根因：handle_exit 保留兩個視窗後，account2 在 account1 的 RunPool 期間一直開著耗資源

**4. PersonalEnterLimit CRD check 等待時間 0 → 15 秒**
- `region.exists("1778135768612.png", 0)` 改為 `region.exists("1778135768612.png", 15)`
- 根因：Enter_personal 的 `region.exists("1778140915508.png", 90)` timeout 不代表畫面已就緒，0 秒 check 在畫面還沒載入時就誤判 CRD gone → STATUS_EXIT → 一場都沒打

**5. BackTitle stuck detection**
- 舊：timeout 15 min 只在 RunningCheck 失敗時 reboot，視窗還在就永遠不 reboot
- 新：RunningCheck 成功但仍無進展時累計 `acc["stuck_count"]`，達 2 次（30 分鐘）→ ExitAPP + acc["region"] = None → 下一輪走 EnterGame 重開遊戲
- 修改位置：`PokeCard.py` BackTitle 函式 timeout 分支內

---

## §C 長期事實

**架構**
- SikuliX java.exe 跑在本機 <HOME-MACHINE>，透過 Chrome Remote Desktop 的 Chrome 視窗操控 ASUS-BX303U 的 MuMu 模擬器
- ASUS-BX303U 上的 MuMu 視窗是獨立 process，kill SikuliX 不會關閉 MuMu

**停止 / 重啟 SikuliX（本機 PowerShell 可直接執行）**
```powershell
# 停止（找含 sikuli 特徵的 java.exe）
Get-WmiObject Win32_Process -Filter "Name='java.exe'" | Select-Object ProcessId, CommandLine
Stop-Process -Id <PID1>, <PID2> -Force
Remove-Item "<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\RemoteRun_lock.txt" -ErrorAction SilentlyContinue

# 重啟
Start-Process cmd -ArgumentList "/c `"<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\SKL\PokeCard.bat`""
```

**Log 讀取陷阱**
- Log 路徑：`<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\`
- 透過 NAS → Dropbox sync，本機讀到的可能延遲 2+ 小時
- `LastWriteTime` 反映 Dropbox sync 時間，非腳本最後寫入時間
- 判斷腳本是否在跑：用 java process 的 CreationDate 或 lock file 是否存在

**PokeCard.py 路徑**
`<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCard.sikuli\PokeCard.py`

---

## §D 踩雷

**BackTitle 永久 loop**
觸發條件：遊戲視窗存在但停在無法辨識的畫面（例如 MuMu 廣告被 dismiss 後出現未知 popup）→ RunningCheck 成功 → 15 分鐘 timeout 不觸發 reboot → 可無限 loop 數小時
修法：加 stuck_count，2 次 timeout（30 分鐘）後強制 ExitAPP + region = None → EnterGame

**Dropbox sync 延遲造成誤判**
觸發條件：Get-Content 讀 log → 內容停在 2 小時前 → 以為腳本當機
現象：LastWriteTime 是 16:36 但 tail 內容是 14:12 的資料
修法：改用 java process CreationDate 或 lock file 存在判斷腳本狀態，不依賴 log 內容時間

**兩個 java.exe 同時跑 PokeCard**
觸發條件：上次 session 的 java 還在但用不同 JDK 路徑執行 → bat 重啟又起一個
現象：Get-WmiObject 看到兩個 `CommandLine` 都含 `PokeCard.sikuli`，一個是 32-bit JRE 一個是 default java
修法：重啟前先 Get-WmiObject 確認 PID，全部 kill 再啟動
