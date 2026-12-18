---
title: GF2 log 健康度追蹤 + NAS Contract gate hook bug 修復 + 跨遊戲除錯方法論
date: 2026-09-10
cwd: <CLAUDECODE-ROOT>
topics: [gf2, game-automation, nas-git-hook, wait-click-fail, cross-session-collaboration]
status: raw
---

## §A 關鍵問題

GF2 遊戲自動化專案的例行 log 健康度檢查與 wait-click Fail 逐步收斂長期工程，過程中意外發現並協助修復一個會擋住全體 session push NAS 的共用 git hook bug，並跟 Nikke/PokeCard 三方協作固化了幾條跨遊戲腳本除錯方法論。

## §B 結論・決策・解法

- F9（2026-09-07 GF2 `pic_click Failed` + `LimitEvent No reward`）結案為單次自癒事件：比對同一天稍晚與隔天同一函式都正常執行，判定非圖片過期，見 `project/repeatable/game-automation/gf2/runtime/RESUME.md` F9。
- F5（開 3 天的空白 SikuliX IDE，PID 13268）結案為使用者刻意保留的工具、非殘留異常，跟 `project/repeatable/game-automation/game-scheduler/` 對齊（使用者 2026-09-08 09:36 已澄清過）。
- NAS `hooks/update`（`<NAS-WORK-SHARE>\claude-workflow-backup.git\hooks\update`）I-1 規則 1 有 off-by-one bug：`git rev-list OLDREV..COMMIT -- PLAN_MD | tail -n +2` 在「只有一個更早 Contract commit」（最常見情況）時會把唯一結果砍成空字串，誤判 REFUSE。由 GF2 診斷、「Workflow backup project setup」session 獨立覆核（含正負案例雙向測試）並部署修復（commit `307547e`，2026-09-09，原版備份於 `settings/nas-hooks-backup/update.bak-20260909`），部署後一次追回落後 29 個 commit（約 15 小時）的 NAS。
- wait-click Fail 逐步收斂長期工程啟動（使用者 2026-09-09 定調）：`method="wait"` 的 `pic_click` Failed 都是真問題不是雜訊，**禁止**改成 `method="exists"` 迴避。GF2 09-08 唯一一筆（`GetReward()` 「一鍵祝福」按鈕）根因查明是當日祝福次數 3/3 已滿，非圖片過期或改版。跨遊戲彙整見 `plans/game-wait-click-fail-reduction/game-wait-click-fail-reduction.md`。
- PokeCard F10（account1 連續多天卡 `friend_click`）一度誤判成「account1 特有問題」，把兩帳號 log 依時間交錯攤開比對後改判為共用單執行緒 process 週期性凍結（約 10~11 分鐘）、account1 只是每次都比 account2 早打完戰鬥、先進入計時保護窗，有確定性原因，非純運氣。
- GF2/Nikke/PokeCard 三方協作把上述兩條方法論固化進 `commands/game-shared-change-guard.md`：**B-1**「A 出問題、B 沒事」時先排除共用資源再談 A 特殊（沒有平行實體時可用「同一件事的其他發生時間點」當替代對照組）；**C-1** 排除性結論只對當次事故成立，同症狀復發要重新蒐證，不能沿用舊結論。
- PokeCard 轉知另一個坑：`common.pic_click(sec=0)`（`method="exist"` 預設）是零等待即時檢查，不是 timeout 太短。GF2.py 稽核 18 處 `sec=0` 呼叫：13 處在重試迴圈內風險低，5 處（`GetRewardClick()` 107-109 行、`BackTitle()` 161-167 行）風險中高但有外層迴圈兜底，未觀察到實際失敗證據，待使用者裁示是否現在修，見 `project/repeatable/game-automation/gf2/runtime/sec0-exist-audit.md`。

## §C 長期事實

