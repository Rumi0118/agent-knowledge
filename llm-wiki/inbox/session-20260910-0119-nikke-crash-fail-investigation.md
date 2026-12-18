---
title: Nikke 連續事故調查（Buy 失敗/卡死/wait-click）+ 跨 session 協作方法論建立
date: 2026-09-10
cwd: <CLAUDECODE-ROOT>
topics: [nikke, sikulix, game-automation, cross-session-collaboration, debugging-methodology]
status: raw
---

## §A 關鍵問題

橫跨 2026-09-04 至 2026-09-10 的長對話，處理 Nikke 遊戲自動化（SikuliX）連續四起獨立事故（Buy() 全失敗、兩次不同機制的卡死、`pic_click(sec=0)` 靜默漏判），過程中因多次被使用者糾正過度自信的結論，逐步跟 PokeCard/GF2/game-scheduler 三個平行 session 共同發展出一套「多 session 共用資源協作」的方法論並固化成 command。

## §B 結論・決策・解法

- **F12（Buy() 系列全失敗）**：`BuyNormal()`/`BuyPVP()` 的購買確認彈窗樣板圖（`1753634549997.png`/`1753635463703.png`）已過期，導致 `exists()` 判斷永遠失敗、腳本從未真的點下購買按鈕——不是促銷/座標/邏輯問題。使用者 2026-09-07 深夜手動重抓新圖（`1788792084895.png` 等），2026-09-08 起驗證成功購買。診斷用截圖機制 commit `74c6273`。
- **F13**：`Nikke.py` `FrontlineBaseGetHeartPeopleAsk()` 內層 while 迴圈有宣告卻從未使用的 `tmp` 變數，等於零逾時保護，2026-09-05 卡死 5.7 小時。改用 `time.time()` 5 分鐘 hard timeout 修復，commit `74c6273`。
- **F14**：2026-09-06 Nikke 卡死 15 小時，真因是 NIKKE 官方客戶端本身跳出「截入失敗，需重新啟動或資源修復」錯誤（非腳本邏輯問題），`Nikke.py` 沒有任何樣板圖能辨識這個 dialog。**附帶發現**：`EnterGame()` 的 `tmp>360` 計數器實測換算成真實等待時間長達 126 分鐘，是「計數器保護在真實世界形同虛設」的第二種變形（第一種是 F13 那種宣告了沒用到的死變數）。
- **F15**：PokeCard 2026-09-09 發現 `common.pic_click(sec=0, method="exist")`（含省略不寫、吃到預設值）是 SikuliX 原生 `exists(target,0)` 的單次即時檢查、完全沒等待，不是「timeout 設短」。查證後比對 Nikke.py 全部 41+1 處呼叫點，多數在既有重試迴圈內是安全的，唯一確認高風險案例：`BalalinkPostClick()`（Nikke.py:1183，轉場後固定 `wait(5)` 死等接單次無重試檢查）。
- **跨 session 協作方法論固化**：`commands/game-shared-change-guard.md`（2026-09-09，原掛在已拆解的 `project/repeatable/game-automation/sikulix-game-automation/` 系統層專案）。三節：A 改共用檔案（`common.py`/`game-scheduler.ps1`）前的協作檢查；B 形成跨腳本因果推論時（含 B-1「A 出問題 B 沒事」的交叉時間軸比對技巧，2026-09-09 由 PokeCard 主導，Nikke/GF2 共同審定）；C 宣稱「已修好」前的驗證標準。
- **專案結構沿革**：`project/longterm/nikke/` → `project/repeatable/game-automation/nikke/`（2026-09-08 project-bucket-restructure）；`sikulix-game-automation` 系統層專案已於 2026-09-09 完全拆解，內容分散進 wiki（本頁）+ `commands/game-shared-change-guard.md`。

## §C 長期事實

- `libs/common.py` 的 `pic_click()`：`method="exist"` 分支直接呼叫 `reg.exists(target, sec)`，`sec` 預設值 `0`；`sec=0` 語意是單次即時檢查，不會等待，跟 `method="wait"`（呼叫 `reg.wait()`，逾時會寫 `Failed` log 並自動 `CapturePic`）語意完全不同。判斷某個 `sec=0` 呼叫是否危險的關鍵是「有沒有外層迴圈重複呼叫提供等待」，不是看 `sec` 數字本身。
- `libs/common.py` 的 `Semaphore("lock")` 已於 2026-09-06 由 PokeCard 修復為原子操作（`os.open(..., os.O_CREAT|os.O_EXCL)`），取代舊版非原子 `open(file,'w')` 盲寫，commit `01d900c`——修的是 TOCTOU race，跟 F14 的鎖轉移之謎（11:50:23 那次）關聯未證實。
- `Nikke.py` 行號自 2026-09-07 深夜使用者手動編輯後跟舊版 CODE INDEX 不再一致，任何後續核對都要重跑 `grep -n "^def "` 取得目前行號，不可信任先前記錄的行號。

