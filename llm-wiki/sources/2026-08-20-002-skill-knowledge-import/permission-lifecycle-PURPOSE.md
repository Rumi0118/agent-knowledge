## 使用者原文

「我想要建立一個 SKILL 來管理 allow once 和 always allow 的困擾
因為現在執行一直在點 allow 非常的惱人
想要有一個 SKILL 來處理這件事情

首先第一步
想法是會重複的動作統一寫一隻 script 來運作他
這樣 allow 就是統一入口只需要允許那隻 script
然後接下來可能如果有不同地方不同操作
有幾種發展方向
可能是不同地方不同 script
或者統一都集中在同一個解決全部

第二步
就是有些在 script 以外的步驟免不了
會需要有統整歸納跟分析
等累積到一定程度的話就把他想辦法整理成 script

第三步
根據經驗有很多 allow rule 可能是一次性的
過去就用不到了
這種就要想辦法把他從 allow rule 移除

核心目標就是一句話
想辦法讓 allow rule 不要跳出來中斷我的工作，並且運行要有整理記錄

我們現在應該會有一些可以參考的內建作法
在 synology git 上面應該也會有
這些就是參考，因為就我知道那些都是小範圍的
我要做一個全新的可以涵蓋全範圍的」

（追加，2026-07-23）
「要硬強制（Claude 不小心還是嘗試），可以加一個 PreToolUse hook 攔截並輸出錯誤訊息讓 Claude 換路徑
這個想要加」

（追加，2026-07-23 — v1.2.0）
「permission-lifecycle的計次功能做好，allow once 要能經由 hook 確實攔截到次數然後計次，接著次數夠觸發提醒作 script」
「hook 內容也要寫進 SKILL 裡面 不然只讀 SKILL 根本不知道 HOOK 在做什麼 還得要順便在 SKILL 裡面寫完整 HOOK 要放哪裡怎麼做 現在寫法太簡略 Sonnet 5 根本看不懂」
「都修正 並且依照 synology git 上面的 meta-cowork-skill-manage 和 asset-governance 運作」

---

## 背景

Permission prompt 頻繁中斷工作。有兩種類型：
1. **一般操作**：可以 always-allow，但沒有統一入口，規則散亂、累積越來越多
2. **allow-once only 操作**：Claude Code 不允許永久 allow（破壞性指令、寫入系統路徑等），每次都跳出來

現有工具（built-in `fewer-permission-prompts` skill、repo 的 `permissions-audit-hook`）範疇小，沒有統整管理。

> 註（2026-07-27）：`hooks/permissions-audit-hook/` 已從 repo 刪除——本 SKILL §C 完整取代其功能（快照／watermark／delta 門檻／寫 TODO），且它依賴的 `todo-manager.ps1` 與 `workflow-backup/settings/global-permissions-allowlist.json` 都已不存在。上面這句保留原文以記錄當初的立項背景。

---

## 目標

1. 讓 allow rule 不跳出來中斷工作
2. 運行要有整理記錄（每日快照、稽核流程）
3. 識別並清理一次性、不再用的 stale rule
4. allow-once only 操作由 hook 硬攔截，讓 Claude 主動改走替代路徑

---

## 非目標

- 多機通用設計（單機，其他機器要用請自行載入並解矛盾）
- 完全自動化（稽核步驟保留人工確認，不自動刪 rule）

---

## 設計決策

- **Script Gateway**：本機 scripts 資料夾（sync-mode 預設 `~/.claude/scripts/`）搭配 blanket allow rule，新 script 進去就不需要另加 rule
- **行為規範優先，hook 作硬保底**：SKILL.md 的 allow-once 清單要求 Claude 主動迴避；PreToolUse hook 作最後攔截防線
- **Session-based staleness**：快照以 session 為單位（每日去重），判斷 stale 用「最近 20 筆快照是否出現」
- **watermark 本機存放**：不依賴 workflow-backup 或多機共用設定，watermark.json 存在本機 hook 執行資料夾

