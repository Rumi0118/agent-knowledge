---
title: Memory and Skill System
type: concept
tags: [memory, skill, asset, workflow, management, execute-division, execute-item]
created: 2026-08-20
updated: 2026-09-08
sources:
  - inbox/feedback_use_memory_manager.md
  - inbox/feedback_use_skill_manager.md
  - inbox/feedback_skill_maintenance.md
  - inbox/feedback_skill_placement.md
  - inbox/feedback_skill_taxonomy_check.md
  - inbox/workflow_skill_creation.md
  - inbox/workflow_skill_execution_discipline.md
  - inbox/reference_memory_dir_is_junction_to_workflow_backup.md
  - sources/2026-08-20-002-skill-knowledge-import/asset-set-KNOWLEDGE.md
  - sources/2026-08-20-002-skill-knowledge-import/execute-division-KNOWLEDGE.md
  - sources/2026-08-20-002-skill-knowledge-import/execute-item-KNOWLEDGE.md
status: active
---

## Definition

Claude Code 的持久化知識系統，分為兩層：
- **Memory**：跨對話的行為規範、專案背景、使用者偏好（always-on）
- **Skill**：觸發型、可重複執行的 SOP 程序（on-demand）

## Memory 系統

### 目錄結構

```
<LEGACY-BACKUP-REPO>\memory\     ← 實體位置（git 備份）
  common\<type>_<name>.md                 ← 跨機器通用規則
  home\<type>_<name>.md                   ← 本機專屬知識
  MEMORY.md                               ← 索引檔（自動讀入對話）
```

`~/.claude/projects/C--ClaudeCode/memory/` 是 Windows junction，指向上面的實體位置（不是獨立複本）。

### 何時該存（WHEN）

存 memory 前要通過兩層判斷：**WHEN**（該不該存）＋ **WHERE**（存哪裡）。WHERE 見下方類型表。

**WHEN 的規則**：只有發現是**一直重複使用**的內容，才主動跟使用者確認要不要存，**不要主動存所有內容**，也不要自行判斷直接存。

**Why**：memory 有長度限制，不能什麼都存。

**How to apply**：注意到某個規則、參考資料或流程在對話中反覆出現時，主動問「要不要存進 memory？」，等確認後再存。

### Memory 類型

| 類型 | 用途 | Scope 判斷 |
|---|---|---|
| `feedback` | 使用者給的操作修正/確認 | common（通用行為）/ home（個人習慣） |
| `workflow` | 可重複執行的協作流程 | common |
| ~~`project`~~ | ~~進行中專案背景、技術決策~~ | **2026-08-27 起不再放 memory**——全數移至 repo 根層的 `project/{one-shot,repeatable}/`，見 TAXONOMY R6。理由：memory 跨機參考價值低、預定退場，project 內容獨立存放才不會被連帶帶走 |
| `reference` | 外部系統連線資訊、資源位置 | home（本機路徑/憑證） |

### 操作方式

**新增、修改、部署、列出四類動作一律走 `asset.ps1 -Action memory-*`**（`<WORK-SCRIPT>\asset\asset.ps1`，2026-08-13 起由獨立的 memory 腳本併入此統一入口），不直接 Write/Edit。

| 動作 | Action |
|---|---|
| 新增 | `memory-new -Name <topic-kebab> -Type <t> -Scope <s> -Description <一行> -BodyFile <path>` |
| 修改 body（frontmatter 保留） | `memory-edit -Name -Type -Scope -BodyFile` |
| 部署到本機平鋪目錄 | `memory-deploy [-Scope common\|home]` |
| 列出 | `memory-list [-Scope]` |

Body 一律用 `-BodyFile`（CJK 內容尤其必要），不要塞進 cmdline 參數。

**Why**：直接 Write/Edit 會（1）跳 permission dialog（新路徑）、（2）容易漏更新 `MEMORY.md` 索引、（3）frontmatter 格式（含 `metadata.type`）容易寫錯、（4）common vs home 判斷每次靠記憶。走 script 只需 1 條 auto-allow，索引自動更新，格式由 script 保證。

**Scope 判斷的一句話啟發式**：「這條規則搬到另一台機器還成立嗎？」是 → `common`；否（個人持股、本機路徑、個人習慣）→ `home`。

