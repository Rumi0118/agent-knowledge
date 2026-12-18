---
title: Permission Lifecycle
type: entity
tags: [permissions, settings, claude-code, auto-allow]
created: 2026-08-20
updated: 2026-08-27
sources:
  - sources/2026-08-20-002-skill-knowledge-import/permission-lifecycle-PURPOSE.md
  - sources/2026-08-23-020-session-20260823-0000-permission-lifecycle-audit/
  - sources/2026-08-26-040-memory-common-feedback-auto-allow-management/memory-common-feedback_auto_allow_management.md
  - sources/2026-08-26-041-memory-common-feedback-auto-allow-own-creations/memory-common-feedback_auto_allow_own_creations.md
  - sources/2026-08-26-042-memory-common-feedback-auto-allow-scripts/memory-common-feedback_auto_allow_scripts.md
status: active
---

## Overview

Claude Code `permissions.allow` 規則的完整生命週期管理：新增時如何評估、對話中如何辨識該加規則的時機、寫法偏好、累積後如何審核、以及採用固化 script 後如何回收舊規則。規則編號沿用來源記錄（原始編號跳過 2、且規則 8 排在最後，此處保留原編號以免既有交叉引用失效）。

## 立項背景

**使用者原文（逐字保留）**：

> 我想要建立一個 SKILL 來管理 allow once 和 always allow 的困擾，因為現在執行一直在點 allow 非常的惱人。
>
> 第一步，想法是會重複的動作統一寫一隻 script 來運作他，這樣 allow 就是統一入口只需要允許那隻 script。
> 第二步，有些在 script 以外的步驟免不了，會需要有統整歸納跟分析，等累積到一定程度的話就把他想辦法整理成 script。
> 第三步，根據經驗有很多 allow rule 可能是一次性的，過去就用不到了，這種就要想辦法把他從 allow rule 移除。
>
> **核心目標就是一句話：想辦法讓 allow rule 不要跳出來中斷我的工作，並且運行要有整理記錄。**
>
> 我們現在應該會有一些可以參考的內建作法……這些就是參考，因為就我知道那些都是小範圍的，我要做一個全新的可以涵蓋全範圍的。

追加（2026-07-23）：

> 要硬強制（Claude 不小心還是嘗試），可以加一個 PreToolUse hook 攔截並輸出錯誤訊息讓 Claude 換路徑，這個想要加。
>
> hook 內容也要寫進 SKILL 裡面，不然只讀 SKILL 根本不知道 HOOK 在做什麼。

### 問題的兩種型態

1. **一般操作**——可以 always-allow，但沒有統一入口，規則散亂、累積越來越多
2. **allow-once only 操作**——Claude Code 不允許永久 allow（破壞性指令、寫入系統路徑等），**每次都跳出來**

現有工具（built-in `fewer-permission-prompts` skill、repo 的 `permissions-audit-hook`）範疇小、沒有統整管理。2026-07-27 起 `permissions-audit-hook` 已從 repo 刪除，其功能（快照／watermark／delta 門檻／寫 TODO）由本機制 §C 完整取代。

### 目標與非目標

| 目標 | 非目標 |
|---|---|
| 讓 allow rule 不跳出來中斷工作 | 多機通用設計（單機；其他機器要用請自行載入並解矛盾） |
| 運行要有整理記錄（每日快照、稽核流程） | 完全自動化（**稽核步驟保留人工確認，不自動刪 rule**） |
| 識別並清理一次性、不再用的 stale rule | |
| allow-once only 操作由 hook 硬攔截，讓 Claude 主動改走替代路徑 | |

## 設計決策

- **行為規範優先，hook 作硬保底**——SKILL 的 allow-once 清單要求 Claude 主動迴避；PreToolUse hook 是最後攔截防線，不是主防線
- **Session-based staleness**——快照以 session 為單位（每日去重），判斷 stale 用「最近 20 筆快照是否出現」
- **watermark 存本機**——不依賴 workflow-backup 或多機共用設定，`watermark.json` 放在 hook 執行資料夾
- **quote-strip 去誤判**——破壞性 pattern 比對前先剝引號內容。代價是極端情況（危險指令整段塞引號內）會漏擋；因為行為規範才是主防線，這個取捨可接受

### ⚠️ 「allow-once 計次」原理上不可行（v1.2.0 的誠實修正）

