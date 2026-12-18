---
title: PokeCard semaphore 卡死事故：BackTitle/RunSelfPVP/handle_home 三處修復
date: 2026-09-04
cwd: <CLAUDECODE-ROOT>
topics: [pokecard, sikulix, game-automation, semaphore, backtitle]
status: raw
---

## §A 關鍵問題

PokeCard.py（Pokemon TCG Pocket 自動化腳本）卡住不動，佔用跨遊戲共用的 semaphore 鎖長達 14 小時，擋住 Nikke/GF2/Bahamut/Ankulua 當天全部排程。診斷根因並修復，避免復發。

## §B 結論・決策・解法

三個獨立 bug，全部已由 2026-09-04 11:03-12:29 真實部署 log 驗證通過，commit `fdfcc59`，已 push `origin`（GitHub）+ `nas`（NAS）：

- **F1**：`PokeCard.py` 的 `handle_friend_click`/`handle_daily_get`/`handle_daily_reward`/`handle_mail_receive` 四個 handler，`SECONDARY_TIMEOUT`（10 分鐘）分支呼叫 `BackTitle(acc)` 後立刻重設 `status_time`，導致 `BackTitle()` 內部 15 分鐘 reboot escalation 永遠追不上門檻，形成無限重試迴圈、鎖永不釋放。修法：timeout 分支改直接 `acc["status"] = STATUS_EXIT`（對齊原始碼既有註解的設計意圖）。
- **F4**：`RunSelfPVP()` 結尾無條件 `common.CheckDailyFinish('daily_reward', "lock")`，不管帳號是否真的跑完 friend_click→daily_get→daily_reward→mail_receive 鏈路。F1 修好後這行變成會被執行到，會把「其實沒收到獎勵」誤標成「已完成」。修法：新增 `acc["secondary_timeout"]` 旗標，任一帳號因 timeout 提前放棄時設為 True，`RunSelfPVP` 只在兩帳號都沒有這個旗標時才真的上鎖。
- **F7**：遊戲新增了一個活動（「火箭隊的野心」）與一個卡片詳細檢視畫面，兩者都有圓形 X 關閉鈕但沒有任何現有樣板圖認得，導致 `handle_home()`/`BackTitle()` 陷入無限迴圈；`BackTitle()` 內建的 15 分鐘 escalation 因為 `RunningCheck()` 判定「行程存活」而從不觸發 reboot（它只抓真當機，抓不到「活著但卡在陌生畫面」）。修法：① 裁切兩張新樣板圖（`1788410216887.png`／`1788410217108.png`，`similar(0.96)`，全檔最高規格）加進 `PassClick()` ② 新增獨立的 `acc["home_since"]` 計時欄位（刻意不沿用 `status_time`，見下方踩雷）搭配 `HOME_TIMEOUT=20*60` 做外層保底，且刻意設成嚴格大於 `BackTitle` 內部的 15 分鐘，讓真當機的 reboot 復原路徑優先。

其他決策：
- PokeCard 部署程序更正：folder mode 直接執行 `.sikuli` 資料夾，**不打包 `.skl`**（`SKL\PokeCard.bat` → `runsikulix.cmd -r ..\PokeCard.sikuli`）。舊文件曾誤套用 GF2/Nikke 的「改 .py → 打包 .skl」流程，已更正。
- 建立 `project/longterm/pokecard/` 六檔骨架（此前不存在，格式比照既有的 `project/longterm/nikke/`、`project/longterm/gf2/`）。
- `plans/pokecard-backtitle-loop-fix/` 記錄本次事故的 Contract + Evidence。

## §C 長期事實

- `project/` 目錄（`<LEGACY-BACKUP-REPO>\project\`）實際存在且內容豐富（`longterm/nikke`、`gf2`、`sikulix-game-automation`、`game-scheduler` 等），不是空的——`Skill("game-sikulix-index")` 引用的 `project/longterm/sikulix-game-automation.md` 路徑本身是舊格式殘留說法，現況已是資料夾（`project/longterm/sikulix-game-automation/`）。
- PokeCard 遊戲內容本身在改版，新增了「火箭隊的野心」活動；`daily_reward` 用到的樣板圖 `1778643797854.png` 也在同一時期開始 Not Found（F6，未修，可能同根因，見 [[Game Automation System]]）。

## §D 踩雷

**清 `RemoteRun_lock.txt` 時，不是原本卡住的那支腳本會優先拿回鎖**
→ 觸發條件：PokeCard 卡住持有鎖多時，清鎖後立刻重啟 PokeCard，同時有其他腳本（Nikke/GF2/Bahamut/Ankulua）也已經在各自的 `Semaphore("wait")` 迴圈裡等了很久
→ 現象：`Semaphore("wait")` 是每支腳本獨立每 60 秒 poll 一次，清鎖那一刻是**所有**等待者一起有機會搶到，實測結果是等最久的 GF2 先搶到，PokeCard 自己的新 process 反而要重新排隊
→ 修法：不要預測「誰會先跑」，只能說「會有一支已在等待的腳本拿到鎖」；PokeCard 自己的 `wait→lock` 邏輯本身沒問題（正確偵測到鎖已被佔用並排隊），不是 bug

**外層 timeout 保底機制不能沿用被內部邏輯共用/重設的計時欄位**
→ 觸發條件：想在 `handle_home()` 加一道獨立於 `BackTitle()` 內部邏輯的外層 timeout，第一版直接讀 `acc["status_time"]`
→ 現象：`BackTitle()` 內部 15 分鐘 escalation 一觸發（不論後續判斷結果如何）就會無條件把 `status_time` 重設成現在，外層 timeout 讀同一欄位，等於被每 15 分鐘洗白一次，永遠追不到門檻，形同虛設——被獨立 subagent code review 抓到
→ 修法：另外開一個完全獨立、只在這個新機制自己讀寫的欄位（`home_since`），不要跟任何既有內部邏輯共用計時器

**Bash 工具執行含 `$_`（PowerShell pipeline 變數）的指令會被 POSIX sh 提前解析壞掉**
→ 觸發條件：用 Bash 工具包一層 `powershell -Command "... | Where-Object { $_.CommandLine -like ... }"`
→ 現象：`$_` 被 bash 當成自己的特殊變數展開，`$_.CommandLine` 變成類似 `unsetenv.CommandLine` 的亂碼，指令直接報錯
→ 修法：含 `$_` 或其他 PowerShell 專屬語法的指令一律用 PowerShell 工具直接執行，不要透過 Bash 工具包一層 `powershell -Command`