### v1.2.0 追加決策

- **「allow-once 計次」原理上不可行**：PreToolUse hook 在權限提示之前執行，任何 hook 都無法得知使用者按了 allow-once 還是 always-allow（實測驗證）。故不做假計次，改用可行代理訊號：「重複出現卻無對應 allow rule 的指令」＝「一直被手動放行」的最佳可觀測近似。這是本次最重要的誠實修正。
- **hook 說明必須自足於 SKILL**：只讀 SKILL 的新 agent（如 Sonnet 5）要能完全理解每個 hook 做什麼、放哪、I/O 契約、怎麼從零安裝。故 SKILL.md 新增「Hook 完整參考」與「從零安裝」兩節。
- **pattern↔rule 比對集中在 `lib-analysis.ps1`**：hook 與 analyzer 共用同一份 heuristic，避免兩邊飄移。
- **quote-strip 去誤判**：破壞性 pattern 比對前先剝引號內容，代價是極端情況（危險指令整段塞引號內）漏擋；行為規範為主防線、hook 為保底，取捨可接受。

### 2026-07-24 — 家用機採用工作機 v1.3.0 統一版

家用機原本自行發展出一份 SKILL 文件（獨立於 hook 之外，僅描述 `/permissions-clean` 手動稽核 SOP，內含 Step 3.5「wildcard 整併建議」——工作機這份沒有的功能），跟工作機透過 NAS 傳來的這份統一版（hook 邏輯+SOP 合併進單一 SKILL.md）分岔並行。使用者決定改用工作機這份統一版整份覆蓋，Step 3.5 wildcard 整併建議功能因此**移除**（未來若需要可再補回）。實際 hook `.ps1` 邏輯家用機已於同日稍早手動移植過 v1.3.0 的改動（見 hook 資料夾自己的 CHANGELOG），本次只是讓 SKILL 文件本身跟上。

## 新功能追加 — 2026-07-26

**使用者原文（逐字保留）**：

我的 permissions lifecycle 原本有一個規劃是把重複的權限操作整理成script，讓allow list只需要允許那一條script，可是這件事情從來沒有觸發過，幫我確認評估一下這個狀況

（評估後選項確認）Script Gateway 這條路線要怎麼處理？→ 補判斷準則 + 順手清掉那個截圖候選

## sync-mode 抽象化 — 2026-07-27