原始需求要求「allow once 要能經由 hook 確實攔截到次數然後計次」。**實測驗證後確認做不到**：

> PreToolUse hook 在**權限提示之前**執行，任何 hook 都無法得知使用者按了 allow-once 還是 always-allow。

因此**不做假計次**，改用可行的代理訊號：**「重複出現卻無對應 allow rule 的指令」＝「一直被手動放行」的最佳可觀測近似**。這也是 UserPromptSubmit 那一支 hook 存在的理由。

原始記錄稱此為「本次最重要的誠實修正」。

## 規模（2026-08-23 稽核）

| 層級 | 檔案 | 規則數 |
|---|---|---|
| user-wide | `~/.claude/settings.json` | **115**（watermark 2026-08-23，從 111 升） |
| project-level | `<CLAUDECODE-ROOT>\.claude\settings.local.json` | 約 **312** |
| 合計 | hook-session-start 偵測 | 423 |

**整理目標**：新規則一律寫 user-wide；project-level 僅作為分析來源，不在那裡新增。

## 機制組成

- **`permission-lifecycle` SKILL**：規則生命週期管理
- **`permission-lifecycle-hook`**（`work-script/hooks/permission-lifecycle-hook/`，2026-07-24 起）：SessionStart ＋ PreToolUse ＋ UserPromptSubmit 三支合一
  - **SessionStart**：累積量達門檻提醒審核，watermark 存 `permission-lifecycle-hook/watermark.json`。門檻從舊機制的 20 條改為 **10 條**
  - **PreToolUse**：硬擋危險指令（`rm -rf`、`git reset --hard`、`git push --force` 等），**在 allow-once/always-allow 選項出現前就攔截**
  - **UserPromptSubmit**：偵測「重複出現但沒有對應 allow rule」的指令組合，主動提醒考慮加規則
- **稽核 CLI**：`permission-lifecycle-clean.ps1 -Action <verb>`（10 個 verb，涵蓋讀 log／找 stale／分析／更新 watermark／清 audit flag／讀 whitelist-log／讀 deny-log／加 rule／刪 rule）；支援 `-DryRun` 讓 mutating action 先預覽。完整審核報告用 `analyze-execution-log.ps1`
- **產出的 log 檔**：

| 檔案 | 內容 |
|---|---|
| `execution-log.jsonl` | 所有經過的指令（Job 2） |
| `deny-log.jsonl` | hook 實際擋下的（`{ts, tool, subject, reason}`） |
| `whitelist-log.jsonl` | 命中 destructive 但被白名單放行的 |
| `watermark.json` | 規則數水位 |
- **已刪除的舊機制**（2026-07-24）：`ops-permissions-audit` SKILL、`/permissions-audit` slash command、共用水位檔、`permissions-audit-hook`——本機與 GitHub 副本都已清除，**不再有 `/permissions-audit` 這個觸發指令**

## 規則

### 規則 1：新增時同步兩個檔案

使用者說「加自動允許」時同時寫入本機 `~/.claude/settings.json` 與共用 repo `workflow-backup/settings/global-permissions-allowlist.json`。

**例外**：規則 5 評估後判定「僅本機有意義」的，只寫專案層 `settings.local.json`，不進 global。

**Why**：只寫本機就沒有備份，環境重建時要從頭再加一次。

### 規則 3：對話中反覆授權時主動建議

同一或高度類似的操作在**同一對話中被手動核可 3 次以上**，主動建議加自動允許。使用者說不要 → 同對話不再問同一操作。

判斷「類似」的標準寬鬆一點沒關係（寧可多建議、不要漏）。**時機是在完成當次授權動作之後**，不是在請求授權時（避免打斷正在做的事）。

### 規則 4：寫法偏好——明確而非萬用

**(a) Bash git 操作用 `git -C "<path>" <op>`，不用 `cd "<path>" && git <op>`**——只維護一組，避免規則清單膨脹一倍。遇到 `cd && git` 觸發 prompt 就是提醒改回來。

**(b) 不用範圍過大的 wildcard 換取條目減少**

- ❌ `Bash(git -C "<path>" *)` 一條吃掉所有 git 操作——會放行 `reset --hard`、`push --force`、`branch -D`、`clean -f`
- ✅ 逐條列具體安全操作（status / add -A / commit -m * / push origin main / log* / diff* / fetch* / pull*）
- Wildcard 只用在**內容變異但操作本身安全**的位置（`commit -m *` 只放行訊息變化；`log*`/`diff*` 是唯讀）

