---
title: game-scheduler semaphore 搶鎖/孤兒鎖事故排查與跨 session 協作
date: 2026-09-10
cwd: <CLAUDECODE-ROOT>
topics: [game-scheduler, semaphore, cross-session-collaboration, git-concurrency, permission-lifecycle]
status: raw
---

## §A 關鍵問題

game-scheduler 排程器的 semaphore 搶鎖／孤兒鎖連環事故排查（2026-09-06～09-10）：先是 Nikke／PokeCard
同時搶到 `RemoteRun_lock.txt` 同時操作 CRD，接著 PokeCard 自己留下孤兒鎖卡住其他遊戲；過程中建立了
Nikke／PokeCard／game-scheduler 三 session 交叉協作查證的模式，並附帶處理了一次性專案清理與
permission-lifecycle 例行維護。

## §B 結論・決策・解法

- **B5 根因**：2026-09-06 Nikke 與 PokeCard 同時搶到 `RemoteRun_lock.txt` 鎖、同時操作 CRD，根因是
  `common.py` 的 `Semaphore("lock")` 舊版用 `open(file,'w')` 盲寫、無原子性——`wait()` 判斷「檔案不存在」
  跟 `lock()` 真正建立檔案之間有時間差，兩支腳本的 60 秒輪詢可能同一窗口都通過檢查、都寫入。
  由 PokeCard session 修復：改用 `os.open(file, O_CREAT|O_EXCL|O_WRONLY)` 原子建立，`EEXIST` 才視為搶輸退回重試。
- **Q4 決策（結案）**：修好 B5 後，不在 `game-scheduler.ps1` 層再加跨遊戲防呆——延續 2026-08-29 既有決策
  「semaphore 只用 `common.Semaphore` 一個 primitive 表達，PowerShell 端不疊排隊/判斷邏輯」，使用者原話
  「不要再疊機制」。
- **B6 事故與解法**：2026-09-06 12:36:33 起 PokeCard 自己的鎖沒有正常 release，變成孤兒鎖，卡住
  Ankulua/GF2/Bahamut 長達 18+ 小時（Watch-RunningProcess 的孤兒鎖清理只在「scheduler 追蹤中的 process
  歸零」才觸發，Nikke 還活著就永遠不會清）。2026-09-07 07:54:36 由使用者手動點 tray「⏹ 停止執行中腳本」
  （`Stop-GameScripts`）一次強殺 15 個殘留 process 並清鎖解決，非本專案原本規劃的三選一方案。
- **Q6 懸案（未解決）**：2026-09-06 11:49:23～11:50:24 這 61 秒窗口內鎖曾經消失又被 PokeCard 重建，但
  Nikke 自己從未呼叫過 `release()`。Nikke／PokeCard／game-scheduler 三 session 交叉排除所有「會留下 log
  記錄」的路徑（Nikke 自己 release、`Stop-GameScripts`、孤兒鎖清理、robocopy 同步排除、殘留測試腳本、
  PSReadLine 互動指令歷史）皆不成立，USN Journal 查詢需要系統管理員權限，未執行。根因至今不明。
- **跨 session 協作模式教訓**：交接來的「已排除假設」仍要用自己專案的證據覆核一次，不能只信對方口頭確認
  ——這次 Nikke session 交接時說「已跟 PokeCard 對過不是手動點擊」，game-scheduler 這邊獨立查源碼跟 log
  格式後發現邏輯上矛盾（`Triggered PokeCard` 這行 log 只可能來自 tray 手動點擊或 `Invoke-Tick`，後者已
  排除）。已寫入 `commands/game-shared-change-guard.md` 與 `project/repeatable/game-automation/game-scheduler/agent/PROJECT.md` §9。
- **one-shot 專案清理**：`project/one-shot/20260826-game-scheduler-semaphore-design/` 核對後確認內容
  （2026-08-26 queue 設計決策）完全被 `project/repeatable/game-automation/game-scheduler/` 涵蓋且更詳細，
  已刪除（無新內容）。
- **permission-lifecycle audit（2026-09-10）**：實際跑完 Section C 稽核——`list-stale` 0 筆、watermark
  115→112、`pending-audit.json` 清除（用 `permission-lifecycle-clean.ps1 -Action clear-audit-flag`，
  不能用裸 `rm`）。連續多天重複跳出的稽核提醒到此結案。

## §C 長期事實

