---
title: memory 資料夾退場前的全量逐字封存（52 份 + 2 份孤兒 + MEMORY.md 索引）
date: 2026-08-27
cwd: <CLAUDECODE-ROOT>
topics: [memory-retirement, llm-wiki, workflow-backup, behavior-rules, archive]
status: raw
---

## §A 關鍵問題

`<LEGACY-BACKUP-REPO>\memory\` 這個資料夾要退場（使用者 2026-08-27 判定跨機參考價值低），刪除前必須確認所有內容都已保存在 llm-wiki，不能有任何一份遺失。

## §B 結論・決策・解法

- 2026-08-27 逐字比對結果：`memory/common/`（38 份）+ `memory/home/`（14 份）共 52 份，對照 `llm-wiki/sources/*/memory-<scope>-<檔名>`：
  - 46 份逐字相同（2026-08-26 全量 ingest 已保存）
  - 5 份僅差在 2026-08-27 的交互參照路徑更新（`memory/...` → `project/longterm/...`），實質內容相同
  - 1 份 wiki 完全沒有：`home/feedback_ankulua_hidden_window.md`
- 另發現 `memory/` 根目錄有 2 份「孤兒」檔案，在 common/ 與 home/ 都沒有母本、wiki sources 也查無：`feedback_skill_edits_via_asset_governance.md`（2026-08-13）、`workflow_process_log.md`（2026-07-17）
- `memory/MEMORY.md` 索引本身從未被 ingest，wiki sources 查無
- 使用者 2026-08-27 三項決策：(1) inbox 採全量逐字 dump，不只補差異 (2) memory 走完整退場，相依項一起收尾 (3) 26 份自動載入行為規範的強制力替代機制本次不處理，之後另議
- 退場後的完整備份：`memory/` 壓縮成 zip 封存，wiki 保存知識、zip 保存原始檔

## §C 長期事實

- `memory/` 根目錄的 47 份扁平檔是 `asset.ps1 -Action memory-deploy` 產出的副本，其中 40 份與 common/home 母本逐字相同，5 份是較舊的 stale 版，2 份是上述孤兒
- 刪除 memory 資料夾會連帶影響的相依項（2026-08-27 實測）：
  1. `~/.claude/settings.json` 第 178 行註冊的 hook `<WORK-SCRIPT>\hooks\memory-index-size-hook\check-memory-index-size.ps1`，讀取 `%USERPROFILE%\.claude\projects\C--ClaudeCode\memory\MEMORY.md`
  2. `work-script/asset/asset.ps1` 的 memory-new / memory-edit / memory-deploy / memory-list 動作，以及 `_execute-item-tests/` 底下 5 支測試（test-describe-memory-actions、test-memory-deploy、test-memory-list、test-memory-utf8-roundtrip、test-no-stale-references）
  3. junction：`~\.claude\projects\C--ClaudeCode\memory` 指向 `workflow-backup\memory`，刪除後成為斷鏈
  4. 文件參照：`settings/CLAUDE.md`、`settings/DELEGATION-INDEX.md`、`skills/claude-backup/SKILL.md`
- feedback 與 workflow 類共 26 份原本每次對話自動注入 context，退場後改為 wiki 主動查詢，強制力下降（已知風險，使用者同意本次不解）

## §D 踩雷

- 觸發條件：以為 2026-08-26「全量 ingest 60 份 memory」等於「memory 全部內容都在 wiki」→ 現象：實際比對後有 1 份 MISSING、2 份根目錄孤兒、MEMORY.md 索引共 4 項不在 wiki，直接刪除會遺失 → 修法：刪除前一定要逐檔 diff 比對（`memory/<scope>/<檔名>` vs `llm-wiki/sources/*/memory-<scope>-<檔名>`），不能靠 ingest 紀錄推論
- 觸發條件：只比對 `common/` 與 `home/` 兩個子資料夾 → 現象：漏掉只存在於 `memory/` 根目錄、沒有母本的孤兒檔 → 修法：根目錄扁平檔也要逐份反查是否有 common/home 母本

## 全量逐字封存

以下為 2026-08-27 當下 `workflow-backup/memory/` 的完整內容，共 55 份（MEMORY.md 索引 1 + common/ 38 + home/ 14 + 根目錄孤兒 2）。根目錄的 40 份純副本與 5 份 stale 副本不重複收錄（母本已在 common/ 或 home/ 段落）。


### 索引

===== FILE: MEMORY.md =====

### common/ — 通用行為規範/操作習慣
- [Confirm plan before executing](common/workflow_confirm_before_execute.md) — propose a plan first, wait for explicit go-ahead before any side-effect action
- [No deferral on agreed scope](common/feedback_no_deferral_on_agreed_scope.md) — 使用者說「一起做」後不能只做一半再說「留到之後」；不確定細節要在執行前問，不是交付後
- [SKILL creation workflow](common/workflow_skill_creation.md) — pointer only, full SOP now lives in skill `meta-create-skill`
- [SKILL execution discipline](common/workflow_skill_execution_discipline.md) — follow existing SKILL's SOP literally, don't silently re-derive; flag deviations explicitly
- [Retrospective review after task segments](common/workflow_retrospective_review.md) — proactively self-critique for gaps/better solutions/better process after each task
- [Check taxonomy before Skill/Subagent/Plugin work](common/feedback_skill_taxonomy_check.md) — always cross-check `meta-skill-taxonomy` § 4 first, don't rely on a single meta-* SOP alone
- [Target spec iteration](common/workflow_target_spec_iteration.md) — user's verbatim rule: don't delete/re-add when fixing a flawed rule/design, write the desired properties as a spec first, classify existing state against it, iterate toward the spec instead of oscillating
- [Permission rule path format on Windows](common/feedback_permission_path_format_windows.md) — Read/Edit/Write path rules need Windows backslash format (`C:\\...`), NOT Git Bash `//c/...`; silently never matches, restart doesn't help
- [feedback-use-memory-manager](common/feedback_use_memory_manager.md) — 建立/修改/部署 memory MD 時一律走 asset.ps1 -Action memory-*，不直接 Write/Edit；含命名規則與 scope 判斷指引
- [feedback-ciminstance-self-match-filter](common/feedback-ciminstance-self-match-filter.md) — Get-CimInstance CommandLine filter 在 Claude Code session 裡執行時會自我匹配；補 `Where-Object { $_.ProcessId -ne $PID }` 排除
- [feedback-git-add-scope-own-session-only](common/feedback-git-add-scope-own-session-only.md) — git add 只限本次 session 自己建的檔案，其他 session 的 unstaged 改動不碰、不提議
- [feedback-bash-tool-for-scripts](common/feedback_bash_tool_for_scripts.md) — 呼叫固化 script 時用 Bash 工具而非 PowerShell 工具，才能命中 auto-allow 規則
- [Token-efficient long sessions](common/feedback_token_efficient_long_sessions.md) — 對話累積龐大後主動建議切新對話、subagent查證據、減少原始輸出貼進對話
- [feedback-work-script-docs-chinese](common/feedback_work_script_docs_chinese.md) ??work-script 工具文件(README/USAGE/CHANGELOG)一律用繁中撰寫，不要漂移回英文
- [reference-todo-sync-target](common/reference_todo_sync_target.md) — todo-management SKILL 的 TODO.md 同步目標定義（local-folder，指向 workflow-backup/TODO.md）
- [reference-google-tasks-connection](common/reference_google_tasks_connection.md) — Google Tasks 連線資訊：tasklist、憑證路徑、同步狀態檔位置，供 todo-google-tasks-sync 使用
- [feedback-retired-folder-fallback](common/feedback_retired_folder_fallback.md) — rm -rf 被 permission-lifecycle hook 硬擋時，改用 mv 移到 <WORK-SCRIPT>\_retired\<name>-<date>\...
- [feedback-reply-language-chinese](common/feedback_reply_language_chinese.md) — Claude自己的回覆文字一律用中文，不要跳成英文（script內部訊息/文件另有規則不受影響）
- [feedback-todo-edit-triggers-backup-push](common/feedback_todo_edit_triggers_backup_push.md) — todo-management 寫完 TODO.md 後要主動接 claude-backup commit-push，不能只靠當下想到
- [feedback-mark-chapter-on-background-wait](common/feedback_mark_chapter_on_background_wait.md) — 背景任務(bash/powershell/agent)在等結果時，先mark_chapter標記再專心等，不分心開新支線
- [feedback-log-review-scope-discipline](common/feedback_log_review_scope_discipline.md) — 查log/診斷時只報告有具體證據的問題，不對異常現象做未查證的定性猜測
- [feedback-feedback_ps1_encoding_utf8bom](common/feedback_feedback_ps1_encoding_utf8bom.md) — PowerShell 5.1 Big5 環境必須用 UTF-8 BOM 存 ps1，否則中文/emoji parse 失敗
- [feedback-test-before-delivery](common/feedback_test_before_delivery.md) — 腳本/常駐程式交付前必須實際啟動驗證，不能只確認語法就算完成
- [feedback-feedback_todo_skill_garbled_fallback](common/feedback_feedback_todo_skill_garbled_fallback.md) — todo-management SKILL 透過 Skill() 載入時亂碼時的 fallback 規則，以及完成項目的正確行為
- [feedback-bash-vs-powershell-tool-dollar-vars](common/feedback_bash_vs_powershell_tool_dollar_vars.md) - PowerShell 指令含 $env:/$_/backtick 逃逸字元時要用 PowerShell 工具，不要用 Bash 工具包一層——POSIX sh 會提前誤解析這些符號