**不要繞過**：「這次比較急」直接 Write/Edit，`MEMORY.md` 就漏更新，之後找不到這條 memory。script 不支援的操作（移動 scope、重命名）手動處理後**要同步更新 `MEMORY.md`**。

### 命名規則

- 檔名：`<type>_<name_underscored>.md`（例：`project_sikulix_game_automation.md`）
- YAML name：`<type>-<name>`（例：`project-sikulix-game-automation`）
- `-Name` 參數：topic only，不含 type prefix

## Skill 系統

### 目錄結構

```
~/.claude/skills/<name>/
  SKILL.md          ← SOP + 觸發描述（必要）
  CHANGELOG.md      ← 版本記錄（必要）
  KNOWLEDGE.md      ← 背景知識（複雜 skill）
  PURPOSE.md        ← 設計動機（複雜 skill）
  README.md         ← 使用者面向說明（複雜 skill）
```

Claude Code 只掃描 `~/.claude/skills/<name>/SKILL.md`，一層深度，不支援巢狀。

### Skill 分類決策（查 meta-skill-taxonomy § 4）

建立前**必須先查 `meta-skill-taxonomy` § 4 決策程序**，不要直接套用 `meta-create-skill` SOP 而跳過分類。

決策路徑：
1. 需要跨專案分享/版本化管理 → Plugin 容器
2. 觸發型、可重複執行的 SOP → Standalone Skill
3. 需要長時間自主執行/多工具 → Subagent

### Skill 建立 SOP

全程走 `meta-create-skill` SKILL（從 `meta-skill-taxonomy` 決定分類後才呼叫）。

### Skill 維護規則

- 修改 SKILL.md 後必須更新 CHANGELOG.md
- 執行中偏離 SOP 必須告知使用者，偏離是更新 SOP 的訊號（不是靜默習慣）

**放哪個 SKILL 要先判斷**：加內容到 SKILL 前先確認**哪個 SKILL 最適合**，不能只選當下正在編輯的那個。某條規則可能更該屬於另一個 SKILL 的職責，甚至該同時放兩個並做交叉引用。放錯會讓職責邊界模糊、後續難維護。做法：列出候選 SKILL 並說明理由，等使用者確認；若明顯只有一個位置可直接加，但仍要說明為何選它。

**何時該提醒拆分**——判斷標準看**內容性質，不是行數**：

| 需要提醒 | 不需要提醒 |
|---|---|
| 有多個「詳細教學」段落，每段都有完整 code block ＋ 說明 | 行數多但每段都是精簡的 checklist／規則條列 |
| 某段落跟另一個 SKILL 的職責重疊 | 每個段落職責清楚，沒有跨界 |
| 加完後有**超過兩個**完整範例程式碼區塊 | |

符合就提醒並給具體建議（拆到哪個 SKILL、或改為引用）。**Why**：SKILL 過大會拖慢 Write 速度，也讓 SKILL 難維護。

**SKILL／Subagent／Slash command 的新增、修改、部署、刪除、加 CHANGELOG 五類動作一律走 `skill-manager.ps1`**（`<WORK-SCRIPT>\scripts\skill-manager\skill-manager.ps1`），不直接 Write/Edit。

Action：`new-skill` / `new-subagent` / `new-command`、`edit-*`、`add-changelog -Type skill`、`deploy -Type <t> -Name <n>`、`delete`、`list -Type skill|subagent|command`。Body 包成 JSON 從 **stdin** 給 script，不要塞 cmdline。`-Scope shared|local`。

**Why**：直接 Write/Edit 每個新 SKILL 都跳 permission dialog（新路徑、新目錄、新檔），加 wildcard 又太寬帶來安全風險（見 [[Permission Lifecycle]] 規則 8）。走 script 只需 1 條 auto-allow，且命名驗證、frontmatter 建構、CHANGELOG 初始化、跨檔案一致性都固化在裡面，Claude 不會漏步驟或漂移實作。**這是 crystallize-workflow 方法論的第一個應用。**

**SOP 與 script 的分層**：`meta-create-skill` 的 SOP 內容（分類判斷、扁平命名、內容規範）照走不誤——**SOP 是判斷層、script 是固化層**，只有執行步驟改成呼叫 script。