**實例**：2026-07-18 整併 workflow-backup git 規則時，18 條 = 9 種操作 × 2 種寫法，評估後只保留 9 條 `git -C` 寫法。

### 規則 5：新增前主動評估實用性與危險性

Claude 在寫入**之前**評估並回報：

**(a) 實用性**——含機密/環境特定識別碼（帳密、內部 IP、SSH 目標）→ 不進 global；一次性指令（如 `Bash(grep -n "特定字串" 特定檔案)`）→ **不值得加規則**，會累積成雜訊。
回報格式：「✅ 通用可進 global / ❌ 僅本機用 settings.local.json / ❌ 一次性建議不加」

**(b) 危險性**——是否涵蓋破壞性操作（`rm -rf`、`sudo`、`push --force`、`reset --hard`、`branch -D`、`clean -f`、全域 `chmod`、`>` 覆寫敏感檔）？wildcard 範圍是否過寬？
回報格式：「✅ 安全 / ⚠️ wildcard 過寬建議收窄為 X / ❌ 涵蓋破壞性操作不建議加」

**決策權在使用者**：Claude 只評估並回報。

**Why**：曾累積 270 條 `settings.local.json` 規則沒審過，很多是一次性的 `grep -n`、`find -name`——按 always allow 的當下沒思考「這條長期有沒有用」。新增時強制評估，從源頭止住雜訊。

### 規則 6：執行前先查有沒有已允許的寫法

執行任何指令前先檢查 `permissions.allow` 有無涵蓋此操作的已允許寫法，有就直接照那個寫法執行，不要換一種功能相同但沒被允許的包裝方式。

**關鍵陷阱（2026-07-18 實例）**：`git -C "<path>" add -A`、`commit -m *`、`push origin main`、`push nas main` 都個別允許，但寫成 `cd "<path>" && git add X && git commit -m "..." && git push origin main` 這種串接，**整串字面比對不會命中任何一條**（每條規則只涵蓋單一操作，不是複合指令）。**git 多步驟要拆成多個獨立 Bash 呼叫，不要用 `&&` 串起來。**

**邊界不變**：破壞性操作永遠不能因為「找到看似類似的已允許規則」就繞過確認——這條只管「同一個安全操作的不同寫法」。

### 規則 9：優先用內建工具，不用 Bash 等效指令

內建工具不需要 Bash permission，也不受 wildcard 安全問題影響（完全不進 shell）。

| 需求 | ❌ 不要用 Bash | ✅ 用內建工具 |
|---|---|---|
| 讀檔內容 | `Bash(cat file)` | `Read` |
| 讀前 N 行 | `Bash(head -N file)` | `Read` with `limit` |
| 讀後 N 行／特定行段 | `Bash(tail -N file)` / `Bash(sed -n 'X,Yp')` | `Read` with `offset` + `limit` |
| 搜尋文字 | `Bash(grep 'pattern' file)` | `Grep` |
| 找檔案 | `Bash(find dir -name '*.md')` | `Glob` |
| Python 一行式 | `Bash(python -c '...')` | 寫到 scratchpad 再執行（narrow rule 已允許） |

**三個好處**：零 permission 問題、結構化輸出（Read 附行號、Grep 支援 output_mode）、效能（不 spawn subprocess）。**這條實質關閉了規則 8 的 8 個高風險 gap。**

### 規則 10：採用固化 script 後清理對應舊規則

| 採用了 script | 可考慮清的舊規則 |
|---|---|
| `skill-manager.ps1` | `Edit/Write(**/SKILL.md)`、`Edit/Write(**/CHANGELOG.md)` |
| `workflow-backup-git.ps1` | 各條 `Bash(git -C "<path>" add -A / commit -m * / push origin main / push nas main / pull* / fetch*)`；**保留** `log*`/`diff*`/`show*`/`status*` 唯讀查詢 |
| `permission-lifecycle-hook` | 無（hook 是 harness 被動觸發，不需 Claude 側規則） |

`global-permissions-allowlist.json`（備份副本）**不隨採用進度清理**，保留完整性供環境重建。