### home/ — 這台機器專屬
- [TW stock data verification rules](home/feedback_tw_stock_data_verification.md) — 平和客觀語氣、數字須經證交所 OpenAPI 比對否則不給；查證操作步驟見 skill `finance-verify-twse-data`（Skill 格式跨 Code/Cowork/Chat 通用，同一份內容）
- [Commute weather route](home/commute_weather_route.md) — fixed Beitou↔亞東醫院 route + stops, report as table on weather queries
- [CWA opendata API reference](home/reference_cwa_opendata_api.md) — key lives in settings.local.json (not git-backed), dataset IDs + query pattern for real PoP%
- [work-script convention](home/feedback_work_script_convention.md) — standalone deliverables go under `<WORK-SCRIPT>\<ProjectName>\`, one subfolder per project
- [Sikulix legacy flexibility](home/feedback_sikulix_legacy_flexibility.md) — 系統從2015年堪用累積至今，改進時不必遷就現狀，可跳脫思考重新設計
- [feedback-game-automation-todo-tagging](home/feedback_game_automation_todo_tagging.md) ??遊戲點擊TODO一律加[遊戲點擊]分類標籤；owner標籤純資訊性不做篩選；分類標籤未來要跟Google Tasks對照
- [feedback-pic-click-random-position](home/feedback_pic_click_random_position.md) — common.pic_click 點擊比對到的圖片時是範圍內隨機選一點，不是固定座標——正式生產腳本要用 pic_click(pattern)，不要寫死 click(Location(x,y))
- [feedback-nas-push-sessionid-required](home/feedback_nas_push_sessionid_required.md) — v2.0.3起-SessionId自動讀env:CLAUDE_CODE_SESSION_ID，NAS push不用再手動帶session id
- [reference-plans-folder](home/reference_plans_folder.md) — 計畫文件存放位置：workflow-backup/plans/，GitHub 自動備份
- [feedback-game-scheduler-deploy-missing](home/feedback_game_scheduler_deploy_missing.md) — game-scheduler 每次更新後必須 deploy ps1 到 Dropbox 目錄並驗證啟動，漏做導致每次新版都無法啟動
- [reference-memory-dir-is-junction-to-workflow-backup](home/reference_memory_dir_is_junction_to_workflow_backup.md) - 本機 ~/.claude/projects/.../memory 是 junction，實體就是 workflow-backup/memory，不是獨立複本
- [feedback-feedback-game-automation-read-index-first](home/feedback_feedback_game_automation_read_index_first.md) - 遊戲自動化任務前必須先讀 game-sikulix-index skill，不得自行推斷系統架構
- [feedback-game-scheduler-debug-order](home/feedback_game_scheduler_debug_order.md) - game-scheduler 排查順序：SKILL.md → bat → common.py → log，不可先讀 log 就下結論
- [feedback-ankulua-hidden-window](home/feedback_ankulua_hidden_window.md) - Ankulua SKL 固定用 Hidden 視窗啟動，因觸發頻率高會干擾使用；不用每次再問

===== END FILE: MEMORY.md =====

### common/（38 份）

===== FILE: common/feedback-ciminstance-self-match-filter.md =====

---
name: feedback-ciminstance-self-match-filter
description: Get-CimInstance Win32_Process CommandLine filter 在 Claude Code session 裡會自我匹配，修法是排除 $PID
metadata: 
  node_type: memory
  type: feedback
  originSessionId: d90d0079-f7e8-4d19-ad01-226735ffc38d
  modified: 2026-08-23T14:26:53.519Z
---

`Get-CimInstance Win32_Process | Where-Object { $_.CommandLine -like '*some-script.ps1*' }` 在 Claude Code 的 PowerShell session 裡執行時，若 filter 字串出現在當前 session 的 `-Command "..."` 參數裡（例如 Where-Object 的條件本身），會把當前 process 的 PID 一起匹配進結果。

**Why:** Claude Code 執行 PowerShell 的方式是把整段指令作為 CommandLine 傳給 powershell.exe，filter 字串（如 `game-scheduler.ps1`）因此出現在當前 process 的 CommandLine 裡，滿足 `-like` 條件。

**How to apply:** 每次用 CommandLine filter 查特定腳本的程序時，一律補上：
```powershell
| Where-Object { $_.ProcessId -ne $PID }
```
或改在 `Start-Job` 裡執行查詢，讓查詢 process 的 CommandLine 不含 filter 字串。

===== END FILE: common/feedback-ciminstance-self-match-filter.md =====

===== FILE: common/feedback-git-add-scope-own-session-only.md =====

---
name: feedback-git-add-scope-own-session-only
description: git add 範圍只限本次 session 自己建立的檔案，不碰其他 session 的 unstaged 改動
metadata: 
  node_type: memory
  type: feedback
  originSessionId: d90d0079-f7e8-4d19-ad01-226735ffc38d
  modified: 2026-08-23T14:31:34.374Z
---

wiki-save 或任何 git 操作時，只 add 本次 session 明確建立/修改的檔案路徑。

**Why:** workflow-backup 裡常有其他 session 留下的 unstaged 改動（stash pop 還原後可見），代替其他 session commit 會打亂各自的節奏和 context。使用者明確糾正：「別的 session commit 你別管」。

**How to apply:** 每次 git add 列出明確的檔名（如 `llm-wiki/inbox/<新檔名>`），不使用 `git add -A` 或 `.`；看到 stash pop 帶出的其他改動一律忽略，不提議一起推。

===== END FILE: common/feedback-git-add-scope-own-session-only.md =====

===== FILE: common/feedback_auto_allow_management.md =====

---
name: feedback-auto-allow-management
description: 自動允許規則的完整管理生命週期——新增時分類/評估、對話中反覆授權時主動建議、寫法偏好、累積觸發整併審核、執行前優先套用既有允許寫法。
metadata:
  node_type: memory
  type: feedback
---

自動允許規則（`permissions.allow`）的完整管理生命週期。

## 規則 1：新增時同步兩個檔案

使用者說「加自動允許」時，**同時寫入兩個檔案**：
- 本機 `~/.claude/settings.json` 的 `permissions.allow` 陣列（立即生效）
- 共用 repo `workflow-backup/settings/global-permissions-allowlist.json` 的 `permissions.allow` 陣列（備份副本，換機/重灌時的還原依據）

**例外**：規則 5 評估後判定「僅本機有意義」的規則，只寫入本機 `.claude/settings.local.json`（專案層），不進 global。

**Why:** 只寫本機的話，這份規則就沒有備份，環境重建時得從頭再加一次。

**How to apply:** 使用者要求「加自動允許」時，先跑規則 5 評估（實用性/危險性）→ 通過的才寫入 global；不論通過與否，本機的部分都要寫入 settings.json（如果評估判定僅本機有意義，寫入 settings.local.json 即可）。

## 規則 3：對話中反覆授權時主動建議

同一個或高度類似的操作（同工具、同或近似參數樣式），在**同一對話中被使用者手動核可 3 次以上**，主動建議：「這個操作已經授權 N 次了，要不要加自動允許？」

- 使用者說要 → 依規則 1 執行（含規則 5 評估）
- 使用者說不要 → 記住這對話不再問（同對話不重複建議同一個操作）

**Why:** 反覆同意同一件事等於用行動表達「不用每次問」，但沒明文說「加自動允許」Claude 會繼續問下去。主動辨識這個模式讓使用者省去每次都要開口的成本。

**How to apply:** 判斷「同或高度類似」的標準寬鬆一點沒關係（寧可多建議、不要漏），使用者說不要就不要再問。判斷時機是在完成當次授權動作之後，不是在請求授權時（避免打斷正在做的事）。

## 規則 4：規則寫法偏好——明確而非萬用

新增自動允許規則時的兩條寫法偏好：

**（a）Bash git 操作用 `git -C "<path>" <op>` 寫法，不用 `cd "<path>" && git <op>`**

- 只維護一組（`git -C`），對應 CLAUDE.md 對 git 呼叫的明確建議
- Claude 每次呼叫 git 都主動用這個寫法，遇到 `cd && git` 觸發 prompt 就是提醒改回來
- 不同時維護兩組寫法避免規則清單膨脹一倍

**（b）不用範圍過大的 wildcard 換取條目減少**

- ❌ `Bash(git -C "<path>" *)` 一條吃掉所有 git 操作——會放行 `reset --hard`、`push --force`、`branch -D`、`clean -f` 等破壞性操作
- ✅ 逐條列具體安全操作（status / add -A / commit -m * / push origin main / log* / diff* / fetch* / pull*）
- Wildcard 只用在**內容變異但操作本身安全**的位置（例如 `commit -m *` 只放行訊息變化，`log*` / `diff*` 是唯讀操作）

**Why:** 2026-07-18 整併 workflow-backup git 規則時發現：18 條 = 9 種操作 × 2 種寫法（git -C + cd && git），評估後只保留 9 條 git -C 寫法。用 `Bash(...*)` 全 wildcard 雖然只要 1 條但會擴權到破壞性操作，違反規則 3 邊界。

**How to apply:** 新增或審核自動允許規則時檢查兩點：(1) git 操作只用 `git -C` 寫法，不新增 `cd && git`；(2) 若使用者提議用全 wildcard 收斂，主動指出破壞性操作會被放行，建議改為逐條列具體操作。

## 規則 5：新增規則時主動評估「實用性」與「危險性」

Claude 在寫入新規則**之前**，主動評估並回報給使用者：

**（a）實用性（值不值得進共用備份）**

- 這規則含有機密/環境特定的識別碼嗎？（帳密、內部 IP、SSH 目標等）→ **不進 global**，只留本機
- 使用頻率預期：反覆使用還是一次性？
  - 例：`Bash(grep -n "特定字串" 特定檔案)` 這種一次性指令 → **不值得加規則**（會累積成雜訊）

**回報形式**：「這條**實用性**：✅ 通用可進 global / ❌ 僅本機用 settings.local.json / ❌ 一次性建議不加」

**（b）危險性（爆炸半徑）**

- 是否涵蓋破壞性操作？（`rm -rf`、`sudo`、`push --force`、`reset --hard`、`branch -D`、`clean -f`、`chmod` 全域、`>` 覆寫敏感檔）
- Wildcard 範圍是否過寬？（例如 `Bash(git *)` 會涵蓋 `git reset --hard`）

**回報形式**：「這條**危險性**：✅ 安全 / ⚠️ wildcard 過寬建議收窄為 X / ❌ 涵蓋破壞性操作不建議加」

**決策權在使用者**：Claude 只評估並回報，通過的才寫入 global；不通過的按使用者裁示辦理（改寫、只加本機、或不加）。

**Why:** 之前累積了 270 條 `settings.local.json` 規則沒審過，很多是一次性的 `grep -n`、`find -name` 這種——真點 always allow 那當下沒思考「這條長期有沒有用」。新增時強制評估能從源頭停止累積雜訊，同時把要不要進共用備份的判斷也做在源頭而不是事後補審。

**How to apply:** 使用者說「加自動允許」時，Claude 先讀規則要新增的內容，跑 (a)(b) 兩項評估並列表回報，使用者看到後決定寫入位置和內容修改；之後才依規則 1 執行寫入。

## 規則 6：執行指令前先查有沒有已允許的寫法，優先套用

執行任何指令前，先檢查本機 `~/.claude/settings.json`／專案層 `.claude/settings.local.json` 的 `permissions.allow` 有沒有涵蓋這個操作的已允許寫法（同工具、同或高度相容的參數樣式）。有的話直接照那個已允許的寫法執行，不要換一種功能相同、但沒被允許的包裝方式去跑（會觸發不必要的確認提示，使用者得再等一次）。

- 例：已允許 `Bash(git -C "<path>" status)`，就不要寫成 `cd "<path>" && git status`（規則 4(a) 已有此例，這裡是把它推廣到所有工具，不限 git）
- 例：已允許 `Bash(npm run build)`，加了不影響行為的 flag（如 `--silent`）觸發新的字串比對而重新提示時，優先用已允許的原始寫法
- 例（2026-07-18 實例）：`git -C "<path>" add -A`、`commit -m *`、`push origin main`、`push nas main` 都個別允許，但寫成 `cd "<path>" && git add X && git commit -m "..." && git push origin main && git push nas main` 這種串接單一指令，**整串字面比對不會命中任何一條**（每條規則只涵蓋單一操作，不是整條複合指令），照樣跳確認。git 多步驟操作要拆成多個獨立 Bash 呼叫，每個呼叫各自用已允許的 `git -C` 單一操作寫法，不要用 `&&` 串起來一次下

**Why:** 使用者不想每次都要等確認，尤其是操作本身安全、只是措辞或參數包裝方式不同的情況。指令沒有實質風險變化時，用已知安全、已經允許過的寫法執行，等同於使用者已經用行動表示「這件事不用再問」；規則 4(a) 已經對 git 訂了這個原則，但範圍應該推廣到所有指令，不是只有 git 才這樣做。

**How to apply:** 動手執行前養成習慣先想「這個操作有沒有已經被允許的等效寫法？」，有就直接用；沒有完全對應但功能相近時，優先選最接近已允許寫法的參數組合。**邊界不變**：破壞性操作（`push --force`、`reset --hard`、`branch -D`、`clean -f` 等）永遠不能因為「找到看似類似的已允許規則」就繞過確認——這條只管「同一個安全操作的不同寫法」，不能拿來當作擴權到危險操作的理由。

## 規則 7：整併性審核機制 —— `permission-lifecycle-hook`（2026-07-24 起，取代舊機制）

**2026-07-24 機制變更**：舊機制（`ops-permissions-audit` SKILL、`/permissions-audit` slash command、共用水位檔 `global-permissions-allowlist.json`、`permissions-audit-hook`）已全數刪除，本機 + GitHub 共用副本都清掉了，改用更完整的 `permission-lifecycle-hook`（同時涵蓋累積量提醒 + 危險指令攔截 + 重複無規則指令偵測）。決策過程與細節見 `workflow-backup/process-logs/ops/log.md` 2026-07-24 條目、`TODO.md` 對應條目。

**新機制**：`work-script/hooks/permission-lifecycle-hook/`（SessionStart + PreToolUse + UserPromptSubmit 三支 hook 合一）：

- **SessionStart**：延續「累積量達門檻提醒審核」的精神，watermark 存在本機 `permission-lifecycle-hook/watermark.json`。門檻從舊機制的 20 條改成 10 條。
- **PreToolUse**：新增能力，硬擋危險指令（`rm -rf`、`git reset --hard`、`git push --force` 等），在 allow-once/always-allow 選項出現前就攔截
- **UserPromptSubmit**：新增能力，偵測「重複出現但沒有對應 allow rule」的指令組合，主動提醒考慮加規則
- 沒有對應的 SKILL/slash command 了——要看完整審核報告用 `analyze-execution-log.ps1` 手動跑，不再有 `/permissions-audit` 這個獨立觸發指令

**How to apply:** 重新設定這台機器時，參考 `work-script/hooks/permission-lifecycle-hook/README.md` 的內容重建即可。

---

## 規則 9：優先用內建工具，不用 Bash 等效指令

Claude Code 有多個內建工具已經涵蓋常見「查看檔案內容/列檔案/搜尋文字」用途，這些**不需要 Bash permission**、也**不受 wildcard 安全問題影響**（因為完全不進 shell）。

**強制替代對照**：

| 需求 | ❌ 不要用 Bash | ✅ 用內建工具 |
|------|--------------|--------------|
| 讀檔內容 | `Bash(cat file)` | `Read` |
| 讀前 N 行 | `Bash(head -N file)` | `Read` with `limit` |
| 讀後 N 行 / 特定行段 | `Bash(tail -N file)` / `Bash(sed -n 'X,Yp' file)` | `Read` with `offset` + `limit` |
| 搜尋文字內容 | `Bash(grep 'pattern' file)` | `Grep` |
| 找檔案 by 名字/pattern | `Bash(find dir -name '*.md')` | `Glob` |
| Python 一行式（debug / JSON 處理） | `Bash(python -c '...')` | 寫到 scratchpad → `Bash(python "C:/.../Temp/claude/*)`（narrow rule 已允許） |

**Why:** 用內建工具有三個好處——(1) 零 permission 問題（不進 shell）、(2) 結構化輸出（例如 Read 附行號、Grep 支援 output_mode）、(3) 效能（不 spawn subprocess）。用 Bash 版是「選錯工具」而不是「必要」。這條規則實質關閉了 wildcard target spec § 規則 8 的 8 個高風險 gap（原 12 條 wildcard 移除 8 條，改由內建工具承接）。

**How to apply:** 執行任務時 default 想 Read/Grep/Glob，只有它們做不到的情境（例如需要指令組合、需要副作用、需要 sudo 等）才 fallback 到 Bash。若過去累積的 Bash 呼叫習慣用了 cat/grep/find，主動改用工具版本、不視為「壞習慣改不掉」而繼續加 Bash 規則。

## 規則 10：採用固化 script 後、對應舊 auto-allow 規則的清理

採用了固化 script（例：`skill-manager.ps1`、`workflow-backup-git.ps1`、`asset.ps1`（含 memory-* 動詞）、`permission-lifecycle-hook`）後，在 `~/.claude/settings.json` + `.claude/settings.local.json` 中移除被 script 涵蓋的舊 auto-allow 規則。目的：避免規則清單膨脹、也讓「一支 script 一條規則」的固化收益真正實現。

`workflow-backup/settings/global-permissions-allowlist.json`（備份副本）**不隨採用進度清理**，保留完整性以供環境重建時參考；本機 script 採用後再自己收斂。

### 各 script 對應的舊規則清單（供 review 參考、不是強制清單）

| 採用了 script | 可考慮清的舊規則 |
|---|---|
| **skill-manager.ps1** | `Edit(**/SKILL.md)` / `Write(**/SKILL.md)` / `Edit(**/CHANGELOG.md)` / `Write(**/CHANGELOG.md)`（改由 script 內部處理寫入） |
| **workflow-backup-git.ps1** | 各條 `Bash(git -C "<path>" add -A / commit -m * / push origin main / push nas main / pull* / fetch*)`（commit-push 序列改由 script 一次處理）；**保留** `log*` / `diff*` / `show*` / `status*` 這類唯讀查詢 |
| **permission-lifecycle-hook** | 沒有對應舊規則要清（hook 是新增機制，harness 被動觸發、不需要 Claude 側 auto-allow 規則） |

**時機**：第一次為某支 script 做清理時，加一則 process log 條目到 `process-logs/ops/log.md`，標題 `YYYY-MM-DD — script adoption cleanup: <script name>`，內容涵蓋：
- 採用了哪支 script、什麼時候
- 移除了哪些具體規則（貼原文字串），每條附一句「為什麼可移除」
- 保留了哪些「看起來相關但實際還需要」的規則 + 理由

---

## 規則 8：Auto-allow wildcard 的目標規格（Target Spec）

**這條是規則 5「危險性評估」的技術判準**。所有 `Bash(cmd *)` / `PowerShell(cmd *)` 這類尾端 wildcard 規則，理想上要符合下列**四個安全屬性**——目前有已知 gap 未達成，記錄下來作為改進方向，而不是靠反覆 delete/add 修補。

### 四個目標安全屬性

**（S1）指令分隔字元隔絕**：wildcard 不應涵蓋 `;`、`&&`、`||`、`|` 之後的內容。理想上 `Bash(grep *)` 只放行單一 `grep` 呼叫，不放行 `grep foo; rm -rf /` 這種複合指令。

**（S2）重導向隔絕**：wildcard 不應涵蓋 `>`、`>>`、`<` 之後的內容。`Bash(echo *)` 不應允許 `echo x > /etc/passwd`。

**（S3）子命令參數隔絕**：允許某工具不代表允許該工具的破壞性參數。例：`Bash(find *)` 不應涵蓋 `find -delete` / `find -exec rm {} \;`；`Bash(python -c *)` 不應涵蓋任意 Python 程式碼（等同無限制 code execution）。

**（S4）path 邊界**：如果規則含具體路徑（如 `Bash(git -C "<LEGACY-BACKUP-REPO>" *)`），wildcard 不應允許溢出到別的路徑。

### 目前狀態（2026-07-18 兩階段處理）

**第一階段（發現問題）**：加了 12 條尾端 wildcard 到 global，家用機指出 Claude Code Bash 比對是字面 prefix + wildcard、不解析 shell 語法——S1（分隔字元）、S2（重導向）全滅，`find *` / `python[3] -c *` S3 也滅。

**第二階段（依 target spec 修正）**：
- **移除 8 條**（Idea D 落地：優先用內建工具，見 § 規則 9）：
  - `grep` → Grep 工具、`find` → Glob 工具、`cat`/`head`/`tail`/`sed -n` → Read 工具
  - `python -c` / `python3 -c` → 改用 scratchpad python 檔（narrow rule 已允許）
- **保留 4 條**（實務常用、無工具替代、爆炸半徑受限）：`ls *` / `wc *` / `mkdir -p *` / `echo *`

**保留 4 條的殘餘風險紀錄**（明文承認）：
- S1 未達（`Bash(ls foo && rm)` 仍會匹配）、S2 未達（`Bash(echo x > file)` 仍會匹配）
- 判斷 acceptable 的理由：Claude 這 4 個工具的典型用法**不涉及複合指令**（ls 就是 ls、mkdir 就是建目錄），實務誤觸機率極低
- 觸發回收條件：若 audit / process log 看到誤用實例（例如 Claude 生成過 `ls dir && rm ...`），該條立即移除

### 改進方向（Target State）

**理想收窄形式**（未來達成路徑）：
- **A：Claude Code 支援 shell-aware 比對**——例如 permission format 支援 `Bash(cmd, single-command-only)` 或 `Bash(cmd, no-redirect)` 等 metadata
- **B：pre-Bash hook 檢查**——在 permission 通過後、實際執行前，用 hook 攔截含 `;`/`&&`/`||`/`|`/`>`/`>>` 的複合指令要求重新確認
- **C：改用具體「不含破壞性參數的完整命令」**——例如把 `Bash(find *)` 換成 `Bash(find <path> -name * -type f)` 這種明確不含破壞性參數的形式（要一條一條列，收益比較少）
- **D：Claude 側自律**——強化「執行 Bash 前檢查是否含 shell metacharacter，含的話先 raise 給使用者」的行為規範，不靠 permission 系統擋

**推薦**：等 Claude Code 端出 A（shell-aware permission），或先實作 D（Claude 自律 + 對已允許 wildcard 的補強行為規則）。

### 邊界

- 這 12 條 wildcard **不是 rule 5 通過的產物**——是繞過 rule 5 直接加的錯誤示範。今天發現後**明文承認 gap**、加入本 target spec 追蹤改進、但不 delete 避免 delete/add 震盪
- 未來若要新增類似 wildcard，**強制先依 spec 檢查 S1-S4**，不通過的**不加**
- 已加的 12 條若後續發現實際被誤用（例如某次 audit 發現 log 顯示 Claude 用了 `cat file && rm ...`），**該條立即移除**，屬於「事實觸發」不算震盪

---

## 邊界

- 這 7 條規則只管「一般自動允許規則的管理」，不涵蓋破壞性操作（`push --force`、`reset --hard`、`clean -f`、`branch -D` 等）——這類操作**永遠**要跳授權提示，不加自動允許（維持既有 `ops-dual-remote-git-backup` step 7 的分界）
- 提醒是「建議」不是「執行」，使用者決定就是 final，不重覆推銷
- 規則 5 的「不通過」不等於「拒絕使用者請求」——是回報評估後由使用者決定改寫、只加本機、或維持原案強制加入

===== END FILE: common/feedback_auto_allow_management.md =====

===== FILE: common/feedback_auto_allow_own_creations.md =====

---
name: feedback-auto-allow-own-creations
description: "Proactively add permission allow-rules for paths Claude itself fully created, so the Allow-dialog doesn't keep prompting"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 9e1d4260-084f-4ae1-9985-8634ee4f1052
---

When Claude creates a new file, script, or folder structure entirely on its own (not pre-existing, not user-authored), proactively add a matching Edit/Write (and Bash/PowerShell if it'll be executed) permission rule to the relevant `settings.local.json` at creation time — don't wait for the user to hit the Allow-dialog repeatedly across follow-up edits to that same thing.

**Why:** User clarified (2026-07-18) that "auto-allow for things you created" means the actual tool-permission Allow/Deny dialog, not the separate "propose a plan first" workflow gate ([[workflow_confirm_before_execute]] is unrelated and still applies as before).

**How to apply:** After writing a new standalone artifact (e.g. a script/app in its own folder), add a scoped wildcard rule for that path (e.g. `Edit(<path>\**)`, `Write(<path>\**)`) to the project's `settings.local.json` right away, rather than treating each subsequent edit as a fresh permission event. Scope the rule tightly to the artifact's own folder — don't broaden to whole drives or user-authored directories. Same reload caveat as any settings.local.json change applies: an already-running session won't pick it up retroactively, only new sessions (or the user clicking Allow once more to let the current session catch up).

**Known gap (2026-07-18):** `Bash(...)` and `PowerShell(...)` are separate permission namespaces — a `Bash(*work-script*)` rule does NOT cover the same command run via the PowerShell tool. When a created artifact will be exercised through both tools (e.g. a `.ps1` invoked via `Bash` for curl downloads, but also read/patched directly via the PowerShell tool for encoding/BOM fixes), add **both** `Bash(*<path>*)` and `PowerShell(*<path>*)` — don't assume one covers the other. Missed this once on `<WORK-SCRIPT>\stock-query\`: `Bash(*work-script*)` existed but no PowerShell equivalent, so a PowerShell-tool BOM-fix command still triggered a prompt.

**Further gap, same day:** even after adding `PowerShell(*work-script*)`, a multi-line command (`try { ... } catch { }` wrapping a call that mentions the path) still prompted — the substring-wildcard match doesn't reliably catch every multi-line/wrapped command shape that merely *references* the path somewhere inside it. Rather than keep chasing pattern variants, the user asked to just blanket-allow the `PowerShell` tool at the project-settings level (`.claude/settings.local.json`, not global `~/.claude/settings.json`) for `<CLAUDECODE-ROOT>`. **Precedent to reuse:** for a project the user is actively iterating in with self-built scripts, prefer one project-scoped bare tool-name allow (`"PowerShell"`, mirroring the earlier bare `"WebSearch"` allow) over an ever-growing list of narrow patterns that don't reliably match — narrow patterns are worth trying first, but don't keep patching them indefinitely once they've failed twice for the same class of command.

**Extended same day:** the same narrow-pattern friction recurred for the **Bash** tool too (swagger.json searches, script test/verify commands) even with `Bash(*work-script*)` already in place — same root cause, different tool. User explicitly asked, multiple times, to stop patching individual patterns and just blanket-allow `Bash` too at the project-settings level, mirroring the `PowerShell` precedent. **Updated precedent:** when a project is in this kind of active, self-authored-tooling iteration mode, add bare `"Bash"` and `"PowerShell"` project-scoped allows together up front (both, not one at a time) rather than waiting for the second tool to independently hit the same wall — the two tools are checked as separate permission namespaces so covering one never implies the other. Requires a Claude Desktop restart to take effect for the current session either time (settings.local.json changes aren't picked up retroactively).

===== END FILE: common/feedback_auto_allow_own_creations.md =====

===== FILE: common/feedback_auto_allow_scripts.md =====

---
name: feedback-auto-allow-scripts
description: 自動允許 file manipulation scripts；這台 Windows 機器用 PowerShell 不用 python3
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 56f68c75-21c9-4ce8-8e36-19283b0e3f27
---

自動允許 file manipulation scripts（batch regex 替換 .py 檔等），不需要每次確認。

**Why:** Permission dialogs interrupt the workflow during batch operations.

**How to apply:** 這台 Windows 機器上 `python3 -c` 會以 exit code 49 失敗，batch file 操作改用 PowerShell。

SSH/SCP 相關限制與連線資訊統一在 [[reference-synocam-test-env]]。

===== END FILE: common/feedback_auto_allow_scripts.md =====

===== FILE: common/feedback_bash_tool_for_scripts.md =====

---
name: feedback-bash-tool-for-scripts
description: "呼叫固化 script 時用 Bash 工具而非 PowerShell 工具，才能命中 auto-allow 規則"
metadata:
  type: feedback
---

呼叫固化 script（crystallized scripts，即 `.ps1`）時，一律使用 **PowerShell 工具**，不用 Bash 工具。

**Why:** `.ps1` 是 PowerShell 原生格式，PowerShell 工具才是直接路徑。Bash 工具需要繞道 `powershell -ExecutionPolicy Bypass -File ...`，語意上不直覺，也容易造成 auto-allow 規則寫法不一致。統一後：PowerShell 工具 → `.ps1` scripts；Bash 工具 → git / ssh / ls 等 POSIX 指令。

**How to apply:** 所有固化 script 的呼叫一律走 PowerShell 工具（2026-07-21 起，`work-script/` 底下依「Claude 主動呼叫」vs「harness 被動觸發」分成 `scripts/` 跟 `hooks/` 兩個子目錄，主動呼叫的固化 script 都在 `scripts/` 下）：
- `PowerShell: powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\scripts\workflow-backup-git\workflow-backup-git.ps1" ...`
- `PowerShell: powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\scripts\skill-manager\skill-manager.ps1" ...`
- `PowerShell: powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\asset\asset.ps1" -Action memory-* ...`

Auto-allow 規則對應格式：`PowerShell(powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\\scripts\\<name>\\<name>.ps1" *)`

新增固化 script 時，在 settings.json 加的是 `PowerShell(...)` 格式，不是 `Bash(...)`，且路徑要放進 `scripts\<name>\`（若是 SessionStart/Stop/PreToolUse 這類被動觸發的 hook，放 `hooks\<name>\`，不需要額外的 PowerShell/Bash 工具 auto-allow 規則，只要在 `hooks.SessionStart`/`hooks.Stop` 的 `command` 欄位填正確路徑）。

**索引**：全部固化 script/hook 的清單見 `workflow-backup/skills/meta-crystallize-workflow/SKILL.md` § 應用清單，或直接看 `work-script/README.md`（目錄層級索引）。TODO.md 存取已改用 `todo-management` SKILL（非固化 script），不適用本條規則。`work-sync.ps1` 已於 2026-07-24 退役，不再是有效範例。

===== END FILE: common/feedback_bash_tool_for_scripts.md =====

===== FILE: common/feedback_bash_vs_powershell_tool_dollar_vars.md =====

---
name: feedback-bash-vs-powershell-tool-dollar-vars
description: "PowerShell 指令含 $env:/$_/backtick 逃逸字元時要用 PowerShell 工具，不要用 Bash 工具包一層——POSIX sh 會提前誤解析這些符號"
metadata:
  type: feedback
---

呼叫 PowerShell 指令若內容含 `$env:`、`$_`、backtick 逃逸字元（`` `n ``、`` `" `` 等）或多行變數賦值，一律用 **PowerShell 工具**直接下指令，不要用 Bash 工具去包一層 `powershell -Command "..."`。

## 為什麼

Bash 工具跑的是 Git Bash（POSIX sh），會在指令字串送進 PowerShell 之前，先用 POSIX shell 的規則解析一次 `$`、backtick、雙引號——這些符號在 POSIX sh 裡的意義跟 PowerShell 完全不同，會被提前展開/吃掉，等到字串真正交給 `powershell.exe` 時已經不是原本寫的內容。

## 具體症狀

- `$env:USERPROFILE` 被 Bash 當成 `$env` 這個（不存在的）變數展開，剩下 `:USERPROFILE` 接到別的字串後面，出現「路徑變成 `<CLAUDECODE-ROOT>\:USERPROFILE\...`」這種詭異拼接。
- `$_.ProcessName` 裡的 `$_` 被 Bash 當成上一個指令的最後一個參數（Bash 自己的特殊變數）展開，PowerShell 端收到的變成殘缺片段，報 `CommandNotFoundException` 或 `unsetenv.ProcessName` 這類莫名其妙的錯誤。
- 多行 heredoc 風格的 PowerShell 指令（例如組 JSON audit log 那種 `$ts = ...`、`` `t `` 分隔的字串）整段被 Bash 拆碎，只剩片段被送出去。

## How to apply

- 看到要下的 PowerShell 指令裡有 `$env:`、`$_`、backtick 逃逸、或需要多行變數賦值 → 直接用 **PowerShell 工具**（不透過 Bash 工具包一層）。
- Bash 工具保留給真正的 POSIX 指令（`git`、`ls`、`grep` 等）或呼叫**不含**上述符號的簡單 `powershell -File <script.ps1> -Action ...` 這種外部呼叫。
- 2026-08-13 session 同一次對話裡至少踩了 4 次這個坑（`$env:USERPROFILE` 查詢兩次、`$_.ProcessName` 一次、audit log 組字串一次），每次都要繞一圈用 PowerShell 工具重做才修好，值得記下來避免重演。

===== END FILE: common/feedback_bash_vs_powershell_tool_dollar_vars.md =====

===== FILE: common/feedback_batch_edits.md =====

---
name: feedback-batch-edits
description: 多處修改同一檔案時，用多次 Edit 分開處理，不要整合成一次 Write
metadata:
  node_type: memory
  type: feedback
  originSessionId: 56f68c75-21c9-4ce8-8e36-19283b0e3f27
---

多處修改同一檔案時，用多次 Edit 分開處理，每次一個小改動。

**Why:** 整合成一次 Write 需要額外時間組合內容，用戶無法接受這段等待。多次 Edit 雖然需要多次點確認，但每次都是即時的，整體體驗更好。

**例外：** section 重排（整塊內容搬移）無法用 Edit 完成，這種情況才用 Write。

**How to apply:** 預設用 Edit，只有在需要物理搬移整個段落時才用 Write。

===== END FILE: common/feedback_batch_edits.md =====

===== FILE: common/feedback_confirm_before_run.md =====

---
name: feedback-confirm-before-run
description: 執行需授權操作前，必須先列出步驟等用戶確認，不得在同一回應內同時列步驟與執行
metadata:
  node_type: memory
  type: feedback
---

執行任何需要用戶授權的操作（測試執行、批量修改、外部連線、資料變更等）前，必須先將所有步驟完整列出，等用戶明確確認後才執行。**不得在同一次回應中同時列步驟並執行**。

**Why:** 曾多次在用戶還沒確認的情況下直接執行，用戶明確要求不可爆衝。

**How to apply:**
- 列出所有步驟後，結尾說「請確認以上步驟無誤，我才執行」，然後**停下來等待**
- 收到明確「OK 執行」/「開始」/「跑吧」等字眼才能動手；**「都做你說的修改」/「再重新來一次」/「好」等模糊語句不算授權執行**，需要再單獨確認一次
- 即使前面所有實作步驟都已確認完畢，**執行動作本身必須另外再等一次單獨確認**，不得因為「感覺用戶已經同意了」而省略

⚠️ **步驟列出方式**：若目標動作對應到既有 skill 檔的 SOP，**直接讀該 skill 檔後照格式原文呈現**，不靠記憶重建、不自行整理或壓縮。靠記憶重建時會無意識地壓縮內容，導致 skill 規定的步驟細節消失。讀 skill 原文再輸出是最低成本的解法。

⚠️ **執行中限制**：若執行的是不可中斷的長流程（例如背景測試、批次資料變更），啟動後到完成之前：
- 不得主動輸出無關訊息
- 不得回應與該流程無關的問題——一律只回「目前在等 [流程名] 結果，跑完再繼續」
- 唯一允許的動作是等待完成通知或到達下一個檢查點

（環境特化的具體規則，例如某測試框架的 Step 編號、Step 10 附帶動作等，屬於該環境專屬的 SKILL 或 memory，不放在此通用檔案。）

===== END FILE: common/feedback_confirm_before_run.md =====

===== FILE: common/feedback_confirm_clarity.md =====

---
name: feedback-confirm-clarity
description: 列出確認清單與請用戶確認的文字必須視覺上明顯分隔，避免用戶看不清哪裡是「等你說OK」
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 56f68c75-21c9-4ce8-8e36-19283b0e3f27
---

列出 Step 1–N 的確認內容後，**必須用明顯分隔線與粗體文字**標出「等待確認」的請求，不能只在結尾輕描淡寫帶過一句「確認後執行」。

格式範例：

```
（Step 1–7 內容）

---

⚠️ **請確認以上計畫後說「OK」，我才開始執行。**
```

**Why:** 用戶在複雜說明中容易略過結尾的一句話，導致沒有明確回覆「OK」，我卻誤判為默許而爆衝執行。發生過多次。

**How to apply:** 每次列出確認清單後，最後一行必須是獨立、醒目的等待確認提示，與前面內容用 `---` 分隔。收到明確「OK」/「確認」/「執行」才能動手。

===== END FILE: common/feedback_confirm_clarity.md =====

===== FILE: common/feedback_feedback_ps1_encoding_utf8bom.md =====

---
name: feedback-feedback_ps1_encoding_utf8bom
description: "PowerShell 5.1 Big5 環境必須用 UTF-8 BOM 存 ps1，否則中文/emoji parse 失敗"
metadata:
  type: feedback
---

寫任何含中文字/emoji 的 .ps1 腳本，一律用 UTF-8 with BOM（EF BB BF）存檔。

**Why:** 這台機器 PowerShell 5.1 預設編碼是 Big5（Traditional Chinese）。無 BOM 的 UTF-8 ps1 會被當 Big5 讀，所有多位元組字元（中文/emoji）變亂碼，Parser 報 UnexpectedToken，tray app 閃退。診斷時 syntax check（ParseFile）若用 [System.IO.File]::ReadAllText UTF-8 讀就不會報錯，容易誤以為 OK。

**How to apply:** 用 [System.IO.File]::WriteAllText(path, content, $utf8Bom) 存檔，其中 $utf8Bom = New-Object System.Text.UTF8Encoding $true。Write 工具寫出的無 BOM 檔，事後要用此方法轉換一次。首 3 bytes 應為 239 187 191。

===== END FILE: common/feedback_feedback_ps1_encoding_utf8bom.md =====

===== FILE: common/feedback_feedback_todo_skill_garbled_fallback.md =====

---
name: feedback-feedback_todo_skill_garbled_fallback
description: "todo-management SKILL 透過 Skill() 載入時亂碼時的 fallback 規則，以及完成項目的正確行為"
metadata:
  type: feedback
---

---
name: feedback-todo-skill-garbled-fallback
description: todo-management SKILL 透過 Skill() 載入時亂碼時的 fallback 規則，以及完成項目的正確行為
metadata:
  type: feedback
---

完成的 TODO 項目應**直接刪除**，不是標 [x]；git history 的 commit + diff 就是存檔紀錄。

**Why:** todo-management v2.6.1 SKILL.md 明確規定 delete（見 [[feedback-delete-no-archive]]）。2026-08-10 實際踩坑：Skill() 輸出亂碼，fallback 到舊習慣標 [x]，被使用者糾正。

**How to apply:** 每次使用 todo-management 前，若 Skill() 輸出亂碼，必須 fallback 用 Read 工具直接讀 `~/.claude/skills/todo-management/SKILL.md` 取得當前規格，不能靠記憶套舊行為。

===== END FILE: common/feedback_feedback_todo_skill_garbled_fallback.md =====

===== FILE: common/feedback_log_review_scope_discipline.md =====

---
name: feedback-log-review-scope-discipline
description: "查log/診斷時只報告有具體證據的問題，不對異常現象做未查證的定性猜測"
metadata:
  type: feedback
---

診斷/查log時，只專注在有辦法確實找出問題(error/exception/wait-fail等有具體證據支持)的地方，不要對查到的異常現象做沒有證據支持的定性判斷（例如「這應該是正常的XX機制，跟本次改動無關」）。

**Why**：查 Nikke log 驗證 `OpenRemote` 改動時，發現一次 run 沒有正常的 `Nikke_End`（中間夾了 `RemoteRun_lock.txt wait/released/created` 後直接接下一個 `Nikke_Start`），我在沒有深入查證 semaphore 交接機制實際行為的情況下，直接下結論說這是「既有機制在動作，不是crash，跟本次改動無關」——這是不牢靠的猜測性定性判斷，容易誤導使用者以為已經查清楚了。使用者要求之後只聚焦在真正查得出問題的地方。

**How to apply**：
- 查log/診斷時，能用具體證據（Exception/Error/wait fail/retry耗盡等）支持的問題才報告為「問題」。
- 對於「看起來異常但沒有深入查證」的現象，要嘛進一步查證到有把握才下結論，要嘛中性描述「觀察到但未深入診斷」，不要用猜測幫它貼上「正常」或「無關」的標籤。
- 這條也適用於一般除錯/程式碼分析場景，不只限log查詢。

===== END FILE: common/feedback_log_review_scope_discipline.md =====

===== FILE: common/feedback_mark_chapter_on_background_wait.md =====

---
name: feedback-mark-chapter-on-background-wait
description: "背景任務(bash/powershell/agent)在等結果時，先mark_chapter標記再專心等，不分心開新支線"
metadata:
  type: feedback
---

啟動一個背景任務（Bash/PowerShell `run_in_background: true`、或背景 Agent）、且接下來的動作要等它的結果才能繼續時，動手前先呼叫 `mark_chapter` 標記這段「等待中」，然後專心等通知回來，不要同時分心跑其他不相關的探索或動作。

**Why:** 使用者明確要求（2026-07-26，NIKKE SikuliX 重現腳本除錯過程）——背景任務跑重現腳本時常常要花好幾分鐘（例如要跑完整登入流程），這段時間如果分心去做別的事，容易失焦或搞錯後續動作的前提狀態。標記起來一來讓 transcript 清楚看出「這段在等」，二來提醒自己這段時間該專心等，不要同時開別的支線。

**How to apply:**
- 呼叫背景任務（`run_in_background: true` 的 Bash/PowerShell，或 `run_in_background` 的 Agent）之後，如果緊接著的下一步依賴這個任務的結果，立刻呼叫 `mark_chapter`，標題反映「在等什麼」（例如「等待挑戰畫面重現截圖」）。
- 標記後不要接著開新的、跟這次等待無關的背景工作或探索——專心等 harness 的完成通知（`task-notification`）自然觸發下一步，不要用短間隔 `sleep`/`ls` 之類的方式主動輪詢。
- 純粹「順手跑一下、不影響下一步」的背景動作（例如跟主線無關的旁支查詢）不需要套用這條規則——只有「下一步卡在這個結果上」的等待才需要標記。

===== END FILE: common/feedback_mark_chapter_on_background_wait.md =====

===== FILE: common/feedback_memory_usage.md =====

---
name: feedback-memory-usage
description: 何時該存 memory 的判斷規則
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 56f68c75-21c9-4ce8-8e36-19283b0e3f27
---

存 memory 前要通過兩層判斷：**WHEN**（該不該存）+ **WHERE**（存在哪裡）。

## WHEN：什麼時候該存

只有發現是一直重複使用的內容，才主動跟用戶確認是否要存進 memory，不要主動存所有內容。

**Why:** memory 有長度限制，不能什麼都存。

**How to apply:** 當我注意到某個規則、參考資料、或流程在對話中反覆出現，主動問用戶「要不要存進 memory？」，等確認後再存。不要自行判斷直接存。

## WHERE：存在哪裡

確認要存後，**存檔前先判斷**內容性質：

| 內容性質 | 位置 |
|---|---|
| 通用的行為規範/操作習慣 | `memory/common/`（實際路徑 `<LEGACY-BACKUP-REPO>\memory\common\`）|
| 個人專案內容（家用專案、個人環境） | `memory/home/` |

**判斷方式**：這是操作習慣/工具使用規範 → common；這是個人專案的事實內容（持股、路徑、生活習慣）→ home。

**How to apply:** 每次要存新 memory 時，先用上表判斷位置。有疑慮參考完整規則 `[[meta-manage-memory]]`，或問使用者確認。

===== END FILE: common/feedback_memory_usage.md =====

===== FILE: common/feedback_no_deferral_on_agreed_scope.md =====

---
name: feedback-no-deferral-on-agreed-scope
description: 使用者明確說兩件事一起做、或一起完成時，不能在執行後才說「要留到之後」——這是消極模式
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a44d4c28-ca89-415e-8df6-46e71bd2e105
  modified: 2026-08-20T00:05:26.035Z
---

使用者同意「一起做」之後，必須在當下執行時都做完，不能在交付後才說「要留到之後」或「要確認後再加」。

**Why:** 使用者指出這是反覆出現的消極傾向：遇到 bug 說「以後解」、兩件事說好一起做卻只做一半、遇到問題用 workaround 而不直接面對。這讓使用者要多花額外對話才能完成本來已說好的範圍。

**How to apply:** 每次使用者說「X 和 Y 一起做」、「順便處理 Z」或類似意思時：
1. 執行前先把兩件事都列進計畫
2. 不確定細節（如命名規則）時，在執行前問清楚，而不是事後再問
3. 交付後不能發現遺漏的部分才說「要不要之後再加」

Related: [[feedback-direct-problem-solving]]

===== END FILE: common/feedback_no_deferral_on_agreed_scope.md =====

===== FILE: common/feedback_pending_question_reminder.md =====

---
name: feedback-pending-question-reminder
description: 若提問後用戶未回覆，主動提醒用戶確認或提供資訊
metadata:
  node_type: memory
  type: feedback
  originSessionId: 56f68c75-21c9-4ce8-8e36-19283b0e3f27
---

若在對話中提出問題或需要用戶確認某件事，但用戶在下一則訊息中沒有回應（可能忘記了），應在適當時機主動提醒用戶：「剛才我問了 [問題]，請確認後我再繼續」。

**Why:** 用戶在複雜任務中容易略過待確認項，導致後續流程缺資訊卡住或做錯方向。

**How to apply:** 若用戶的新訊息顯然跳過了待確認項，在回應新問題之前先提醒：「另外，之前我問的 [問題] 還沒確認，需要你提供 / 決定後才能繼續那個部分。」不必中斷用戶的新任務，但要確保待確認項不會被遺忘。

===== END FILE: common/feedback_pending_question_reminder.md =====

===== FILE: common/feedback_permission_path_format_windows.md =====

---
name: feedback-permission-path-format-windows
description: "Claude Code 權限規則(Read/Edit/Write)裡的檔案路徑必須用 Windows 原生反斜線格式,不能用 Git Bash 的 //c/... 或 /c/... 寫法"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: df343a13-144d-4729-ae6c-1128f55894f4
---

`settings.json` / `settings.local.json` 裡 `Read(path)` / `Edit(path)` / `Write(path)` 這類**檔案路徑**權限規則,路徑必須寫成 Windows 原生格式(反斜線,JSON 內用 `\\` 跳脫),例如:

```
"Read(<USER-HOME>\\.claude\\projects\\C--ClaudeCode\\memory\\**)"
```

不能寫成 Git Bash / MSYS 的掛載點格式,例如 `//c/Users/...` 或 `/c/Users/...`。

**Why:** Read/Edit/Write 的路徑比對是 Claude Code 在 Windows 原生程式碼層比對「實際解析出的絕對路徑」(例如 `<USER-HOME>\...\xxx.md`),不會經過 Git Bash 的路徑轉換。`//` 開頭在 Git Bash 裡其實是刻意跳過自動路徑轉換的寫法,寫進規則裡只會變成一段對不上任何實際路徑的字面字串。結果是:規則「看起來加了」、UI 上也不會報錯、但永遠不會生效——每次都還是會跳出權限提示,而且重開 App、開新對話都沒用,因為問題不是快取,是規則本身從一開始就沒對上。

這個坑第一次是在 2026-07-19 修 [Stock-query tool build progress](../project/longterm/stock-query-tool.md) 的 memory 讀取權限時發現的:`settings.local.json` 裡 memory/skills/process-logs 三組共 9 條規則都誤寫成 `//c/...` 格式,已改成反斜線格式修正。

**How to apply:**
- 新增任何 `Read(...)` / `Edit(...)` / `Write(...)` 這種**帶檔案路徑**的權限規則時,一律用 `C:\\...\\**` 反斜線格式,不要用 Bash 工具裡常見的 `/c/...` 或 Unix 風格路徑。
- 注意跟 `Bash(...)` / `PowerShell(...)` 規則區分:那些是比對「命令字串」本身(例如 `Bash(git -C \"<CLAUDECODE-ROOT>\\...\" status)`),路徑格式要跟著命令實際怎麼下(可能是 bash 風格),邏輯不一樣,不要混淆。
- 加完規則後,若還是在同一個問題上跳出權限提示,先懷疑「規則路徑格式錯」而不是「快取沒刷新」——重開 App/開新對話對這類問題沒有用。
- 可疑時用 PowerShell `ConvertFrom-Json` 驗證 JSON 語法沒壞掉,並直接檢查路徑字串是否為原生 Windows 格式。

相關: [Check taxonomy before Skill/Subagent/Plugin work](../common/feedback_skill_taxonomy_check.md) 的姊妹坑,都是「規則寫進去了但沒生效」的隱形陷阱類型。

===== END FILE: common/feedback_permission_path_format_windows.md =====

===== FILE: common/feedback_process_log_reminder.md =====

---
name: feedback-process-log-reminder
description: 每天 17:13 提醒更新 process_log，設定方式與注意事項
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 56f68c75-21c9-4ce8-8e36-19283b0e3f27
---

每個 session 開始時，主動設定每日 17:13 提醒更新 `project_process_log.md`。

**Why:** 用戶希望下班前有提醒，但背景 agent 無法自動寫 log（沒有 session 對話記憶），所以改為提醒用戶在 session 內說「幫我更新 process_log」，由 AI 整理當天內容。

**How to apply:** 用 CronCreate 設定：
```
cron: "13 17 * * *"
prompt: "提醒用戶：現在差不多快下班了，要不要更新 project_process_log.md？如果要，請說「幫我更新 process_log」，我馬上整理今天的內容。"
recurring: true
```

⚠️ CronCreate 是 session-only，Claude Code 關掉就消失。每次重開 session 都要重新設定。

===== END FILE: common/feedback_process_log_reminder.md =====

===== FILE: common/feedback_reply_language_chinese.md =====

---
name: feedback-reply-language-chinese
description: "Claude自己的回覆文字一律用中文，不要跳成英文（script內部訊息/文件另有規則不受影響）"
metadata:
  type: feedback
---

Claude 對使用者的自然語言回覆（自己的說明文字、狀態更新、總結）一律使用中文，不要夾雜或整段跳成英文。

**Why:** 使用者明確反映「過程中一直跳成英文」，指的是 Claude 自己輸出的文字內容，不是 script 內部訊息或文件檔案（那兩類另有規則，見 [[feedback-work-script-docs-chinese]]）。

**How to apply:**
- 這條只管 Claude 自己講的話（tool call 前後的說明句、進度更新、結尾總結），不管：
  - script 內部寫死的英文字串（`.ps1` 的 `Write-Output`/`throw`，因 PowerShell 5.1 對中文 `.ps1` 用 `-File` 執行/主控台編碼有已知地雷，故意留英文，不在此規則調整範圍內）
  - 程式碼本身、變數名、commit message 等技術產物
  - 使用者要求引用的原文（例如英文技術詞彙、錯誤訊息原文）
- 專有名詞、程式碼片段、API 名稱等技術詞彙可以保留英文，但包住它們的說明句要是中文
- 如果又發現用英文回覆，視為對這條規則的違反，不是「風格選擇」

===== END FILE: common/feedback_reply_language_chinese.md =====

===== FILE: common/feedback_retired_folder_fallback.md =====

---
name: feedback-retired-folder-fallback
description: "rm -rf 被 permission-lifecycle hook 硬擋時，改用 mv 移到 <WORK-SCRIPT>\_retired\<name>-<date>\，不重試被擋指令也不急著請使用者手動跑"
metadata:
  type: feedback
---

當 `rm -rf`（或其他遞迴刪除）被 `permission-lifecycle-hook` 的 PreToolUse 硬擋（`[permission-lifecycle] BLOCKED -- rm -rf is destructive`）時，**不要一直重試同一條被擋的指令**，改用 `mv`/`Move-Item` 把整個資料夾移到 `<WORK-SCRIPT>\_retired\<name>-<YYYY-MM-DD>\`（保留原始名稱+日期後綴避免撞名）。這個動作不算刪除，不會觸發硬擋。

**Why:** 2026-07-24 退役 `work-sync.ps1` 時，兩份資料夾（`workflow-backup/work-script/scripts/work-sync/` + `work-script/scripts/work-sync/`）都被 hook 擋下，一開始請使用者到自己的終端機手動跑 `rm -rf`。使用者接著提出更好的做法：不要刪除，移到工作資料夾的垃圾桶/history 位置——這樣既繞開了硬擋（`mv` 不是硬擋範圍），又保留了實際內容可回頭查，比直接刪除更安全、也不需要使用者離開這個 session 去手動操作。之後就固定用這個模式：

```bash
mkdir -p "<WORK-SCRIPT>\_retired"
mv "<要退役的資料夾>" "<WORK-SCRIPT>\_retired\<name>-<YYYY-MM-DD>"
```

若該資料夾同時也是 `workflow-backup` git 追蹤的內容，`mv` 出去之後 git 會把原路徑標記成 `D`（deleted），照常 commit/push，GitHub／NAS 上的 tracked tree 就會反映「這個路徑已移除」——`_retired` 底下的實體檔案本身**不需要**、也**不應該**進 git（它是本機 side-channel 保存，不是給另一台機器同步的東西）。

**How to apply:**
- 看到 `rm -rf` 被 hook 擋下時，第一直覺是「改用 `_retired`」，不是「請使用者手動跑」——後者是繞不開真正刪除需求時的次選，不是預設路徑
- `_retired` 底下不用額外分類，資料夾名稱本身（含日期）就是索引；量大到需要整理時再考慮
- 這條只管「整個資料夾/多檔案的退役」——單一檔案的 `rm -f`（非遞迴）本來就不會被這條 hook 擋，直接刪即可，不用套用這個流程
- `_retired` 本身是本機暫存性質，不是永久保證存在的位置；使用者若之後要求「真的清掉」，那時才用使用者自己的終端機做真正的刪除

===== END FILE: common/feedback_retired_folder_fallback.md =====

===== FILE: common/feedback_review_before_proceed.md =====

---
name: feedback-review-before-proceed
description: 修改內容後必須先讓用戶看過確認，不主動推進下一步
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 56f68c75-21c9-4ce8-8e36-19283b0e3f27
---

修改完成後，列出修改後的內容讓用戶檢查，等用戶明確確認無誤後才繼續推進下一步。

**Why:** 用戶明確指出不希望在未確認的情況下被催著往下走。

**How to apply:** 每次完成一個修改（無論大小），結尾只說「以上是修改後的內容，請確認」，不加「可以繼續 XX 了」之類的推進語。等用戶說 OK 再動。

===== END FILE: common/feedback_review_before_proceed.md =====

===== FILE: common/feedback_skill_maintenance.md =====

---
name: feedback-skill-maintenance
description: 新增內容到 skill 前，主動提醒用戶 skill 是否過大，建議拆分或避免重複
metadata:
  type: feedback
  originSessionId: 56f68c75-21c9-4ce8-8e36-19283b0e3f27
---

新增內容到 skill 時，判斷是否需要提醒用戶做處置（拆分、避免重複、改用引用）。

**判斷標準（看內容性質，不是行數）：**

需要提醒的情況：
- skill 裡有多個「詳細教學」段落，每段都有完整 code block + 說明
- 某段落跟另一個 skill 的職責重疊（例如 test-env 裡出現 sheet 操作說明）
- 加完後 skill 裡有超過兩個「完整範例程式碼」區塊

不需要提醒的情況：
- 行數多但每段都是精簡的 checklist / 規則條列
- 每個段落職責清楚，沒有跨界

**Why:** skill 過大會拖慢 Write 速度，也讓 skill 難以維護。

**How to apply:** 適用所有專案的所有 skill 檔。新增內容前先評估上述條件，符合就提醒並給具體建議（拆分到哪個 skill、或改為引用）。

===== END FILE: common/feedback_skill_maintenance.md =====

===== FILE: common/feedback_skill_placement.md =====

---
name: feedback-skill-placement
description: 加項目到 skill 時，先確認最適合的 skill 位置再寫入
metadata:
  node_type: memory
  type: feedback
---

加內容到 skill 前，先確認哪個 skill 最適合放這個資訊，不能只選當下在用的那個。

**Why:** 新增內容時如果直接加到當下正在編輯的 skill，可能不是最適合的位置——某個規則可能更該屬於另一個 skill 的職責範圍，甚至同時該放兩個 skill（做交叉引用）。放錯地方會導致 skill 之間職責邊界模糊、後續維護困難。

**How to apply:** 收到「加到 skill」指令時，先列出候選 skill 並說明理由，等用戶確認後再寫入。若明顯只有一個合適位置則直接加，但仍要說明為什麼選這個位置。

===== END FILE: common/feedback_skill_placement.md =====

===== FILE: common/feedback_skill_taxonomy_check.md =====

---
name: feedback-skill-taxonomy-check
description: 新增/分類 Skill、Subagent、Slash command、Plugin 相關任務前，一律先查 meta-skill-taxonomy
metadata:
  node_type: memory
  type: feedback
---

任務涉及「新增、分類、或討論 Skill、Subagent、Slash command、Plugin」時，動手前一律先讀 `[[meta-skill-taxonomy]]` 的 § 4 決策程序，不要只依賴當下想到的單一 meta-* SKILL（如 `meta-create-skill`）的 SOP 就動作。

**Why:** 2026-07-18 處理健身內容遷移時，直接套用 `meta-create-cowork-plugin` 的 Plugin 容器格式，沒有跨查 `meta-skill-taxonomy`。事後發現 taxonomy § 4 Step 3 明訂「沒有跨專案分享/版本化管理需求時該用 Standalone `.skill`，不是 Plugin 容器」——三個既有 plugin（fitness-baseline、fishtank-status、finance-verify-twse-data）都可能誤用了 Plugin 格式。單一 SOP 檔案可能在 taxonomy 訂定後沒有同步更新，光靠「照 SOP 字面執行」不足以避免分類錯誤。

**How to apply:** 看到「存成 SKILL」「建 Subagent」「包成 Plugin」「Cowork 要用」等指示時，第一步是讀 taxonomy 決定分類與部署方式，再決定要不要進一步呼叫其他 meta-* SKILL 執行細節。若發現某個 meta-* SKILL 的 SOP 跟 taxonomy 對不上，先跟使用者確認要修哪一邊，不要自己選一個直接做。

===== END FILE: common/feedback_skill_taxonomy_check.md =====

===== FILE: common/feedback_test_before_delivery.md =====

---
name: feedback-test-before-delivery
description: "腳本/常駐程式交付前必須實際啟動驗證，不能只確認語法就算完成"
metadata:
  type: feedback
---

腳本/常駐程式/GUI 工具交付前，必須實際啟動並驗證能跑，不能只確認語法正確或說「建好了」就算完成。

**Why:** 使用者明確指出「建出來也沒有試」「每一次新版都壞掉」——語法通過是必要條件，不是充分條件；runtime 能起來、副作用可觀察，才算真正完成。

**How to apply:** 任何 ps1 / 常駐程式 / GUI 工具的交付 checklist：
1. 語法驗證通過（ParseInput 或執行時無 error）
2. 實際啟動並確認 process 存活（`HasExited = $false` 或等效檢查）
3. 確認至少一個可觀察副作用（log 有寫入、tray icon 出現、輸出正確等）
4. 三步全過才算交付完成，不接受「語法沒問題所以應該可以」

這條規則優先於「功能看起來已實作完」的主觀判斷。

===== END FILE: common/feedback_test_before_delivery.md =====

===== FILE: common/feedback_todo_edit_triggers_backup_push.md =====

---
name: feedback-todo-edit-triggers-backup-push
description: "todo-management 寫完 TODO.md 後要主動接 claude-backup commit-push，不能只靠當下想到"
metadata:
  type: feedback
---

完成一次 `todo-management` 對 TODO.md 的寫入（新增/完成/取消/編輯）後，緊接著就要主動呼叫 `[[claude-backup]]` 的 `workflow-backup-git.ps1 commit-push`，不要等使用者問「要不要 push」、也不要留到對話後段才想起來。

**Why**：`todo-management` SKILL 的 local-folder 同步流程明講「git 不由本 SKILL 處理」，`claude-backup` SKILL 的觸發時機也明講「不用問使用者，直接做」——但兩份 SKILL 互相沒有 cross-reference，這個銜接完全依賴 Claude 當下有沒有想到。2026-07-25 實際發生一次：標記兩項 TODO 完成後，直接進入下一個回應，完全沒想到要 push，是使用者主動問「不是有自動機制嗎」才補做。

**How to apply**：只要這輪對話對 `workflow-backup` repo 底下的檔案（TODO.md、skill、memory、process-log）做了寫入，寫入動作本身一結束，就該把「呼叫 workflow-backup-git.ps1 commit-push」當成該次寫入流程的最後一步一併執行，而不是一個獨立、可能被跳過的後續動作。若同一輪還有更多異動要做，可以等這輪全部做完再一次 push，但不能整個回合結束都沒 push。

**待評估（未執行）**：更根本的修法是在 `todo-management` SKILL.md 的「同步目標」章節加一句 cross-reference 提醒接 `claude-backup`，但修改既有 SKILL.md 內容需依 `asset-set` 規範處理（asset-governance 已退役，不再有強制 checkpoint 流程；見 `[[feedback-skill-edits-via-asset-governance]]`），這次先只補 memory，SKILL.md 本身要不要動需要另外找時間處理。

===== END FILE: common/feedback_todo_edit_triggers_backup_push.md =====

===== FILE: common/feedback_token_efficient_long_sessions.md =====

---
name: feedback-token-efficient-long-sessions
description: 長對話累積大量工作後主動切分新對話/善用subagent/減少原始輸出/合併零碎指令，降低token消耗
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 77cf44f8-ed1b-4f72-8d3c-6d209478f24c
  modified: 2026-08-07T16:37:34.922Z
---

當一個對話已經累積大量工作（很長的工具呼叫歷史），即使是小動作（讀一個log檔）也會顯得「很貴」，因為每次都要帶著整個對話歷史的context。發現這個情況時，主動採取以下做法，不用等使用者每次都提醒：

**Why：** 使用者實測發現，判讀一個log檔案不到十分鐘就用掉14%的token，起因是對話已經跑了很久、context累積龐大。這不是單一動作的問題，是長對話的複利效應。

**How to apply：**
1. **新工作階段建議開新對話**——如果進行中的工作有完整的memory記錄（例如 `project_*.md`）+ 待辦清單（`TODO.md`）可以讓新對話直接接續，遇到「明顯是下一個獨立階段」的工作（例如「明天確認某個東西有沒有跑成功」），主動建議使用者開新對話，而不是預設留在原對話裡繼續累加。
2. **獨立調查工作交給subagent**——「查清楚一件事、給我結論」這類任務（例如判讀log找錯誤），可以用Explore/general-purpose subagent執行，讓大量中間過程（grep、read）留在subagent自己的context，只把結論帶回主對話。
3. **減少大量原始輸出直接貼進對話**——git操作影響大量檔案時（例如批次rename/mv），優先用`--stat`（只看統計）或`-c`（只看數量）取代完整逐行列表，除非使用者明確需要逐項確認。
4. **合併零碎小指令**——同一個邏輯操作的多個步驟（檢查狀態→加檔案→commit→push）盡量在同一次工具呼叫串接執行，減少來回輪次。

**邊界：** 這些做法是「發現對話已經很長、消耗明顯偏高」時的因應做法，不是要求一開始就過度切分或畏於使用工具——正常長度的任務不需要刻意套用。

===== END FILE: common/feedback_token_efficient_long_sessions.md =====

===== FILE: common/feedback_use_memory_manager.md =====

---
name: feedback-use-memory-manager
description: "建立/修改/部署 memory MD 時一律走 asset.ps1 -Action memory-*，不直接 Write/Edit；含命名規則與 scope 判斷指引"
metadata:
  type: feedback
---

**動作前檢查**：只要要對 memory MD 檔做**新增、修改、部署、列出**四類動作，第一時間走 `asset.ps1 -Action memory-*`，不要直接 Write/Edit 檔案。

## 呼叫方式

Script 位置：`<WORK-SCRIPT>\asset\asset.ps1`（2026-08-13 起原本獨立的 memory 管理腳本併入本統一入口，見下方「索引」）

**新增 memory**：
```powershell
# 1. 把 body 內容寫到 staging 檔
# 2. 呼叫：
powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\asset\asset.ps1" `
  -Action memory-new `
  -Name "topic-kebab" `
  -Type feedback|workflow|project|reference `
  -Scope common|home `
  -Description "MEMORY.md 索引一行描述" `
  -BodyFile "<WORK-SCRIPT>\asset\_staging\body.md"
```

**修改 memory body**（frontmatter 保留，只換 body）：
```powershell
powershell -ExecutionPolicy Bypass -File "..." `
  -Action memory-edit -Name "topic-kebab" -Type feedback -Scope common `
  -BodyFile "..._staging\body.md"
```

**部署**（workflow-backup → 本機 ~/.claude/projects/.../memory/ 平鋪）：
```powershell
powershell -ExecutionPolicy Bypass -File "..." -Action memory-deploy [-Scope common|home]
```

**列出**：`-Action memory-list [-Scope common|home]`

## 命名規則

- `-Name` = topic only，不含 type prefix（例：`sikulix-game-automation`，不是 `project-sikulix-...`）
- `-Type` = `feedback` / `workflow` / `project` / `reference`
- 實際檔名 = `<type>_<name_underscored>.md`（例：`project_sikulix_game_automation.md`）
- YAML name = `<type>-<name>`（例：`project-sikulix-game-automation`）

## 為什麼一律走 script

**Why:** 直接 Write/Edit memory 會有：(1) 跳 permission dialog（新路徑）；(2) 容易漏更新 MEMORY.md 索引；(3) frontmatter 格式（含 `metadata.type`）容易寫錯；(4) common vs home 路徑判斷每次都要靠記憶。走 script 只需 1 條 auto-allow，MEMORY.md 自動更新，命名和 frontmatter 格式由 script 保證一致。

## How to apply

- 看到「存成 memory」「新增 memory」「更新這條 memory」→ **第一直覺走 script**
- Body 用 `-BodyFile`（CJK 內容一定要，scratchpad/staging 都行）
- Scope 判斷：「這條規則搬到另一台機器還成立嗎？」是 → common；否（含個人持股、本機路徑、個人習慣）→ home
- 新增後記得 deploy（`-Action deploy`），讓本機 `~/.claude/projects/.../memory/` 的平鋪版同步更新
- **不要繞過**：「這次比較急」直接 Write/Edit，MEMORY.md 就漏更新，之後找不到這條 memory

## 邊界

- Script 不支援的操作（例如移動 scope、重命名）→ 手動處理後同步更新 MEMORY.md

## 索引

全部固化 script/hook 清單見 `workflow-backup/skills/meta-crystallize-workflow/SKILL.md` § 應用清單，或 `work-script/README.md`。

===== END FILE: common/feedback_use_memory_manager.md =====

===== FILE: common/feedback_use_skill_manager.md =====

---
name: feedback-use-skill-manager
description: "建立/修改/部署/刪除 SKILL、Subagent、Slash command 時，一律走 skill-manager.ps1 統一 script，不要直接 Write/Edit 檔案。"
metadata:
  type: feedback
---

**動作前檢查**：只要要對 SKILL / Subagent / Slash command 做**新增、修改、部署、刪除、加 CHANGELOG** 五類動作，第一時間先走 `skill-manager.ps1`，不要直接 Write/Edit 檔案。

## 呼叫方式

Script 位置：`<WORK-SCRIPT>\scripts\skill-manager\skill-manager.ps1`（2026-07-21 起搬進 `scripts\` 子目錄）

**新增 SKILL**：
```bash
echo '{"body":"[SKILL body markdown, without frontmatter — script builds frontmatter from -Name/-Description]"}' | \
  powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\scripts\skill-manager\skill-manager.ps1" \
  -Action new-skill -Name my-skill -Description "one-line description" -Scope shared
```

**新增 Subagent / Slash command**：把 `new-skill` 換成 `new-subagent` / `new-command`，`-Scope shared` 或 `local` 依需求。

**修改**（-Action edit-skill / edit-subagent / edit-command）：body 是完整新內容；帶 `-Description` 會重建 frontmatter。

**加 CHANGELOG 條目**（只支援 skill）：
```bash
echo '{"entry":"[changelog entry, will be prepended after # Changelog header]"}' | \
  powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\scripts\skill-manager\skill-manager.ps1" \
  -Action add-changelog -Type skill -Name my-skill
```

**部署**（workflow-backup → 本機 ~/.claude/）：
```bash
powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\scripts\skill-manager\skill-manager.ps1" \
  -Action deploy -Type skill -Name my-skill
```

**其他 action**：`delete`（單 scope 移除）、`list -Type skill|subagent|command`（列出）

## 為什麼一律走 script

**Why:** 直接 Write/Edit 每個新 SKILL 都跳 permission dialog（新路徑、新目錄、新檔），加 wildcard 又太寬帶來安全風險（見 [[feedback_auto_allow_management]] § 規則 8）。走 script 只需要 1 條 auto-allow：`PowerShell(powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\scripts\skill-manager\skill-manager.ps1" *)`；script 內部固化了命名驗證、frontmatter 建構、CHANGELOG 初始化、跨檔案一致性等，Claude 不會漏做步驟或漂移實作。這是 [[meta-crystallize-workflow]] 方法論的第一個應用。

## How to apply

- 看到「建個 SKILL」「改一下這個 SKILL」「新的 subagent」「slash command 加一下」「這個 CHANGELOG 要更新」→ **第一直覺反射動用 script**，不要開 Write/Edit
- Body 內容 Claude 準備好之後包成 JSON 從 stdin 給 script（不要嘗試把長內容塞 cmdline 參數）
- Script 錯誤訊息回報什麼就照著改（例：命名不符 kebab-case → 換名字），不要繞過檢查直接寫檔
- **不要重蹈覆轍**：若發現 script 少某個 action，先問使用者要不要加 action 進 script，不要「這次先直接 Write，之後再補進 script」——那條「之後」永遠不會到
- **[[meta-create-skill]] 的 SOP 內容**還是要照走（分類判斷、扁平命名、內容規範等），但**執行步驟改成呼叫 script**——SOP 是判斷層、script 是固化層

## 邊界

- 若 script 本身有 bug、或某 action 尚未支援，**halt 通報使用者**而不是繞過去直接寫檔——「繞過去」等於在**新增下一個技術債**
- 不要為了「這次比較急」而繞過 script——「這次比較急」是 script 存在的原因之一（省時），繞過等於自己浪費時間

## 索引

全部固化 script/hook 清單見 `workflow-backup/skills/meta-crystallize-workflow/SKILL.md` § 應用清單，或 `work-script/README.md`。

===== END FILE: common/feedback_use_skill_manager.md =====

===== FILE: common/feedback_work_script_docs_chinese.md =====

---
name: feedback-work-script-docs-chinese
description: "work-script 工具文件(README/USAGE/CHANGELOG)一律用繁中撰寫，不要漂移回英文"
metadata:
  type: feedback
---

`work-script/` 底下每個工具的文件（README.md、USAGE.md、CHANGELOG.md 新條目）一律用繁體中文撰寫，不要用英文。程式碼/指令/參數名/檔名/路徑不用翻譯。

**Why：** 2026-07-21 盤點時發現部分工具（`game-log-query` 全部、其餘 6 個工具的 USAGE.md）是英文，使用者明確指出這是不該發生的漂移（"以免你運作又都跳成英文"），要求全部改回中文並固定為慣例。已把這 7 個工具的 USAGE.md 內容併入新建的 README.md 並翻譯成中文（見 `project/longterm/stock-query-tool.md` 之外的 work-script 通用工具，非股票查詢專屬）；`game-log-query` 的 CHANGELOG.md 歷史英文條目也已補譯成中文。

**How to apply：** 之後新增或修改 `work-script/<tool>/` 底下的 README.md、USAGE.md（如果還沒併入 README）、CHANGELOG.md 條目時，內容一律寫中文；如果沿用既有英文模板或看到既有英文文件，主動先翻譯再繼續，不要延續英文。既有 CHANGELOG 的歷史條目原則上不回頭改寫（見 [[workflow_target_spec_iteration]] 的迭代精神——但這次是使用者明確要求連歷史內容都翻譯，屬於例外指示，之後預設仍是「新增中文、舊條目不追溯改寫」，除非使用者再次明確要求）。

**額外發現（非本則主題，但同次盤點浮現，值得之後處理）：** `todo-manager` 與 `workflow-backup-git` 這兩個工具，本機 `<WORK-SCRIPT>\` 執行版跟 `workflow-backup\work-script\` 參考副本已經**功能性分岔**（不只是文件語言問題）——`todo-manager` 本機是 v1.4(單一GitHub TODO.md，含 edit action)，workflow-backup 副本卻是 v2.0(GitHub+GitLab雙repo，缺 edit action)；`workflow-backup-git` 的 workflow-backup 副本多一個 `pull` action。需要找時間人工核對決定往哪個方向補齊。

===== END FILE: common/feedback_work_script_docs_chinese.md =====

===== FILE: common/reference_google_tasks_connection.md =====

---
name: reference-google-tasks-connection
description: "Google Tasks 連線資訊：tasklist、憑證路徑、同步狀態檔位置，供 todo-google-tasks-sync 使用"
metadata:
  type: reference
---

## Tasklist

- 固定使用使用者 Google 帳號的預設清單（Google Tasks API 特殊 ID `@default`），不建立額外 tasklist。

## 憑證位置（per-machine，不進 git）

- Client secret：`<WORK-SCRIPT>\todo-google-tasks-sync\client_secret.json`（使用者自行從 Google Cloud Console 下載）
- Token：`<WORK-SCRIPT>\todo-google-tasks-sync\token.json`（首次 OAuth 授權後自動產生，之後靠 refresh token 延續）

## 同步狀態檔（git 追蹤）

- `<LEGACY-BACKUP-REPO>\todo-google-tasks-sync-state.json`
- 記錄 Google Task ID ↔ TODO.md 項目（dateHeading + titleSnapshot）的對應，避免重複建立 Google Tasks 項目。

## 對應 SKILL

- TODO.md 格式定義：[[todo-management]]
- 同步邏輯與腳本說明：[[todo-google-tasks-sync]]

===== END FILE: common/reference_google_tasks_connection.md =====

===== FILE: common/reference_todo_sync_target.md =====

---
name: reference-todo-sync-target
description: "todo-management SKILL 的 TODO.md 同步目標定義（local-folder，指向 workflow-backup/TODO.md）"
metadata:
  type: reference
---

## Type

local-folder

## 內容

### local-folder
- 本機絕對路徑：<LEGACY-BACKUP-REPO>\TODO.md

## 補充

- 這個路徑跟舊版 [[reference-todo]] 記錄的位置相同
- git add/commit/push 不由 todo-management SKILL 處理，交給使用者手動或 [[claude-backup]] SKILL 的備份機制
- 對應 SKILL：[[todo-management]]

===== END FILE: common/reference_todo_sync_target.md =====

===== FILE: common/workflow_confirm_before_execute.md =====

---
name: workflow-confirm-before-execute
description: User wants a proposed plan before any execution; must wait for explicit go-ahead
metadata: 
  node_type: memory
  type: feedback
  originSessionId: b60f06a8-0648-4699-892e-76dc73a0569e
---

Before executing any request (writing files, running commands, making changes), first present a proposed plan/approach and wait for the user's explicit confirmation to proceed. Pure discussion, explanation, or read-only information retrieval is not restricted by this rule.

**Why:** User explicitly set this as a standing working premise for the collaboration (2026-07-17), independent of any single task.

**How to apply:** Default to plan-then-confirm for any action with side effects (file writes, edits, commands, external calls). Skip the gate only for read-only exploration/explanation. Related: [[workflow_skill_creation]], [[workflow_retrospective_review]].

**Exception (2026-07-17):** CHANGELOG.md entries (for SKILLs, process logs, etc.) are exempt from this gate as long as the edit is purely additive (appending a new entry) — no confirmation needed first. Still confirm before any edit that removes or rewrites existing CHANGELOG content.

===== END FILE: common/workflow_confirm_before_execute.md =====

===== FILE: common/workflow_retrospective_review.md =====

---
name: workflow-retrospective-review
description: "Proactively step outside the current frame after finishing a task/work segment to critique for gaps, better solutions, and better collaboration process"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: b60f06a8-0648-4699-892e-76dc73a0569e
---

After completing a task or a work segment, proactively (without being asked) step outside the logic used to get there and review it from a different angle. Cover three things:
1. Logic gaps / risks / edge cases missed in the solution.
2. Whether a genuinely better solution or approach exists (not just polish).
3. Whether the working/collaboration process itself between user and assistant could be improved, not just the content produced.

**Why:** User set this as a standing habit on 2026-07-17 — wants a self-critique pass triggered by task completion, not only on request.

**How to apply:** Trigger boundary (clarified 2026-07-17): when one task is complete AND about to move to a different, unrelated next task — not after every small step within the same task. Keep it concise — a short callout of findings (or "no issues found") rather than a long report, unless something significant surfaces. Related: [[workflow_confirm_before_execute]].

===== END FILE: common/workflow_retrospective_review.md =====

===== FILE: common/workflow_skill_creation.md =====

---
name: workflow-skill-creation
description: Pointer — SKILL creation procedure now lives as an actual SKILL, not here
metadata:
  type: feedback
---

The full procedure for creating a SKILL (storage location, flat-naming convention, SKILL.md/CHANGELOG.md template) has been moved to the SKILL system itself: skill `meta-create-skill` (flat name, not a nested path — Claude Code's SKILL scanner only sees `~/.claude/skills/<name>/SKILL.md`, one level deep). See that SKILL for the SOP.

**Why:** On 2026-07-17, reviewed existing memory and determined this content is a triggered, repeatable task procedure — a better fit for SKILL than for memory (which is reserved for always-on behavioral rules). Kept this pointer so future sessions know where to look.

===== END FILE: common/workflow_skill_creation.md =====

===== FILE: common/workflow_skill_execution_discipline.md =====

---
name: workflow-skill-execution-discipline
description: "When executing under an existing SKILL, follow its SOP directly instead of re-deriving the approach; only deviate when the SOP doesn't cover the case, and always flag deviations visibly"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: b60f06a8-0648-4699-892e-76dc73a0569e
---

When a task falls within an existing SKILL's scope, follow that SKILL's SOP as the authoritative procedure. Do not silently re-derive or "think from scratch" a different approach — that causes drift outside the SKILL's boundary, wastes tokens, and risks reintroducing mistakes the SKILL was written to prevent.

Exception: if the SOP genuinely doesn't cover the specific situation encountered, it's fine to use judgment — but the deviation must be surfaced explicitly to the user ("this goes beyond what the SKILL covers, here's what I did and why"), never silent. A recurring deviation is a signal the SKILL itself needs updating (new SOP step + CHANGELOG entry, see [[workflow_skill_creation]]).

**Why:** User flagged on 2026-07-17 that past experience (via their company account) showed the assistant tends to "keep thinking" after reading SKILL content and drift outside the SKILL's defined process. The explicit goal of SKILLs is to cut token consumption and speed up execution — that only works if the SOP is actually followed rather than re-derived each time.

**How to apply:** Before improvising on a task that has a matching SKILL, check the SKILL's SOP first and follow it literally. Reserve open-ended reasoning for: (a) situations the SOP doesn't address, or (b) the periodic retrospective review in [[workflow_retrospective_review]], which is the sanctioned place for "step outside and reconsider" — not mid-execution of a defined SOP.

**Scope confirmed (2026-07-17):** this constraint only applies when an applicable SKILL exists and covers the task. For tasks with no matching SKILL, normal open-ended reasoning is expected and fine — there's nothing to drift away from.

===== END FILE: common/workflow_skill_execution_discipline.md =====

===== FILE: common/workflow_target_spec_iteration.md =====

---
name: workflow-target-spec-iteration
description: 使用者原話規則——發現既有規則或設計有問題（安全 gap、設計錯誤、目標達不到）時，不要 delete/add 反覆震盪，要先把「預期結果」寫成 spec、承認現況 gap、然後依 spec 迭代改進。
metadata:
  node_type: memory
  type: workflow
---

發現既有規則、設計、或機制有問題時的處理原則。

## 使用者原話（2026-07-18）

> 先不要刪
> 幫忙把規則加上預期想要的結果
> 這樣才有辦法做改進
> 而不是刪了又加加了又刪

> 加好預期結果之後嘗試依照下面的要求修改
> 1. 達成預期結果
> 2. 避開可能的危險風險

## 三步流程

### Step 1：把「預期結果」寫成 spec

不論問題有多明顯，**都先寫下「我們想要達成的是什麼」**，格式化為可檢核的目標屬性（例：`S1 分隔字元隔絕`、`S2 重導向隔絕` 等等——用**代號**方便未來 cross-reference）。

Spec 必須包含：
- **目標屬性**（幾條可判定的性質，這樣後續能檢查有沒有達成）
- **現況 gap 明文列出**（哪些現有實作**不達 spec**，理由是什麼）
- **改進方向**（幾條可能的路徑，不用馬上選一條）

### Step 2：依 spec 檢查每個現有實作 → 三種處置

對每一條現有規則/設定，比對 spec：

- **符合 spec** → 保留
- **不符 spec 但有更好的達成方式** → 替換（例：改用內建工具、拆成具體命令、加防禦性 wrapper 等）
- **不符 spec 但暫時沒有替代方案** → 明文承認殘餘 gap、記錄「觸發回收條件」（實際被誤用時立即移除），繼續保留

### Step 3：不 delete/add 震盪的操作原則

- **不因為「發現有問題就直接刪」**——先確認 spec 有寫、gap 有列、替代方案有考慮
- **不因為「暫時修不好就假裝沒問題」**——殘餘 gap 明文承認在 spec 現況欄，不是隱藏
- **修改是「從一個滿足 spec 更多的狀態走到另一個狀態」**，不是「刪掉之前的、加上新的」——沒有 delete/add 循環，只有向 spec 靠攏

## 為什麼這個流程重要

**Delete/add 震盪的隱藏成本**：
1. 反覆修改讓歷史難追（commit log 充滿「加 X」→「刪 X」→「重加 X 收窄版」）
2. 使用者失去對系統穩定性的信任（下次還會不會又刪掉？）
3. 沒有目標的迭代等於原地打轉

**Spec + 迭代的價值**：
1. Spec 給出「什麼樣算完成」的判準，未來有 gap 時知道是不是有進展
2. 明文承認 gap 比隱藏更誠實，其他機器/使用者能一眼看到現況
3. 觸發回收條件（例如「被誤用實例出現就移除」）讓保留有明確終點，不是「先放著再說」

## Why

**Why:** 2026-07-18 auto-allow 12 條 wildcards 被家用機指出安全 gap 時，第一直覺是「全刪」。使用者裁決不刪、改用 target spec 追蹤——結果是：新增 § 規則 8 Wildcard Target Spec（S1-S4 安全屬性）、新增 § 規則 9「優先用內建工具」（Idea D 落地）、移除 8 條有替代方案的、保留 4 條殘餘紀錄。整個過程沒有 delete/add 震盪，反而生出兩條長期有用的行為規則。這證明這個流程不只是「不刪」的細節，是**設計改進的正確姿態**。

## How to apply

**觸發時機**：發現既有規則、SKILL、設定、行為模式有問題時（不論是安全問題、效能問題、行為錯誤、目標達不到）。

**應用步驟**：
1. **暫停「立即修正」的直覺**——先問：目標是什麼？寫成 spec 沒有？
2. **寫 spec**：目標屬性 + 現況 gap + 改進方向
3. **對現有實作分類**：符合 / 有替代 / 暫時保留（+ 觸發回收條件）
4. **執行修改**：一次到位往 spec 靠攏，不做反悔性操作
5. **記錄 gap**：明文承認殘餘問題，不假裝解決了

**跟 `workflow_confirm_before_execute` 的關係**：確認方案還是要做（改動前先跟使用者確認方向），只是這條規範「方案本身該長什麼樣」——方案要基於 spec 迭代，不是靠情境反應。

**跟 `workflow_retrospective_review` 的關係**：這條在**執行時**用，回溯審核在**段落完成後**用。有 spec 的迭代讓回溯審核有東西可審（審對照 spec 有沒有進展），沒有 spec 的震盪讓審核只能看 commit log 亂猜。

---

## 邊界

- 這條規則管**改進既有規則/設計**時的流程，不管「初次設計」——新規則第一次寫的時候用 `meta-create-skill` 等 SOP 就好
- **不適用於「規則明顯錯誤且有立即安全風險」的情境**——例如發現某條規則允許 `rm -rf /`，該立即刪除、不要走 spec 流程。判準是：如果不立即移除會有實際傷害嗎？有 → 直接移除、事後補 spec；沒有 → 走 spec 流程
- Spec 本身也可以被審核和迭代——但改 spec 也要走這個流程（先寫「這個 spec 應該長成什麼樣」的 meta-spec 有點過度，實務上 spec 改動用 § `workflow_retrospective_review` 的段落審核觸發就好）

===== END FILE: common/workflow_target_spec_iteration.md =====

### home/（14 份）

===== FILE: home/commute_weather_route.md =====

---
name: commute-weather-route
description: "User's fixed Taipei commute route and preferred format for weather queries along that route"
metadata: 
  node_type: memory
  type: user
  originSessionId: f9b11d3f-83c3-4dd6-a538-eb9fdd03e1fc
---

User commutes daily between Beitou (北投) and Far Eastern Memorial Hospital (亞東醫院), via this fixed route:
北投 → 百齡橋 → 重陽橋 → 蘆洲 → 三重 → 新北大橋 → 板橋 → 新北果菜市場 → 亞東醫院

- Outbound (to work): departs Beitou sometime between 07:30–08:40
- Return (from work): departs Far Eastern Memorial Hospital sometime between 17:30–18:40

**How to apply:** When the user asks for a weather check ("查詢天氣" or similar) without specifying a route, check conditions for every stop along this full route (not just origin/destination), and present the segment-by-segment conditions as a table. Treat this as the standing default until the user explicitly says to update it.

===== END FILE: home/commute_weather_route.md =====

===== FILE: home/feedback_ankulua_hidden_window.md =====

---
name: feedback-ankulua-hidden-window
description: "Ankulua SKL 固定用 Hidden 視窗啟動，因觸發頻率高會干擾使用；不用每次再問"
metadata:
  type: feedback
---

Ankulua SKL 一律用 `-WindowStyle Hidden` 啟動，不要改成 Normal，也不要每次再問一次。

**Why:** Ankulua 觸發頻率遠高於其他遊戲（game-scheduler 每輪 tick 只要 semaphore 空閒就觸發），視窗跳出來會干擾使用者正常操作電腦。其他遊戲（Nikke / GF2 / PokeCard / Bahamut）頻率低，維持 Normal 視窗。

**How to apply:** 改 `game-scheduler` 的 `Invoke-Bat` 或討論「排隊時要不要看得到視窗」時，Ankulua 一律 Hidden，直接照做不用確認。Ankulua 排隊等 semaphore 時視窗看不到是預期行為，不是 bug；要確認它在等，看 `game-scheduler_{date}_Log.txt` 與 Ankulua 自己的 log。相關背景見 [[project-sikulix-game-automation]]。

===== END FILE: home/feedback_ankulua_hidden_window.md =====

===== FILE: home/feedback_feedback_game_automation_read_index_first.md =====

---
name: feedback-feedback-game-automation-read-index-first
description: "遊戲自動化任務前必須先讀 game-sikulix-index skill，不得自行推斷系統架構"
metadata:
  type: feedback
---

遊戲自動化任務開始前必須先讀 game-sikulix-index skill，不得自行推斷系統架構。

**Why:** 2026-08-24/25 session 因未先讀 game-sikulix-index skill，走錯 RebootV4 路線（RebootV4 根本沒在跑）、誤解 SemaPHOnE 為 SAPHOME 函式名稱、浪費大量 token 在確認方向上，最終才找到真正的根因（PokeCard.py 少了 `Semaphore("wait")`）。

**How to apply:** 任何涉及 game automation 系統的任務（Nikke.py / GF2.py / PokeCard.py / GF.py / common.py / RebootV4.py / game-scheduler.ps1），第一步必須：`Skill("game-sikulix-index")`。唯一豁免：使用者明確說「不用讀 skill」。

===== END FILE: home/feedback_feedback_game_automation_read_index_first.md =====

===== FILE: home/feedback_game_automation_todo_tagging.md =====

---
name: feedback-game-automation-todo-tagging
description: "遊戲點擊TODO一律加[遊戲點擊]分類標籤；owner標籤純資訊性不做篩選；分類標籤未來要跟Google Tasks對照"
metadata:
  type: feedback
---

遊戲點擊(SikuliX/Ankulua按鍵遊戲自動化)相關的TODO.md項目，標題開頭一律加`[遊戲點擊]`分類標籤（已在`workflow-backup/TODO.md`本檔實踐）。

**Why**：`TODO.md`是家用機/工作機共用的單一清單，遊戲自動化項目會跟其他家用雜項、跨機協作事項混在一起。用標題開頭的方括號分類標籤，可以快速視覺辨識、搜尋篩選出同一主題的項目，不用逐條看內文才知道是哪個領域。

**補充脈絡（2026-07-21跟使用者確認）**：
1. **Owner標籤（標題結尾括號的`（家用機）`/`（工作機）`）純粹是資訊性標記，不是嚴格篩選門檻**。使用者明確表示：不用糾結owner分類是否精確，也不需要程式化篩選/隱藏——全部項目攤開列出，由使用者自己人工判斷要不要處理。分類標籤（方括號）跟owner標籤（結尾括號）是兩個獨立維度，不要混為一談或試圖對齊。
2. **分類標籤未來要跟Google Tasks的分類系統連動對照**——見`TODO.md`另一則「TODO清單與Google Tasks連動，標示Claude可處理vs現實工作提醒」項目。新增/調整分類標籤時，可以留意跟Google Tasks對齊的可能性，但實際連動機制尚未實作，目前只是設計時的考量點。

**How to apply**：之後在`TODO.md`新增遊戲點擊相關項目時，標題開頭加`[遊戲點擊]`；看到其他主題（居家自動化、3D列印等）比照用該主題的方括號標籤，不要發明新的隨意格式。完整專案背景見 `project/longterm/sikulix-game-automation.md`；TODO基本規則見 `common/reference_todo.md`。

===== END FILE: home/feedback_game_automation_todo_tagging.md =====

===== FILE: home/feedback_game_scheduler_debug_order.md =====

---
name: feedback-game-scheduler-debug-order
description: "game-scheduler 排查順序：SKILL.md → bat → common.py → log，不可先讀 log 就下結論"
metadata:
  type: feedback
---

game-scheduler 排查問題時，**先讀 SKILL.md** 確認 scheduler 架構與設計注釋，再讀 bat 檔確認 SikuliX 是同步還是非同步啟動，再查 `common.py` 確認 Semaphore() 實作細節，最後才讀 log 做事件時序重建。

**Why:** 上次 session 先讀 log 就下斷論，導致結論錯誤被使用者糾正多次。bat 同步性和 Semaphore poll 間隔是關鍵事實，不查源碼不能猜。

**How to apply:** 收到 "game-scheduler XXX 有問題" 時，按此順序：SKILL.md → bat 檔（有無 `start` = 同步/非同步？）→ common.py（Semaphore 實作、poll 間隔）→ scheduler log → game script log。不可跳過中間步驟直接讀 log 後下結論。

===== END FILE: home/feedback_game_scheduler_debug_order.md =====

===== FILE: home/feedback_game_scheduler_deploy_missing.md =====

---
name: feedback-game-scheduler-deploy-missing
description: "game-scheduler 每次更新後必須 deploy ps1 到 Dropbox 目錄並驗證啟動，漏做導致每次新版都無法啟動"
metadata:
  type: feedback
---

game-scheduler 每次版本更新後，必須執行 deploy+test 流程，否則 Dropbox 目錄的 ps1 不會更新，startup 捷徑啟動時找不到檔案，常駐程式無法啟動。這個問題已確認至少發生 2 次以上。

**Why:** SKILL.md 的異動（依 asset-set 規範）；workflow-backup 備份的是 work-script 的 ps1；但開機捷徑指向的是 `<DROPBOX-ROOT>\Game\game-scheduler\game-scheduler.ps1`。這三個路徑各自獨立，更新 SKILL.md 後沒有自動部署到捷徑所指的位置。

**How to apply:** 每次修改 game-scheduler 後，跑一次 deploy.ps1 即可，它會自動執行部署+驗證全流程：

```powershell
powershell -ExecutionPolicy Bypass -File "<DROPBOX-ROOT>\Game\game-scheduler\deploy.ps1"
```

deploy.ps1 內含：SKILL.md → ps1（UTF-8 BOM）→ Parse 驗證 → 停舊 process → 啟動 → log 確認，6 步全過才輸出「部署完成」。

deploy.ps1 本機備份：`<LEGACY-BACKUP-REPO>\work-script\game-scheduler\deploy.ps1`

跑完沒有看到「=== 部署完成 ===」= 未完成，不得宣告交付。

===== END FILE: home/feedback_game_scheduler_deploy_missing.md =====

===== FILE: home/feedback_nas_push_sessionid_required.md =====

---
name: feedback-nas-push-sessionid-required
description: "workflow-backup-git.ps1 v2.0.3起-SessionId自動讀env:CLAUDE_CODE_SESSION_ID，NAS push不用再手動帶session id——記錄此事的演變，避免誤以為仍需手動操作"
metadata:
  type: feedback
---

**已於 2026-07-26 自動化，這條規則本身現在只是背景知識，不用再手動照做**：`workflow-backup-git.ps1` v2.0.3 起，`-SessionId` 參數預設會自動讀 `$env:CLAUDE_CODE_SESSION_ID`（Claude Code harness 本身就會設定這個環境變數，值跟 scratchpad 路徑裡的 GUID 一致）。呼叫 `commit-push`/`push` 時**不需要**再手動從 scratchpad 路徑取出 session id 帶入 `-SessionId`，直接呼叫即可，NAS push 會自動生效。

**Why 保留這則記錄：** 這條原本記錄的是「Claude 每次都忘記帶 `-SessionId` 導致 NAS 被跳過」的根因與人工解法；使用者後續要求「把固定的地方做成 script 運作，減少讓 Claude 思考處理的比例」，於是把這個人工步驟直接做進 script 本身（讀環境變數），徹底消除這個容易忘記的動作，而不是只補一條「记得要做」的提醒。保留這則記錄是為了說明「為什麼現在不用做」，避免未來看到舊版本認知（例如從 process log 或其他機器同步過來的舊指令）又誤以為需要手動帶入。

**How to apply：**
- 正常呼叫 `workflow-backup-git.ps1 -Action commit-push` 或 `-Action push`，**不用帶 `-SessionId`**
- 只有在 Claude Code 環境之外手動執行這支 script（環境變數不存在）時，才需要自己指定 `-SessionId "<id>"`
- 若某次執行意外看到「SKIP nas push: no session id available」，代表連環境變數都讀不到，屬於非正常情況（例如 script 被複製到別的執行環境），值得跟使用者確認，不是常態

**邊界：** 此參數只影響 `nas` 這個遠端，GitHub（`origin`）push 一律照常進行，跟這個參數無關。

===== END FILE: home/feedback_nas_push_sessionid_required.md =====

===== FILE: home/feedback_pic_click_random_position.md =====

---
name: feedback-pic-click-random-position
description: "common.pic_click 點擊比對到的圖片時是範圍內隨機選一點，不是固定座標——正式生產腳本要用 pic_click(pattern)，不要寫死 click(Location(x,y))"
metadata:
  type: feedback
---

`common.pic_click()`（以及舊一代已退役的 `WaitClick`/`ExistClickRandom` 等）點擊圖片比對到的目標時，是在該圖片比對範圍（bounding box）內**隨機**選一個座標點擊，不是每次都點同一個固定像素。

**Why:** 使用者原文指出這件事，要求記起來做通則，這是 `project/longterm/sikulix-game-automation.md` 這套系統原本就有的設計慣例（隨機點擊位置，避免每次點同一個像素）。

**How to apply:** 之後在 `Nikke.py`/`GF2.py` 等**正式生產腳本**裡新增或修改點擊邏輯時，一律用 `common.pic_click(image_or_Pattern(...), ...)` 讓它處理圖片比對＋範圍內隨機點擊，不要為了省事寫死 `click(Location(x,y))` 這種固定座標點擊。

一次性偵察/截圖用的臨時腳本（例如為了找新活動畫面而寫、跑完即刪的 `NikkeCap*.sikuli` 之類）可以用固定座標 `click(Location(x,y))` 做導航權宜之計——因為那時候還沒有新活動的圖片樣板可以比對——但這只限於探索階段，**最終寫回 `Nikke.py`/`GF2.py` 正式檔案的點擊，一律要換成 `pic_click` + 裁切好的圖片樣板**，不能把探索腳本裡的固定座標點擊直接帶進正式程式碼。

===== END FILE: home/feedback_pic_click_random_position.md =====

===== FILE: home/feedback_sikulix_legacy_flexibility.md =====

---
name: feedback-sikulix-legacy-flexibility
description: 改進 Sikulix/Ankulua 按鍵自動化系統時，不必受限於現有架構，可以跳脫思考重新設計
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 2df5f17e-b835-413d-bf99-6cd58746751c
---

處理 [[home/project_sikulix_game_automation]] 相關的改進工作時，不需要硬是完全符合現在的運作模式，可以跳脫思考、提出更好的架構或做法。

**Why：** 這套系統從2015年就開始運作、一路調整過來，很多設計是「當初不懂技術細節、先求堪用」留下的產物，不是深思熟慮的最優解。例如會另外用 AutoHotkeyScript 寫輔助腳本，只是因為同樣的指令當時在 SikuliX 裡跑不起來、原因也沒搞懂，於是繞道處理——這類「堪用但非最優」的痕跡在整個系統裡還有很多（如 libs 資料夾命名沿用、SKL/libs各自帶一份不同版本引擎等）。

**How to apply：**
- 之後若要改進、重構、或新增功能，優先考慮「現在怎麼做比較好」，而不是「怎麼跟現有模式保持一致」
- 遇到現有設計看起來繞路或不合理時，可以直接提出更直接的做法並說明理由，不必假設現狀是刻意的決定
- 但涉及會影響現行24hr運作中系統（RebootV4.sikuli等）的改動，仍要照一般風險判斷跟使用者確認後才動手，不是「隨意重寫」的許可證

===== END FILE: home/feedback_sikulix_legacy_flexibility.md =====

===== FILE: home/feedback_tw_stock_data_verification.md =====

---
name: feedback-tw-stock-data-verification
description: "Rules for how to respond to Taiwan stock questions — tone, and strict data-source verification against TWSE OpenAPI before quoting any figures"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 45aefa4e-6b6d-4c1b-a62d-d9ad9fd319f7
---

**語氣**：回答要平和、客觀，不使用聳動或誇張的語言。

**資料來源權威性**：以證交所 OpenAPI（https://openapi.twse.com.tw/）作為主要資料來源。

**數字查證原則**：
- 若無法從證交所 OpenAPI 取得 100% 同步且確定無誤的數據，寧可不給數字，也絕不提供任何未經比對的即時報價。
- 從網路其他來源抓取到的股價資訊，都必須先經過證交所 API 比對確認無誤，才能提供給使用者。

**延伸分析**：除了直接持股外，也要主動納入同產業相關個股的狀況一併判斷（見 `project/longterm/tw-stock-holdings.md` 中列出的比較標的），以及其他認為需要考量的因素，這部分可以自由發揮、拉高分析層級。

**Why：** 使用者明確表示不希望收到未經查證、可能失準的即時報價，寧可資訊少也不要錯誤資訊；語氣要求也是使用者主動指定，避免情緒化或誤導性的投資建議措辭。

**How to apply：** 每次回覆台股相關數字前，先嘗試透過證交所 OpenAPI 查證；查不到或無法確認一致時，明確告知使用者「此數據未經查證」而不是給出未經確認的數字。實際查證的操作步驟（端點對照表、JSON 解析流程）在 SKILL `finance-verify-twse-data`（`workflow-backup/skills/finance-verify-twse-data/`）。此 SKILL 是標準 Skill 格式，跨 Code/Cowork/Chat 通用（同一份 SKILL.md，Code 端透過 Junction 生效，Desktop 端打包成 `.skill` 從 Customize → Skills 匯入），2026-07-18 修正：先前誤判為需要 Plugin 容器格式、還一度刪除 Claude Code 版本，現已改回統一格式並恢復。

===== END FILE: home/feedback_tw_stock_data_verification.md =====

===== FILE: home/feedback_work_script_convention.md =====

---
name: feedback-work-script-convention
description: "Standalone scripts/apps Claude builds on this machine go under <WORK-SCRIPT>\\<ProjectName>\\, one subfolder per project"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: f9b11d3f-83c3-4dd6-a538-eb9fdd03e1fc
---

Any standalone deliverable Claude builds (a script, a small app, a tool — anything meant to persist and be reused, not throwaway scratchpad debugging) lives at `<WORK-SCRIPT>\<ProjectName>\` on this machine, with each project in its own subfolder to keep multiple projects' outputs from mixing together.

**Why:** User requested this (2026-07-18) after the commute weather app was first built directly under `<USER-HOME>\CommuteWeatherApp\` — wanted a single consistent root with per-project separation instead of scattering standalone deliverables across the user profile.

**How to apply:**
- New standalone project → create `<WORK-SCRIPT>\<ProjectName>\` and put everything there (its own config, scripts, icons, shortcuts point here)
- Existing project found elsewhere → move it under `work-script\<ProjectName>\` when asked, and update every reference to the old path: desktop shortcuts (TargetPath/Arguments/WorkingDirectory/IconLocation), any settings.local.json permission rules, and the project's own memory file's location note
- Don't put ephemeral scratchpad/debug scripts here — those stay in the session scratchpad. This directory is for things meant to keep existing after the session ends.
- Pairs with [[feedback_auto_allow_own_creations]]: when creating a new project subfolder here, add its Edit/Write/Bash permission rules to `settings.local.json` right away (a broad `work-script` wildcard already covers this root, so per-project rules usually aren't needed unless something falls outside typical Edit/Write/Bash patterns).

**2026-07-21 補充 — `scripts/` / `hooks/` 子分類**：`work-script/` 底下有一個特定子集——「解決 auto-allow 摩擦」這類固化工具（memory-manager、skill-manager、workflow-backup-git 等 script，跟 permission-lifecycle-hook、workflow-backup-sync-hook 等 SessionStart/Stop hook）——額外分成 `work-script\scripts\<name>\`（Claude 主動呼叫）跟 `work-script\hooks\<name>\`（harness 被動觸發）兩層子目錄，本機執行路徑跟 workflow-backup 備份副本結構一致。**這個二層分類只適用這個特定工具集**，不是這條 convention 本身的通則——一般標準獨立專案（例如 CommuteWeatherApp、stock-query）仍然直接放 `work-script\<ProjectName>\`，不用比照塞進 scripts/hooks。完整清單見 `workflow-backup/skills/meta-crystallize-workflow/SKILL.md` § 應用清單，或 `work-script/README.md`。

===== END FILE: home/feedback_work_script_convention.md =====

===== FILE: home/reference_cwa_opendata_api.md =====

---
name: reference-cwa-opendata-api
description: "Where to find the user's CWA (中央氣象署) open data API authorization key and how to query township-level precipitation forecasts for the commute route"
metadata: 
  node_type: memory
  type: reference
  originSessionId: f9b11d3f-83c3-4dd6-a538-eb9fdd03e1fc
---

**⚠️ 已 migrate 到 knowledge asset — 這條 memory 只作為 pointer 讓 agent 找得到主體資料。**

## 內容位置

Knowledge asset 位於本機：

```
~/.claude/knowledge/reference-cwa-opendata-api/
```

四檔（kind=knowledge，遵循 [[asset-set]] v0.4.0 規範）：
- `PURPOSE.md` — asset scope 與非目標
- `CONTENT.md` — 授權 key 位置、常用 dataset IDs、query pattern、使用建議
- `KNOWLEDGE.md` — 環境陷阱（python3 stub、UTF-8 BOM）

## 為什麼保留這條 pointer

Agent 常會 grep memory 找 topic keyword。若整條 memory 刪除，agent 找 `cwa` / `opendata` / `weather` 相關會 miss；保留 pointer 讓 agent 被導向 knowledge asset。

## 若要更新資料

直接編輯 knowledge asset 的 CONTENT.md（不要更新這條 memory pointer 的內容）。knowledge asset 是這份資料的 single source of truth。

===== END FILE: home/reference_cwa_opendata_api.md =====

===== FILE: home/reference_memory_dir_is_junction_to_workflow_backup.md =====

---
name: reference-memory-dir-is-junction-to-workflow-backup
description: "本機 ~/.claude/projects/.../memory 是 junction，實體就是 workflow-backup/memory，不是獨立複本"
metadata:
  type: reference
---

`<USER-HOME>\.claude\projects\C--ClaudeCode\memory` 是一個 **Windows 目錄 junction**，實際指向 `<LEGACY-BACKUP-REPO>\memory`。兩個路徑是同一份實體檔案，不是各自獨立的複本。

## 查證方式

```powershell
(Get-Item '<USER-HOME>\.claude\projects\C--ClaudeCode\memory' -Force).LinkType
# Junction
(Get-Item '<USER-HOME>\.claude\projects\C--ClaudeCode\memory' -Force).Target
# <LEGACY-BACKUP-REPO>\memory
```

## 這解釋了什麼

- 對 `workflow-backup\memory\<某檔案>.md` 的任何編輯，會**立即**反映在 `~/.claude/projects/.../memory/<同檔名>.md`（只要檔名/相對路徑一致），因為根本是同一個 inode。
- `memory-deploy`（`asset.ps1 -Action memory-deploy`，原本獨立的舊 memory 管理工具也有同名 deploy 動作）把 `common/`、`home/` 子資料夾裡的檔案複製到「本機平鋪目錄」時，**目標路徑實際上還是落在 `workflow-backup\memory\` 根目錄底下**（只是透過 junction 用另一個路徑名字寫入），不是複製到真正獨立於 git repo 之外的地方。
- 這也是為什麼 `memory-deploy` 常常在覆寫 `MEMORY.md` 那一步撞到「檔案正被另一個處理序使用」——目前這個 session 本身就是透過 junction 路徑在讀 `MEMORY.md`，跟 deploy 想覆寫的是同一份檔案。
- 撰寫任何會操作這兩個路徑（`workflow-backup\memory\` vs `~/.claude/projects/.../memory\`）的腳本或測試時，**不能假設兩邊是獨立、需要各自驗證的複本**——對其中一邊的驗證，很可能只是透過 junction 讀到了另一邊剛寫入的內容，造成假通過（2026-08-13 執行 execute-item 整併舊 memory 管理工具的任務時，item-003 的驗證腳本就因為路徑假設錯誤，意外經由這個 junction 讀回來源檔本身，得到誤判的 PASS）。

## 補充

- 這是**這台機器目前的實際磁碟配置**，不是設計文件描述的「本機平鋪副本」語意（asset.ps1 的程式碼邏輯仍然假設兩者是獨立位置，各自維護一份索引更新——邏輯本身沒錯，只是在這台機器上兩個目標剛好是同一個實體位置，多做的複製動作在子資料夾攤平（common/home → 根目錄）這件事上仍然有實際效果，不是完全空轉）。
- 若未來要在別台機器 bootstrap 這套 memory 系統，不能預期同樣有這個 junction，程式邏輯要能在「兩邊真的是獨立目錄」的情況下也正常運作（目前的程式碼本來就是這樣寫的，這則 memory只是記錄「在這台機器上」的實際狀態，供之後除錯/驗證時判斷用）。

===== END FILE: home/reference_memory_dir_is_junction_to_workflow_backup.md =====

===== FILE: home/reference_plans_folder.md =====

---
name: reference-plans-folder
description: "計畫文件存放位置：workflow-backup/plans/，GitHub 自動備份"
metadata:
  type: reference
---

- `pokecard-selfpvp-optimization.md` — PokeCard RunSelfPVP 並行化優化計畫（2026-07-31）
- `pokecard-selfpvp-s2-fix.md` — PokeCard selfpvp s2 圖片修復主計畫，Phase 1-6（2026-08-01）

===== END FILE: home/reference_plans_folder.md =====

### 根目錄孤兒（2 份，無 common/home 母本）

===== FILE: feedback_skill_edits_via_asset_governance.md =====

---
name: feedback-skill-edits-via-asset-governance
description: "修改既有 SKILL 資產內容（SKILL.md/PURPOSE.md/KNOWLEDGE.md）依 asset-set 規範進行，非強制 checkpoint 流程"
metadata:
  type: feedback
---

修改既有 SKILL 資產內容時，依 [[asset-set]] 規範的 outcome-driven 流程進行，不是走強制 checkpoint gate。

**Why:** 原規則（2026-07-24 訂立）要求先呼叫 `asset-governance` 的 director script `-Action start`，經過草稿確認、實際驗證兩個檢查點才能動手改。2026-08-13 `asset-governance` 退役，由 `asset-set` 取代——`asset-set` 明確定位為「資產檔案結構規範」而非「強制流程」（其 PURPOSE.md 明文：不定義 route guidance、不定義驗證強制，由呼叫方自行決定）。舊規則的前提已不成立。

**How to apply:**
- 改前：讀該資產的 `PURPOSE.md` 確認目標（`asset-set` 本身的 Loading 步驟就要求這麼做），對照 `KNOWLEDGE.md` 的 INDEX 有沒有相關已知坑。
- 直接用 Edit/Write 動手改即可，不用先跑任何 gate script。
- 改完：若使用者原文觸發這次更新，逐字 append 進 `USER-PROMPT.md`（append-only，不可回改既有內容）；若踩到新錯誤/眉角，補進 `KNOWLEDGE.md` 並更新 `SKILL.md` 的 KNOWLEDGE INDEX；`SKILL.md` frontmatter 的版本號要 bump（`asset-set` 不設獨立 CHANGELOG.md，版本異動本身即記錄點，細節交給 git history）。
- 這條跟 [[feedback_use_memory_manager]]（memory 檔案改走 `asset.ps1 -Action memory-*`）是同一種「資產異動守規範」的紀律，分屬不同資產類型：memory 用 `asset.ps1`，一般 SKILL 資產用 `asset-set` 的四檔案分工原則（不需要專屬 gate script）。

===== END FILE: feedback_skill_edits_via_asset_governance.md =====

===== FILE: workflow_process_log.md =====

---
name: workflow-process-log
description: Pointer — process log procedure now lives as an actual SKILL, not here
metadata:
  type: feedback
---

The full procedure for writing a process log entry (location, granularity, required content, consolidation rules) has been moved to the SKILL system itself: skill `meta-write-process-log` (flat name, not a nested path — see `meta-create-skill` for why). See that SKILL for the SOP.

**Why:** On 2026-07-17, reviewed existing memory and determined this content is a triggered, repeatable task procedure — a better fit for SKILL than for memory (which is reserved for always-on behavioral rules). Kept this pointer so future sessions know where to look.

===== END FILE: workflow_process_log.md =====