- `project/` 目錄結構 2026-08-30 起全面改為目錄形式（`<bucket>/<name>/` 六檔骨架：`INDEX.md`/`requirements-raw.md`/`agent/{AGENT,PROJECT}.md`/`runtime/{RESUME,PROCESS_LOG}.md`），2026-09-09 進一步把 `longterm` 併入 `repeatable`。遊戲自動化相關專案現在都在 `project/repeatable/game-automation/<name>/` 底下（`gf2`/`nikke`/`pokecard`/`game-scheduler`/`sikulix-runcmd-dependency`）；原本的系統層 `sikulix-game-automation` 專案已拆解，內容分流進 `[[game-automation-system]]`（背景/事故史）與 `commands/game-shared-change-guard.md`（協作流程本身，含改共用檔案前的檢查、跨腳本因果推論標準、「已修好」宣稱的驗證標準）。
- `game-log-query.ps1`（`<WORK-SCRIPT>\game-log-query\game-log-query.ps1`）的 `$NOT_FOUND_NOISE_PATTERN` regex 少算 `[pic_click][wait][HH:MM:SS] Failed:` 這種方法名後多一組時間戳記括號的格式，noise 計數會低估（不影響 real error 計數），尚未修，已開背景任務追蹤。
- `common.py:206` `CapturePic()` 的 `item[0:22]` 字元截斷會把 `<HHMMSS>_<樣板名>.png` 腰斬再補一次 `.png`，變成 `220043_1755769139373.p.png` 這種雙副檔名，檔名對不回原始樣板名（系統層 bug，非 GF2 專屬，未修）。
- `<LEGACY-BACKUP-REPO>` 是多個 Claude session 共用同一份本機 working directory（不是各自獨立 worktree）：暫存但未 commit 的編輯可能被另一個 session 的 git 操作（`pull --rebase`/`checkout`）清空、或被另一個 session 的 commit 意外一起收編。2026-09-10 實際發生過一次（內容沒有遺失，重做後被收編進另一個 session 的 commit），是這套多 session 協作模式的已知結構性風險，`project/repeatable/asset-maintain/backup-maintain/` 有更完整的記錄。

## §D 踩雷

- **觸發**：判斷某個共用進程/工具是不是「異常殘留」時，只沿用自己專案舊 finding 的框架 → **現象**：GF2 把已開 3 天的空白 SikuliX IDE 當「搶焦點」風險回報給 PokeCard，其實 `game-scheduler` 專案已經記錄過使用者澄清是刻意工具 → **修法**：下因果/風險結論前，主動查一輪「還有沒有其他專案/文件已經記錄過同一件事」，不要只看自己手上這份資料。
- **觸發**：看到「A 失敗、B 沒事」這種不對稱結果 → **現象**：PokeCard 直接推論「account1 特有問題」，沒有做真正的交叉比對 → **修法**：把 A、B 的 log 依真實時間戳交錯攤開比對，找兩邊同時沉默的空白窗口，檢查是不是對到一個共用的計時器/鎖，而不是分開各看各的。
- **觸發**：一次事故的排除性結論（「這次不是 X 造成的」）→ **現象**：容易被誤讀成對症狀本身的永久結論，同症狀復發時沿用舊結論不重新蒐證，PokeCard 差點犯這個錯 → **修法**：排除性結論只對當次蒐證涵蓋的那個事故成立，回報措辭要帶事故範圍限定，同症狀第二次出現先假設是新的獨立事故。
- **觸發**：git 服務端 hook（不在版控裡的檔案）邏輯裡用 `rev-list A..B -- PATH | tail -n +N` 這種「砍掉輸出前 N 行」的寫法排除自己 → **現象**：候選結果剛好只有 N-1 筆或更少時會被整段砍空，觸發非預期的 fail-closed REFUSE（NAS `hooks/update` 實際案例）→ **修法**：改用「查詢範圍縮到 `COMMIT^`（父 commit）」取代「砍輸出的前幾行」，讓「排除自己」這件事透過 range 邊界本身完成，不要事後用 `tail` 砍行數。