**時機**：第一次為某支 script 清理時，加一則 process log 到 `process-logs/ops/log.md`，標題 `YYYY-MM-DD — script adoption cleanup: <script name>`，記錄移除了哪些規則（貼原文）＋為什麼可移除、保留了哪些看似相關但仍需要的＋理由。

### 規則 8：Wildcard 的目標規格（Target Spec）

**這是規則 5 危險性評估的技術判準。** 所有尾端 wildcard 規則理想上要符合四個安全屬性：

| 代號 | 屬性 | 說明 |
|---|---|---|
| **S1** | 指令分隔字元隔絕 | wildcard 不應涵蓋 `;`、`&&`、`||`、`\|` 之後的內容 |
| **S2** | 重導向隔絕 | 不應涵蓋 `>`、`>>`、`<` 之後的內容 |
| **S3** | 子命令參數隔絕 | 允許工具不代表允許其破壞性參數（`find -delete`、`python -c` 等同無限制 code execution） |
| **S4** | path 邊界 | 含具體路徑的規則，wildcard 不應溢出到別的路徑 |

**現況（2026-07-18 兩階段處理）**：

第一階段加了 12 條尾端 wildcard 到 global。發現 Claude Code Bash 比對是**字面 prefix + wildcard、不解析 shell 語法**——S1、S2 全滅，`find *` / `python -c *` 的 S3 也滅。

第二階段依 spec 修正：**移除 8 條**（改由內建工具承接，見規則 9），**保留 4 條**（`ls *` / `wc *` / `mkdir -p *` / `echo *`）。

**保留 4 條的殘餘風險（明文承認）**：S1、S2 未達成（`Bash(ls foo && rm)`、`Bash(echo x > file)` 仍會匹配）。判斷 acceptable 的理由是這 4 個工具的典型用法不涉及複合指令。**觸發回收條件**：若 audit 或 process log 看到誤用實例，該條立即移除。

**改進方向**：(A) Claude Code 支援 shell-aware 比對；(B) pre-Bash hook 攔截含 shell metacharacter 的複合指令；(C) 改用不含破壞性參數的完整命令；(D) Claude 側自律。**推薦等 A，或先實作 D。**

**邊界**：這 12 條 wildcard 不是規則 5 通過的產物，是繞過規則 5 直接加的**錯誤示範**。明文承認 gap、加入 spec 追蹤，但不 delete 以免 delete/add 震盪。未來新增類似 wildcard **強制先檢查 S1–S4**，不通過的不加。

## Claude 自建產物的 auto-allow

Claude 完全自行建立的檔案/腳本/資料夾（非既有、非使用者撰寫），**在建立當下**就主動加對應的 Edit/Write（若會執行則加 Bash/PowerShell）規則，不要等使用者反覆按 Allow。

規則要**緊貼該產物自己的資料夾**，不擴大到整個磁碟或使用者撰寫的目錄。