## §D 踩雷

1. **觸發條件**：宣稱某個自動化「已驗證修復」時只看 `pic_click Found`／腳本自己寫的完成訊息（如 `GREEN LIGHT`/`COMPLETE`）。
   **現象**：2026-09-08 誤判「Buy() 四個子函式今天全部成功」，回頭查證只有一半（`BuyNormal`）有實際遊戲畫面（商店顯示 SOLD OUT）佐證，`BuyPVP`/`BuyJunk` 只是腳本自己的判讀，被使用者當場糾正「單憑 log 不足以說明真的修好了」。
   **修法**：分辨這筆 log 是「被驗證對象本身」（腳本/檔案系統機制，如 semaphore 鎖循環——log 就是直接證據）還是「遊戲行為的代理指標」（買到東西/打贏戰鬥——`Found`/完成訊息都不算數，要有遊戲畫面實際狀態佐證）。詳見 `commands/game-shared-change-guard.md` §C。

2. **觸發條件**：兩個對等實體（帳號/腳本/process）共用底層資源，其中一個失敗、另一個沒事，直接下結論「失敗的那個天生特殊」。
   **現象**：PokeCard 2026-09-09 原本判定 F10（account1 每日任務卡死）是 account1 專屬問題（連續四天都它卡、account2 沒事），交叉比對兩帳號 log 時間軸後發現兩次事故都有一段 10-11 分鐘兩邊同時沉默的窗口，account1 只是進入逾時保護的計時點較早、額度先被吃光。
   **修法**：把兩實體的 log 依真實時間戳交錯攤開比對，找「同時沉默的空白窗口」，而非分開各看各的；檢查失敗方的逾時/計數器是否只是時機差異先中獎。詳見 `commands/game-shared-change-guard.md` §B-1。

3. **觸發條件**：計數器型逾時保護（`tmp>N`）只看次數門檻，沒有換算成實際等待秒數。
   **現象**：`Nikke.py` `EnterGame()` 的 `tmp>360` 實測每輪約 21 秒，換算下來要 126 分鐘才會觸發 escalation；`FrontlineBaseGetHeartPeopleAsk()` 更早之前甚至是宣告了 `tmp=0` 卻完全沒被用到，兩者都造成「卡死時體感上跟沒有保護機制一樣」。
   **修法**：改用 `time.time()` 量測實際經過秒數設 hard timeout（`FrontlineBaseGetHeartPeopleAsk()` 已示範，5 分鐘），不要只用次數計數器，且逾時後要真的執行復原動作（`savelog` + `break`），不能只是宣告變數。

4. **觸發條件**：多個 Claude session 同時處理共用檔案（`Nikke.py`/`common.py`/`game-scheduler.ps1`）或共用執行環境（同一台機器、同一個 CRD 連線）而沒有互相知會。
   **現象**：2026-09-06 game-scheduler 在 Nikke 仍在跑時觸發 PokeCard，兩者同時搶 CRD 畫面控制權；2026-09-07 深夜編輯 `Nikke.py` 時發現檔案在兩次讀取之間被另一個未知來源同時修改過。
   **修法**：改共用檔案前用 `ListAgents` 查有無其他 session 正在處理相關腳本，改完立刻主動 `SendMessage` 通知（附 commit hash + 改了什麼）。詳見 `commands/game-shared-change-guard.md` §A。

5. **觸發條件**：workflow-backup repo 內同時有多個未完工的 plan，其中一個先 commit 了 `evidence/` 子目錄卻還沒 commit 帶 `## Contract` 段落的 plan 主文件。
   **現象**：2026-09-07~09-10 期間至少兩次（`project-bucket-restructure`、`game-wait-click-fail-reduction`）遇到 NAS 端的 `I-1` hook 拒絕 push，錯誤訊息明確指出違反「Contract 必須先於 Evidence」規則，且都不是本 session 造成、也不該由本 session 直接修正別人的 commit 順序。
   **修法**：GitHub push 若成功視為本次完成，NAS 會在違規的 plan 補上 Contract commit 後自動追上；不要為了解開 NAS push 而強推或改動其他 session 的 commit 歷史。