**邊界**：script 有 bug 或缺某個 action 時**halt 通報使用者**，不要繞過去直接寫檔——繞過等於新增下一個技術債。發現缺 action 就問要不要加進 script，**不要「這次先直接 Write，之後再補」**——那個「之後」永遠不會到。也不要為了「這次比較急」繞過：省時正是 script 存在的理由。

### Index SKILL 直接列出原則

**SKILL index 的 tools table 必須直接列所有相關 SKILLs**，不能靠「A 引用 B → B 引用 C」間接方式。

原因：index 使用者查 index 看不到 per-game 細節 SKILLs，要到真正要用才發現需要再找一層——「過一層容易被漏掉」。

已確認適用的 index SKILL：`game-sikulix-index`（v1.3.4 起直接列出 9 個 tools，不再靠間接引用）。

## 知識 Asset（Knowledge Assets）

部分 reference memory 已降格為 pointer，實際內容移至：`~/.claude/knowledge/<name>/`

結構（asset-set v0.4.0 規範）：
```
~/.claude/knowledge/<name>/
  PURPOSE.md    ← scope 與非目標
  CONTENT.md    ← 實際內容
  KNOWLEDGE.md  ← 環境陷阱/補充
```

範例：`reference-cwa-opendata-api`（CWA API key 和 dataset IDs）

## Key Properties

- Memory 是 always-on（每次對話都自動讀入）
- Skill 是 on-demand（使用者觸發或 Claude 識別觸發條件）
- 兩者都有明確的「為什麼記錄這條」的溯源（usually: 踩坑/使用者明確指示）
- 歷史設計背景讓架構累積多年，改進時不必遷就現狀，可從頭重新設計

## Asset-Set 設計原則（KNOWLEDGE 條目）

### verbatim-preserved-intact
asset 的「使用者原話段」逐字保留，不改措辭/刪減冗餘。要修改目的敘述只能動「整理版目的」段，不能動原話。新內容只能 append 到段尾。

### kind 與 class 正交
- **class**：決定部署位置（skills/、commands/、knowledge/ 等）
- **kind**：決定 required files 和 verify 子集（functional / knowledge / ...）
- 兩者不同維度，不要把 kind 概念塞進 class table

### PowerShell script 禁止內嵌 CJK literal
asset-set 附掛的 `.ps1` 內容應為純英文。若 check script 需要 match 使用者語言 heading，用 `\uXXXX` unicode escape（不是 CJK 直接嵌入）；需要掃 CJK 存在時用 `\p{IsCJKUnifiedIdeographs}`。例外情況：加 `# lang-content-required` header + 存為 UTF-8 BOM，讓 `attached-scripts-english` check 跳過這個檔案。此規則 2026-09-08 隨 R 現行版本加嚴為「純 ASCII」（不只 CJK）——PowerShell 5.1 對 BOM-less `.ps1` 用系統 codepage 讀取，任何非 ASCII byte 都可能被靜默誤譯，不只是 CJK 才會踩到。

### USER-PROMPT.md 可依使用者當次明確授權做 batch rename（verbatim-override-per-user-directive）
`USER-PROMPT.md` 原則上逐字保留、不改動不刪減（見上方 `verbatim-preserved-intact`）。但曾發生結構性 rename（例：v0.7.0 把 `PURPOSE.md` 改名 `README.md`）時，使用者明確授權把 `USER-PROMPT.md` 內同名字串一併換掉，含歷史語意反向保留（例如「不需要 README」翻成「不需要 PURPOSE」）。**只有在使用者「當次、明確、逐項」授權時**才能對 `USER-PROMPT.md` 做批次替換，且替換範圍與時間必須留下記錄；無授權時嚴守 verbatim。

## Execute-Division 設計原則（KNOWLEDGE 條目，2026-09-08 補齊）

`execute-division` 是 session-middle 主線流程（Reuse → Plan → Divide → Dispatch → Execute，經 `[[execute-item]]` 落地）。

### execute-item 單一 context 限制
`[[execute-item]]` 同時最多允許一個 active Execution Context（DESIGNING/DESIGNED/IN_PROGRESS/REDESIGNING 四種狀態之一）。對 execute-division 的影響：Divide 階段（本身由 execute-item 驅動）必須先跑到 COMPLETE、context 刪除，Dispatch 階段才能開第一個 per-branch context；Dispatch 底下的分支也要序列化，branch N 的 context 要到 COMPLETE（或 ABORTED）才能開 branch N+1；不得巢狀呼叫 execute-item（single-context invariant 在 load time 強制，第二個並行 context 會被拒絕）。

