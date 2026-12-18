---
title: 拆解 sikulix-game-automation 系統層專案，內容分散存入 SKILL/command/wiki/contract
date: 2026-09-09
cwd: <LEGACY-BACKUP-REPO>
topics: [game-automation, project-dismantle, contract, multi-session-collision]
status: raw
---

## §A 關鍵問題

`project/repeatable/game-automation/sikulix-game-automation/`（系統層專案骨架）被使用者判定「沒有治理目標，應該要拆掉」。任務：把內容依性質分散存入既有機制（使用方法→SKILL、流程→command、踩雷→wiki、結果審核→contract），讓使用者能安全手動刪除整個資料夾。

## §B 結論・決策・解法

- 四路分散結果：
  - **使用方法→SKILL**：沒有新增能力，既有 `game-sikulix-index`/`game-scheduler-index` 已涵蓋；只修了 `skills/game-sikulix-index/SKILL.md` 裡指向這個資料夾的死連結。
  - **流程→command**：新建 `commands/game-shared-change-guard.md`——改共用檔案（`common.py`/`game-scheduler.ps1`）前後的協作檢查、跨腳本因果推論驗證、「已修好」宣稱的驗證標準三合一，取代原本 `sikulix-game-automation/agent/AGENT.md` 硬性規則 1-3。
  - **踩雷→wiki**：補進 `llm-wiki/wiki/game-automation-system.md`——2026-09-06 三 session 交叉協作事故（PokeCard/Nikke/game-scheduler 同時改共用環境）、「已修好」驗證判準（log 是被驗證對象本身 vs 只是代理指標）。抽樣核對確認 `agent/PROJECT.md` 約 95% 技術史料已存在於既有 wiki 頁（`game-automation-system.md`+`pic-click-migration.md`+`dropbox-sync-layer.md`），不需重複搬遷。
  - **結果審核→contract**：新建兩份 `plans/`——`plans/game-wait-click-fail-reduction/`（原專案裡尚在進行中的 wait-click fail 蒐集工程，2026-09-08 catalog 66 筆原樣搬入，套用 CONTRACT.md audit+fix outcome 格式延續追蹤）、`plans/dismantle-sikulix-game-automation/`（本次拆解本身的 Contract+Evidence）。
- 全域 grep 三輪復查，修掉 **20 個**指向該資料夾的死連結（`nikke`/`gf2`/`pokecard`/`game-scheduler` 各專案的 `AGENT.md`/`INDEX.md`/`PROJECT.md`/`RESUME.md`、根目錄 `TODO.md`（透過 `todo-management` SKILL，commit `69e43d9`）、`home-devices` 專案）。過程中自己抓到一個誤判並修正：一度把 game-scheduler 專案裡不相關的「D3 待辦」誤寫成因本次拆解而關閉，已澄清兩者無關。
- 2026-09-09 最終確認全域 grep 乾淨（剩餘命中僅歷史紀錄/不可變封存/命名範例/姊妹專案），使用者已獲授權手動刪除資料夾。

## §C 長期事實

- `commands/game-shared-change-guard.md`（新建，2026-09-09）：跨 session 共用資源改動前後的協作流程，見 [[Game Automation System]] wiki 頁「多 session 共用資源改動前後的協作流程」章節。
- `plans/game-wait-click-fail-reduction/game-wait-click-fail-reduction.md`（新建）：`pic_click(method="wait")` Failed 事件跨全部 5 支腳本（Nikke/GF2/PokeCard/Ankulua/Bahamut）的長期收斂工程，CONTRACT.md 格式追蹤，O2（fix）現況 RED，優先序見檔案內 Evidence。
- `sikulix-game-automation` 專案的技術史料實質上早已被更早的 wiki ingest（2026-08-20~2026-08-26）完整覆蓋，這個專案骨架本身只是「懸空引用被補上」但沒有產生新的治理價值——這正是判定「無治理目標」的依據。
- 同一天（2026-09-09）姊妹專案 `sikulix-runcmd-dependency` 也被另一個 session 用完全相同的模式拆解（見下方踩雷）。

## §D 踩雷

**觸發條件 → 現象 → 修法**

- 觸發：兩個 session 同一時段各自編輯同一份 `llm-wiki/wiki/game-automation-system.md`（本 session 做 `sikulix-game-automation` 拆解、另一個 session 做 `sikulix-runcmd-dependency` 拆解），事前都沒有用 `ListAgents`/`SendMessage` 互相確認對方在動同一份共用檔案。
- 現象：另一個 session 用 `workflow-backup-git.ps1` 的 `-Files` 精準 add 機制 commit 自己的改動時，`-Files` 只保證「只 add 指定路徑」，不保證「那個路徑此刻只有自己的改動」——結果連帶把本 session 當下停留在同一份檔案的**未提交編輯**一起夾帶進了對方的 commit（`2940597`，commit message 完全沒提到本 session 的內容，`X-Claude-Session` 只標記對方的 session ID）。事後核對確認兩邊改的是檔案裡不同段落，內容沒有遺失或衝突，純屬僥倖；若兩邊改到同一段落，極可能其中一邊被覆蓋且無從察覺（`git diff`/`git log` 都只會顯示夾帶進去的那個 commit，看不出來裡面混了兩個 session 的工作）。
- 修法：沒有事後補救的必要（這次結果是好的），但這正是 `commands/game-shared-change-guard.md` 要防的事——**改共用檔案前用 `ListAgents` 確認有沒有人在動，改完主動通知**。這個案例本身就是最好的反例示範，值得作為該 command 的第一手佐證留存。