**背景**：使用者發起 ClaudeConfig NAS 備份/還原機制 v2.0（sync-mode），要求所有跨機器同步的文件檔敘述不寫死路徑（見 NAS README 原則 3）。本 SKILL 的 SKILL/README/PURPOSE 三檔隨之做路徑抽象化：`<WORK-SCRIPT>\permission-lifecycle\` → `~/.claude/hooks/permission-lifecycle-hook/`（sync-mode 預設值，實際各機器不同）；`<WORK-SCRIPT>\<domain>\` → `~/.claude/scripts/<domain>/`。實際 hook `.ps1` 邏輯不動（v1.5.1 起 `$SCRIPT_DIR` 已改用 `$PSScriptRoot` 自我定位）。**未來若要進一步整合 sync-mode workmode.json 的 `hooks_to_ensure` 自動註冊機制，見 NAS `latest/workmode.json` 與 workmode-sync-outstanding.md**。

## Script Gateway 遷出 + deny-log 觀測管道 — 2026-08-02 (v1.6.0)

**使用者原文（逐字保留）**：

> [Round 1] permission-lifecycle skill 裡面有一個把重複執行的命令 做成 script 並同類要求都循 script 做事 rule 就只需要允許那個 script 這個做法好像從來沒有觸發過 感覺這個部份包在 permission-lifecycle 好像也說不上來哪裡怪 請幫我用 PLAN 列一下改進計畫
>
> [Round 2] 1. 先做 P1 的診斷 2. 幫我判斷這個做成 script 的想法究竟是真的有幫助還是過度設計
>
> [Round 3] 走 A 方案，精簡 §A
>
> [Round 4] permission-lifecycle skill 裡面有一個 hook 可以在 permission 發出的時候先攔截 當初設計有一個如果有可以避開 allow 的方法要退回要求給 agent 重新用其他方法 這個有實際作用嗎? 因為有作用也看不到我沒辦法知道
>
> [Round 5] 加 A，順便更新 SKILL.md 然後跟剛剛 Script Gateway 的修正一起走 asset-governance update-flow

**兩件事一起處理**：

### 1. §A Script Gateway 遷出

**觀察**：§A 從未實際觸發過。診斷 exec-log 384 筆、`[NO RULE]` 14 條，符合「動態→包 script」的候選為零——所有動態 pattern 早已被 asset-governance create-flow 前置處理成 `.ps1`／`.exe` 資產（synology-git-backend / asset-governance-workflow / claude-allow-click / focus-and-enter），permission-lifecycle 這頭剩下的都是「已是 script 沒 blanket rule」或「固定 CLI」，加 rule 即可。

**判定**：「重複操作要不要包成 script」本質是**資產創建**議題，屬於 asset-governance；permission-lifecycle 只該管「已存在的 script／tool 怎麼被 rule 覆蓋」。§A 條文放錯地方，遷出讓職責回歸單一。

**做法**：SKILL.md §A 節保留為 pointer + 遷出背景（讀者才知道去哪找已刪掉的判準表），不做「搬到 asset-governance」——asset-governance create-flow 本來就涵蓋動態候選的資產化，不需要複製判準表。README.md 頂部子系統表移除 Script Gateway 列。frontmatter description 拿掉 Script Gateway 字樣。§限制 最後一條（§A 是行為規範非技術強制）移除。

### 2. Hook 加 deny-log 觀測管道

**觀察**：§B 的 `hook-pretooluse-block.ps1` 有實際作用（deny JSON 走 stdout 給 harness、Claude 從替代做法欄改走），但**被擋的命令連 execution-log.jsonl 都沒有**——Job 1 命中後 `exit 0`，Job 2 記錄程式碼永遠不執行。使用者無從得知 hook 是否曾實際擋過任何東西。

**判定**：需要一個獨立觀測管道，讓「有沒有擋過」變成可查詢事實。若 deny-log 長期為空，實證證明 §B 條列在此工作流上罕見觸發，這本身也是有價值的資訊。

**做法**：hook script 在 deny 分支 `exit 0` 前 append 一筆到 `deny-log.jsonl`：`{ts, tool, subject, reason}`。`subject` 欄名通用於 Bash（cmd）與 Write（file_path），取前 300 字。SKILL.md Hook 2 表格三欄同步更新（目的加 Job 1b、邏輯加 Job 1b 步驟、產物加 deny-log.jsonl）。README.md 目錄結構加 deny-log.jsonl 一行。

**設計取捨**：

- **`subject` vs `cmd` 欄名**：Bash 是 command，Write 是 file_path，用通用名 `subject` 兩者共存；未來若擴到其他工具也不用重新命名。
- **不用第二個 hook**：本 hook 已在對的位置（PreToolUse 硬 deny 分支），加 5 行寫檔比另建 Stop hook 事後掃描便宜。
- **不做 session 摘要**：僅追加事件檔，讓使用者主動查（`Get-Content deny-log.jsonl`）；如果 deny-log 檔案空的，就是「本 session 沒擋過」的實證。
- **保留子系統代號 B/C**：不重編（B→A、C→B），避免破壞 README/PURPOSE/hook 內既有的交叉引用。§A 節保留為 pointer，讀者才知道去哪找已刪掉的判準表。

## 整理方向規範明文化 — 2026-08-02 (v1.6.1)

**使用者原文（節錄，逐字保留）**：

> permission-lifecycle 整理 rule 我希望整理的結果會是所有 session 都會作用的 幫我確認 skill 整理 rule 的方式是往這個方向作用
>
> 我需要的方向是 加入規則讓他符合我想要的方向 ... 只要他整理方向正確 本機我只要再執行一次就行了 所以請先協助把規則整理好
>
> 另外這個運作習慣我該怎麼存 存哪一個 SKILL 還是存什麼 MEMORY 怎麼跨機套用

**背景與觸發**：本 session 早前為解決 SynologyRD4 那台 session 拉 TODO 仍跳 allow 的問題，加入的 `synology-git-backend.ps1` wildcard 被寫進專案級 `<CLAUDECODE-ROOT>\.claude\settings.local.json`，只對該 project 生效、其他 project / 其他機器不受益。追根本原因發現：

- SKILL §限制 line 259 已 stale（說「只追蹤 user-level rules」但 hook 實際同時讀 user-wide + 硬編碼 project `settings.local.json`）
- SKILL 從未明說「整理結果」該寫回哪一層 —— 導致稽核者可能把新 rule 落在 project-level

**決策**：SKILL 是「整理方向 = user-wide」規範的正確歸屬處（不用 MEMORY），因為：

- 這是 SKILL 自身操作語意（跨使用者、跨機器不變），不是使用者個人偏好
- SKILL 透過 git / NAS 同步自動跨機分發；MEMORY 是 per-machine 不自動跨機

**變更**（純 docs、無 hook code / 機制變更）：

- SKILL.md 新增 §D「整理方向規範」章節：核心規則明說整理寫回 user-wide、對照表（5 種動作 × 寫入目標）、唯一例外（含 project-only 資訊）、跨機套用機制
- SKILL.md §C-3 稽核流程頂端加 blockquote 指向 §D
- SKILL.md §限制 line 259 更正 stale，明白標記硬編碼 project 路徑為未清理技術債

**跨機套用**：規則本身透過 git remote 傳播（各機器 pull 即拿到新 SKILL）；legacy 資料（各機器 project-level 舊 rule）需每機各跑一次稽核搬到 user-wide、一次做完永久生效。

**未包含**：

- 不動 hook code 邏輯（讀取 rule 的雙來源機制保留）
- 不搬 legacy 資料
- 不改硬編碼 `<CLAUDECODE-ROOT>\.claude\settings.local.json`（技術債，未來 refactor 用 `$env:CLAUDE_PROJECT_DIR` 或移除 project 讀取）

## Destructive whitelist 通道 — 2026-08-05 (v1.7.0)

**使用者原文（逐字保留）**：

> TODO #7（Skill）：permission-lifecycle 補 destructive 關鍵字白名單（P3-B）
>
> permission-lifecycle 規則整理改用通用 CLI 入口
> permission-lifecycle 補 destructive 關鍵字白名單（
> 這兩個可以同時做嗎
>
> [關於流程本身]
> 上次已經取巧跳過了
> 不能變成慣例
>
> [Q2 背景澄清]
> 混合：上面兩種都碰過（scratchpad rm -rf + git clean -fdX gitignored 清理都曾被誤擋）
>
> [Q4 非目標澄清]
> 不弄動態 UI、不弄交互式 whitelist 編輯器

**背景**：`hook-pretooluse-block.ps1` 的 destructive regex 鏈唯一防 FP 手段是「去掉引號」（v1.5.0）。實際使用中兩類合法操作被誤擋：

- **scratchpad 內清檔**：例如 `rm -rf $env:TEMP\claude\<session>\scratchpad\*` 本該放行，但被 `\brm\s+-...r...f...` 硬擋。
- **git clean -fdX**（僅清 gitignored 檔）：相對安全，但因帶 `-f` flag 被 `\bgit\s+clean\s+-...f...` 硬擋。

原本只能手動繞開（改用 `Remove-Item` 個別檔）或請使用者親自執行，中斷工作流。且原設計本來就把「行為規範」定為主防線、hook 為保底，白名單通道等同給明確安全的個案一條回饋路徑而不削弱主防線。

**決策**：hook 加 `$Whitelist` 硬編碼陣列，命中 destructive pattern 後掃 whitelist；命中則寫 `whitelist-log.jsonl` 稽核紀錄並放行。判斷順序**必須是 destructive 先命中再檢查 whitelist**——不能反過來——避免 whitelist Pattern 誤放行未被 destructive 抓到的其他命令。

**種子條目（v1.7.0 交付即固定）**：

1. `scratchpad-cleanup`：`\brm\s+-[a-zA-Z]*r[a-zA-Z]*f[a-zA-Z]*\s+.*(AppData\\Local\\Temp\\claude\\|/AppData/Local/Temp/claude/)`
2. `git-clean-gitignored-only`：命令內含 `git clean` 且 flag 帶 `X` 或 `x`（獨用或組合 `-fdX`／`-Xfd` 等）

**非目標**：

- 不弄動態 UI；不弄交互式 whitelist 編輯器
- 不做全域 regex ML／自動學習 whitelist
- `lib-analysis.ps1` 的 `$destructive` 風險標註陣列不同步走 whitelist 放行邏輯（那邊是純 audit 視覺化，改動只補 comment 指向 canonical source）
- v1.7.0 交付時只放兩條種子；`git restore .` 於 scratch worktree 等第三類候選延後到累積 log 後再評估

**設計決策**：

- **whitelist 硬編碼在 hook script 頂端陣列，不引外部檔**：減少一層失敗面（外部檔缺、格式錯 → hook 靜默 exit 0 但白名單失效，比硬碼難查）
- **whitelist Pattern 走 regex，不用 -like glob**：destructive regex 本來就是 regex，白名單維持同語法讀者不用切換
- **whitelist 放行的命令仍走 Job 2 exec-log**：以便未來稽核「白名單放行的命令在哪些 rule 覆蓋下」；whitelist-log.jsonl 是額外稽核維度、不取代 exec-log
- **稽核責任**：`whitelist-log.jsonl` 由使用者稽核時查看（§C-3 步驟 6 新增），若頻率遠高於預期或看到非預期命令被放行，改 `$Whitelist` Pattern 收緊並走 asset-governance workflow bump minor

**版本 bump**：hook 新增決策分支（新資料結構 + 新判斷路徑 + 新產物檔案 `whitelist-log.jsonl`），符合「加新功能」的 minor bump 定義：v1.6.2 → v1.7.0。

**未包含**：

- 不改 `lib-analysis.ps1` 的 audit 行為（只補 comment 指向 hook 為 canonical source）
- 不合併 whitelist 與 destructive 陣列到共用資料源（v1.7.0 用 comment 對齊，之後有必要再重構）
- 不做 settings.json 規則整理相關動作（那是 TODO #29 的 Phase A，本次 workflow 只做 Phase B）

**跨機套用**：hook 檔本身透過 NAS pull 分發到各機器；whitelist Pattern 對機器無敏感，跨機共用同一份。`whitelist-log.jsonl` 是 per-machine 稽核 log，不同步。

## 稽核 SOP 統一 CLI 入口 — 2026-08-05 (v1.8.0)

**使用者原文（逐字保留）**：

> TODO #29（maintenance）：permission-lifecycle 規則整理改用通用 CLI 入口 script 取代
>
> permission-lifecycle 在整理 RULE 的時候，可以參考往下接的做通用 CLI 入口的 SKILL 做出來的 SCRIPT，來取代現有 RULE。
>
> [本 session 澄清]
> 造一支 permission-lifecycle-clean.ps1 CLI wrapper 走 asset-* 家族命名，把 §C-3 稽核 SOP 從 PS 片段改成 CLI 呼叫

**背景**：SKILL §C-3 原本列 4-5 段 raw PowerShell 片段（`Get-Content rule-log.jsonl | Select-Object -Last 20`、`Get-Content | ConvertFrom-Json | ... Set-Content watermark.json`、`Remove-Item pending-audit.json` …）。每一段都要 agent 手動組、容易 typo、Windows PS 5.1 vs pwsh 差異、CJK 編碼陷阱、且不可測。asset-* 家族（asset-git / asset-todo / asset-memory / asset-governance）早已用單一 CLI + `-Action <verb>` 收攏這類重複，permission-lifecycle 自己反而還沒跟上——TODO #29 明確要求把這個 gap 補上。

**決策**：新造 `permission-lifecycle-clean.ps1`，10 個 `-Action <verb>`，涵蓋 §C-3 全部稽核動作（讀 log / 找 stale / 分析 / 更新 watermark / 清 audit flag / 讀 whitelist-log / 讀 deny-log / 加 rule / 刪 rule）。SKILL §C-3 從「列 raw PS 片段給讀者手動組」改為「呼叫 CLI action」。CLI 支援 `-DryRun` 讓 mutating action 可先預覽。

**設計取捨**：

- **Attached file 附掛 SKILL，不獨立成 asset-* 家族**：概念上接近既有 `analyze-execution-log.ps1`（agent-invokable helper 住 SKILL 資料夾），不是 `asset-git.ps1`（跨 SKILL 通用 wrapper 住 `work-script/`）。放 SKILL 資料夾內讓「SKILL + CLI + hooks」是同一個 unit，共用 `$PSScriptRoot`、共用 log/state files。
- **不重寫 hook / lib-analysis**：hook 是 harness 呼叫、不是使用者呼叫，不需要 CLI wrapper。analyze-execution-log.ps1 保留原樣、透過 `-Action analyze` dispatch 到它。
- **`-DryRun` 支援 mutating action**：asset-* 家族尚無此慣例（asset-git 沒 dry-run），但稽核流程 mutating settings.json 風險相對高，加 `-DryRun` 讓稽核者有機會複核 diff 再實 commit。這條慣例或許值得回頭補到 asset-git（未來另議）。
- **Exit code 語意跟 hooks 相反**：hooks 一律 `exit 0`（靜默失敗），本 CLI 一律 `throw` on error（exit 非零）——CLI 是使用者呼叫、需要看得到失敗訊號；hooks 是 harness 呼叫、失敗不能卡 session。
- **Encoding 硬編碼 UTF-8 no BOM**：用 `[System.IO.File]::WriteAllText` + `UTF8Encoding.new($false)`，避免 PS 預設 `Set-Content` 走 CP950 產出 mojibake（Phase B 已踩過同個坑）。
- **只碰 user-wide**：所有 mutating action（remove-rule / add-rule / update-watermark / clear-audit-flag）只操作 user-wide `~/.claude/settings.json`，不動 project-level `.local.json`（符合 §D）。

**非目標**：
- 不做動態 rule 建議（continues to be `analyze-execution-log.ps1` 職責）
- 不整合 hook 邏輯（本 CLI 純是稽核流程 wrapper）
- 不做互動式 UI／TUI（單一 -Action 呼叫，一次一件）
- 不動 asset-git / asset-todo 慣例（本 CLI 是首例 dry-run 支援；未來若證明有價值再回頭補到其他 asset-*）

**未包含**：
- 不改 SKILL.md `<permission-lifecycle-hook-script>` 佔位符機制（沿用）
- 不動 [[asset-storage-path]] slug 註冊（本 CLI 不需要獨立 slug，跟其他 hook 共用 `permission-lifecycle-hook-script`）
- 不重跑 destructive whitelist workflow（Phase B v1.7.0 已完成、本次不受影響）