- `game-scheduler.ps1` 現行版本 v1.4.0（2026-08-30 部署）：PowerShell 端已無 queue/pending 機制，
  `Test-GameRunning` 只做「同一遊戲不重複啟動」判斷，跨遊戲互斥完全交給各腳本自己呼叫的
  `common.py` `Semaphore()`（全部五支遊戲共用同一把 `RemoteRun_lock.txt`）。
- 已知但未修的設計缺口：`Watch-RunningProcess` 的孤兒鎖清理條件是 `$script:RunningProcs.Count -eq 0`
  ——只要有任何一支遊戲還在 scheduler 追蹤清單裡，其他遊戲的孤兒鎖就不會被自動清掉。
- 專案文件路徑規範已變更：`project/longterm/<name>/` 於 2026-09-09 前後全面遷移為
  `project/repeatable/<domain>/<name>/`（例：`project/repeatable/game-automation/game-scheduler/`），舊路徑不再存在。
- `project/repeatable/game-automation/sikulix-game-automation/` 專案已於 2026-09-09 拆解：內容併入
  `llm-wiki/wiki/game-automation-system.md`（腳本層歷史敘事）與新建的 `commands/game-shared-change-guard.md`
  （跨 session 共用檔案協作流程 command，取代原本掛在該專案下的規則）。
- 這台家用機同時有多個 Claude Code session 共用同一份 `<LEGACY-BACKUP-REPO>` git working
  tree/index（不是各自獨立 worktree）。

## §D 踩雷

1. **觸發**：多個 Claude session 同時對 `workflow-backup` repo 操作 → **現象**：`git add -- <自己的檔案>`
   後其他 session 尚未 commit 的變更混進同一個 index，commit 完才發現內容被夾帶（2026-09-09、2026-09-10
   各發生一次，其中一次已 push 到 GitHub 無法安全事後抽掉）→ **修法**：commit 前先看 `git status` 有沒有
   非自己改動的檔案，異常就 `git reset`（mixed，不動 working tree）清乾淨再重新只 add 目標檔案；若已經
   push，不要嘗試 revert/amend 已發布的 commit（風險比留著混雜內容更高），改成在受影響專案的
   `PROCESS_LOG.md` 記錄現象。

2. **觸發**：`Semaphore("lock")` 舊版 `open(file,'w')` 盲寫、無原子性檢查 → **現象**：兩支腳本的 60 秒
   輪詢可能在同一窗口都判斷「鎖不存在」而同時寫入，各自誤判獨佔，造成 2026-09-06 Nikke/PokeCard 同時
   操作 CRD → **修法**：改用 `os.open(file, os.O_CREAT|os.O_EXCL|os.O_WRONLY)` 原子建立，`EEXIST` 才
   視為搶輸退回輪詢重試。

3. **觸發**：`CheckDailyFinish()`（單一腳本自己的每日完成標記）原本共用 `Semaphore()` 的邏輯 → **現象**：
   修好第 2 點的原子鎖後意外連坐波及，PokeCard 每日任務標記機制卡死 5+ 小時（`battle_self_start` 標記
   永遠 EEXIST） → **修法**：`CheckDailyFinish()` 完全脫離 `Semaphore()`，自己獨立實作
   exists/lock/release/get/increase，不共用有獨佔語意的部分。

4. **觸發**：`permission-lifecycle` hook 的 `pending-audit.json` 稽核旗標一直沒被清除 → **現象**：連續
   多天重複跳出同一個 delta 稽核提醒，甚至造成 TODO.md 出現重複項目 → **修法**：直接跑
   `permission-lifecycle-clean.ps1 -Action clear-audit-flag`（用 SKILL 提供的 CLI）；裸 `rm`/`Remove-Item`
   直接刪 `.claude\hooks\` 底下的檔案會被 auto-mode classifier 擋下。

5. **觸發**：`Watch-RunningProcess` 的孤兒鎖清理只看「scheduler 自己追蹤的 process 是否歸零」，不看
   「這把鎖實際上還有沒有主人」→ **現象**：PokeCard 的孤兒鎖在 Nikke 仍存活的情況下永遠不會被自動清掉，
   Ankulua/GF2/Bahamut 卡住超過 18 小時直到人工介入 → **修法**：目前無自動化方案，靠使用者手動點 tray
   「⏹ 停止執行中腳本」全清；這是已知但尚未落地的設計缺口。