**⚠️ `Bash(...)` 與 `PowerShell(...)` 是分開的 permission namespace**——`Bash(*work-script*)` **不涵蓋**同一指令透過 PowerShell 工具執行。若產物會被兩種工具operate，**兩條都要加**。曾在 `work-script\stock-query\` 漏掉，導致 PowerShell 的 BOM 修正指令仍跳提示。

**升級後的慣例**：即使加了 `PowerShell(*work-script*)`，多行指令（`try { ... } catch { }` 包住提及路徑的呼叫）仍會跳提示——substring-wildcard 無法可靠涵蓋所有多行/包裝形式。使用者明確要求停止追打個別 pattern，改在**專案層** `settings.local.json` 直接 blanket-allow 裸工具名（`"PowerShell"`、`"Bash"`），比照更早的裸 `"WebSearch"` 先例。

**precedent**：專案處於「使用者正在積極迭代自建工具」的模式時，**一開始就把 `"Bash"` 和 `"PowerShell"` 兩條專案層裸允許一起加**，不要等第二個工具獨立撞到同一面牆。narrow pattern 值得先試，但同一類指令失敗兩次後就不要再無限期修補。

兩者都需要**重開 Claude Desktop** 才對當前 session 生效。

## 版本演進

### v1.3.0（2026-07-24）— 家用機採用工作機統一版

家用機原本自行發展出一份 SKILL 文件（僅描述 `/permissions-clean` 手動稽核 SOP，內含 **Step 3.5「wildcard 整併建議」**——工作機那份沒有的功能），與工作機經 NAS 傳來的統一版（hook 邏輯＋SOP 合併進單一 SKILL.md）分岔並行。使用者決定改用統一版整份覆蓋，**Step 3.5 wildcard 整併建議功能因此移除**（未來若需要可再補回）。

### 2026-07-27 — sync-mode 路徑抽象化

配合 ClaudeConfig NAS 備份/還原機制 v2.0，所有跨機器同步的文件不再寫死路徑：`<WORK-SCRIPT>\permission-lifecycle\` → `~/.claude/hooks/permission-lifecycle-hook/`（各機器實際值不同）。hook 的 `.ps1` 邏輯不動，因為 v1.5.1 起 `$SCRIPT_DIR` 已改用 `$PSScriptRoot` 自我定位。

### v1.6.0（2026-08-02）— Script Gateway 遷出 ＋ deny-log 觀測管道

**Script Gateway 從未實際觸發過。** 診斷 exec-log 384 筆、`[NO RULE]` 14 條，符合「動態→包 script」的候選為**零**——所有動態 pattern 早已被 asset-governance 前置處理成 `.ps1`／`.exe` 資產，permission-lifecycle 這頭剩下的都是「已是 script 但沒 blanket rule」或「固定 CLI」，加 rule 即可。

判定：「重複操作要不要包成 script」本質是**資產創建**議題，屬於 asset-governance；permission-lifecycle 只該管「已存在的 script／tool 怎麼被 rule 覆蓋」。條文放錯地方，遷出讓職責回歸單一。

**deny-log 的由來**：hook 的硬擋確實有作用（deny JSON 走 stdout 給 harness、Claude 改走替代做法），但**被擋的命令連 execution-log 都沒有**——Job 1 命中後 `exit 0`，Job 2 的記錄程式碼永遠不執行。使用者因此無從得知 hook 是否曾擋過任何東西。加 `deny-log.jsonl` 讓「有沒有擋過」變成可查詢事實。

> 若 deny-log 長期為空，那本身就是實證：這些條列在此工作流上罕見觸發。

### v1.6.1（2026-08-02）— 整理方向規範明文化

**觸發事故**：為解決某台機器拉 TODO 仍跳 allow 的問題而加的 wildcard，被寫進**專案級** `settings.local.json`，只對該 project 生效、其他 project 與其他機器都不受益。

根因有二：SKILL 的「只追蹤 user-level rules」說法已 stale（hook 實際同時讀 user-wide ＋硬編碼的 project 路徑）；SKILL 從未明說「整理結果該寫回哪一層」。

**決策：整理一律寫回 user-wide。** 這條規範放 SKILL 而非 MEMORY，理由是它屬於 SKILL 自身的操作語意（跨使用者、跨機器不變），且 SKILL 透過 git/NAS 自動跨機分發，MEMORY 是 per-machine 不自動跨機。

遺留技術債（明文承認、未清）：hook 裡硬編碼的 project 路徑未改用 `$env:CLAUDE_PROJECT_DIR`；各機器既有的 project-level 舊 rule 需每機各跑一次稽核搬到 user-wide。

### v1.7.0（2026-08-05）— Destructive whitelist 通道

destructive regex 鏈原本唯一的防誤判手段只有「去掉引號」，實際使用中兩類**合法**操作被誤擋：

| 誤擋情境 | 為什麼合法 |
|---|---|
| `rm -rf <scratchpad 路徑>\*` | scratchpad 內清檔本該放行 |
| `git clean -fdX` | 只清 gitignored 檔，相對安全，卻因帶 `-f` 被擋 |

原本只能手動繞開或請使用者親自執行，中斷工作流。

**⚠️ 判斷順序必須是「destructive 先命中，再檢查 whitelist」，不能反過來**——否則 whitelist pattern 會誤放行未被 destructive 抓到的其他命令。

兩條種子條目（v1.7.0 交付即固定）：`scratchpad-cleanup`、`git-clean-gitignored-only`（命令含 `git clean` 且 flag 帶 `X`/`x`）。

設計取捨：whitelist **硬編碼在 hook 頂端陣列、不引外部檔**——減少一層失敗面（外部檔缺或格式錯會讓 hook 靜默 exit 0 但白名單失效，比硬碼難查）。白名單放行的命令**仍走 exec-log**，`whitelist-log.jsonl` 是額外稽核維度不是取代。

### v1.8.0（2026-08-05）— 稽核 SOP 統一 CLI 入口

§C-3 原本列 4-5 段 raw PowerShell 片段，每段都要 agent 手動組，容易 typo、有 PS 5.1 vs pwsh 差異與 CJK 編碼陷阱、且不可測。改為單一 CLI ＋ `-Action <verb>`。

設計取捨：

- **附掛在 SKILL 資料夾，不獨立成 asset-* 家族**——概念接近 `analyze-execution-log.ps1`（agent-invokable helper），讓「SKILL ＋ CLI ＋ hooks」是同一個 unit，共用 `$PSScriptRoot` 與 log/state files
- **不重寫 hook**——hook 是 harness 呼叫、不是使用者呼叫，不需要 CLI wrapper
- **Exit code 語意與 hooks 相反**——hooks 一律 `exit 0`（靜默失敗，失敗不能卡 session）；CLI 一律 `throw`（使用者呼叫，需要看得到失敗訊號）
- **Encoding 硬編碼 UTF-8 no BOM**——用 `[System.IO.File]::WriteAllText` ＋ `UTF8Encoding.new($false)`，避免 PS 預設 `Set-Content` 走 CP950 產出 mojibake（先前已踩過同個坑）
- **所有 mutating action 只碰 user-wide**，不動 project-level

## 踩雷

**quoted vs unquoted path 導致 rule 無法命中（2026-08-23）**
settings.json 有 `PowerShell(& C:\...\script.ps1 *)` 無引號 rule，實際執行路徑有引號（`& "C:\...\script.ps1" -Action <verb>`）→ analyze 顯示 `[NO RULE]` 24 次。修法：額外加一條 quoted 版本。

**`$SCRATCH` 變數導致 scratchpad 清理 whitelist 無法命中**
`SCRATCH="..."; rm -rf "$SCRATCH/subdir"` → hook 在 shell 展開前執行，`$SCRATCH` 不展開 → strip 後無路徑資訊 → deny-log 誤擋。修法：scratchpad 清理改用完整字面路徑，不用變數。

**這台機器沒有可用的 python3**：`python3 -c` 會以 exit code 49 失敗，batch 檔案操作改用 PowerShell。

**描述危險指令的「文件內容」會觸發危險指令攔截器（2026-08-27，連續三次）**

寫 TODO 條目時被 PreToolUse 連擋三次，原因不是要執行危險指令，而是**要寫入的文字內容**含這些字串：

| 觸發字串 | 出現原因 | hook 的解讀 |
|---|---|---|
| robocopy 的 `NP` / `NDL` 參數（帶斜線） | 說明如何降低 log 詳細度 | `Remove-Item` 的路徑 `/NP` |
| git 的移除子指令 | 說明如何停止追蹤檔案 | 破壞性 git 操作 |
| 半形斜線當分隔符（`a / b / c`） | 列舉多個 skill 名稱 | 路徑 `/` |

錯誤訊息形如 `Remove-Item on system path '/NP' is blocked`——但當下根本沒有任何 `Remove-Item`。

**已驗證的 workaround**：先用 Write 工具把內容寫成獨立檔案，再由腳本讀檔插入，避開 hook 對指令字串的掃描。直接把長文字塞進 PowerShell here-string 會被掃到。

這與上面的 quote-strip 誤判是同一類，但**觸發面更廣**：quote-strip 管的是指令內的引號，這個是純粹的文件內容。撰寫任何「關於危險操作的筆記、TODO、SOP」時都會遇到。

## 邊界

- 這些規則只管一般自動允許規則的管理，**不涵蓋破壞性操作**（`push --force`、`reset --hard`、`clean -f`、`branch -D`）——這類**永遠**要跳授權提示，不加自動允許
- 提醒是「建議」不是「執行」，使用者決定即 final，不重複推銷
- 規則 5 的「不通過」不等於拒絕使用者請求——是回報評估後由使用者決定改寫、只加本機、或維持原案

## Relationships

- [[Session Lifecycle System]] — `/close` 觸發 permission-lifecycle 稽核
- [[Claude Tool Rules]] — 路徑格式規則
- [[Claude Workflow Rules]] — Target-Spec 迭代原則（規則 8 即其應用）