### PowerShell 5.1 CJK 錨點亂碼（ps1-cjk-anchor-mojibake）
Windows 中文 locale 下，PowerShell 5.1 讀取無 BOM 的 UTF-8 `.ps1` 檔會用 ANSI codepage（Big5）解讀，script 內嵌的 CJK 字串常量因此在執行期亂碼——`$content.Contains('廢除')` 這種比對即使 script 與目標檔案邏輯上都是 UTF-8，仍可靠地失敗（錯誤訊息會出現「Missing anchors: 撱ａ」這種亂碼字樣）。處理方式比照 asset-set 對附掛 `.ps1` 的規則：只用英文識別符/字串/註解，選英文構成的錨點字串（例如用 `migration` 代替「廢除」）；若真的需要比對 CJK，把 script 存成帶 BOM 的 UTF-8，或把錨點清單搬到外部 UTF-8 資料檔用 `-Encoding UTF8` 讀取。

### 避免過早拆分子架構（avoid-premature-sub-architecture）
段落變大時的直覺是拆成下游獨立 SKILL（例如假想的 `execute-dispatch`），但這會疊高維護成本、跨檔案一致性檢查負擔、認知負荷——多數「子方法論」段落其實是同一個 SKILL 的可選分支，不是獨立能力領域。拆分前先問這段能不能就地留在本 SKILL 內當一個章節；經驗法則：章節 ≤ 40 行、沒有獨立版本週期 → 留在原處；只有超過這個門檻**且**有自己的版本節奏才拆。

## Execute-Item 設計原則（KNOWLEDGE 條目，2026-09-08 補齊）

`execute-item` 是 TDD 驅動的執行架構，把 USER-PROMPT + 相關 README 轉成 Execute Items，逐一跑過 Red→Green 直到全綠。以下兩條踩坑記錄的問題**已修復**，保留供未來設計類似機制時參考典型漏洞形狀：

### Coverage 漏洞：空 purposes 繞過覆蓋率檢查（coverage-loophole-empty-purposes，已於 2026-08-15 修復）
早期設計曾發生：design 只把合成內容（例如 `plan-result` 敘述文字）塞進 `purposes[]`，刻意不放 target asset 的 README.md，導致 coverage rule 從中抽不出任何 bullet、覆蓋率「自動滿足」，design 通過但實質沒真的覆蓋任何規則。修法：新增 Target-asset inclusion gate，`items[i].allowed_paths` 找到的 target asset root（含 `README.md`）的內容必須以 snapshot 形式出現在 `purposes[]`，缺席就不得判定 DESIGNED。

### Purpose-gate 加固：從規格文字升級為 hook 硬擋（purpose-gate-hardening，已於 2026-08-15 修復）
Purpose-gate 一開始只是 SKILL.md 裡的規格描述，沒有對應的 hook 實體，agent 可以透過 Bash / Edit / MultiEdit / synthetic source_path / 空內容 / catch exit 0 等多種路徑繞過驗證。修法：建立單一 canonical validator（`validator.ps1` + `hook-pretooluse.ps1` + `config.json`），所有 mutation path 收斂到這裡，fail-closed（任何例外/格式錯誤/缺失/hash 不符一律 DENY），涵蓋 `Set-Content`/`Out-File`/redirection/`[IO.File]::WriteAllText` 等 Bash 內部寫入手法，並用 source_path canonicalize + root containment + hash snapshot 完整性檢查、拒絕 synthetic sentinel 值、terminal state 白名單（僅 COMPLETE/ABORTED）。**注意**：hook 必須額外在 `settings.json` 註冊為 PreToolUse matcher 才會真的生效，這是部署的最後一步，不是寫完 script 就自動啟用。

## Related Concepts

- [[Claude Workflow Rules]] — Skill SOP 遵循紀律
- [[Claude Tool Rules]] — memory-manager 操作細節、工具選擇
- [[Home Infrastructure]] — memory 目錄的 junction 架構

## Sources

workflow_skill_creation.md（指向 meta-create-skill skill）、feedback_use_memory_manager.md（asset.ps1 操作）、feedback_skill_taxonomy_check.md（分類決策）等。
