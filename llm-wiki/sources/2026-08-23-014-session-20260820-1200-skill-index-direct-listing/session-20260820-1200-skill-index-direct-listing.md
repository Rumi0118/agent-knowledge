---
title: game-automation-ops SKILL 建立、game-sikulix-index 英文化 + tools table 補齊
date: 2026-08-20
cwd: <CLAUDECODE-ROOT>
topics: [game-automation, skill-management, asset-set, sikulix]
status: raw
---

## §A 關鍵問題

建立 game-automation-ops SKILL（TODO #2）並整合 SikuliX 截圖命名 SOP（TODO #18）；同時將 game-sikulix-index SKILL.md 全文翻成英文並補齊 tools table 缺漏的 per-game SKILLs。

---

## §B 結論・決策・解法

- **TODO #2 + #18 完成**（2026-08-20，commit `ef5575b`）
  - `game-automation-ops` SKILL 內容：排程診斷 SOP（D:\GF2.txt 1秒判讀）、bat 修復 checklist（`cd /d` + 完整路徑）、finish semaphore 識別（`<Project>_<Project>_<date>_Log.txt`，Project 名重複兩次）、per-game known issues（Nikke/GF2）、SikuliX 截圖命名 SOP
  - 截圖命名規則定案：`<game>-<element>.png`（全小寫連字號，不含 flow 名稱）；不一次批量改名，維護時逐步改；commit 格式 `rename: <game> <old> -> <new>`
  - 詳見 `[[game-automation-ops]]`（KNOWLEDGE INDEX 含 5 個 slugs）

- **game-sikulix-index 更新**（v1.3.3 → v1.3.4，commit `c4193ae`）
  - SKILL.md 全文從中文翻成英文（asset-set#17 要求）
  - 補建 USER-PROMPT.md + KNOWLEDGE.md（原本缺這兩個 asset-set 必要檔）
  - README 改為 flat bullet 格式（asset-set#10 要求）
  - tools table 從 7 個補至 9 個，新增 `game-sikulix-nikke` + `game-sikulix-gf2`

- **execute-division 驗證**：Branch 1（game-automation-ops，8 items）+ Branch 2（game-sikulix-index，8 items）全 GREEN；audit log 寫至 `~/.claude/executions/_audit.log`

---

## §C 長期事實

- `game-sikulix-index` 現為 v1.3.4，Available Tools 共 9 個：game-automation-ops / game-sikulix-nikke / game-sikulix-gf2 / game-sikulix-run-validate / game-sikulix-screen-capture / game-sikulix-template-recapture / game-sikulix-nikke-limited-event-recapture / game-log-bridge / game-scheduler-index
- SikuliX 截圖命名 SOP 收錄於 `game-automation-ops` KNOWLEDGE.md（slug: `screenshot-naming-convention`）
- game-sikulix-nikke（v0.2.0）和 game-sikulix-gf2（v0.1.0）各含 KNOWLEDGE INDEX + 逐函式 CODE INDEX（分別 1321 行 / 756 行）

---

## §D 踩雷

**SKILL index 直接列出原則**
- 觸發條件：在 index SKILL 的 tools table 裡只列「入口 SKILL」，讓 per-game 細節 SKILL 藏在那個入口 SKILL 的段落裡（`[[slug]]` 間接引用）
- 現象：使用者查 index 時看不到 per-game SKILLs，等到真正要用才發現需要多找一層
- 修法：index SKILL 的 tools table 必須直接列所有相關 SKILLs，不能靠「A 引用 B → B 引用 C」這種間接方式；「過一層容易被漏掉」——使用者語

**asset-set SKILL.md 語言規則 + PS1 CJK literal**
- 觸發條件：game-sikulix-index SKILL.md 全是中文，建 check script 時直接寫 `[一-鿿]` 字元範圍當 regex
- 現象：CP950/Big5 環境 PS1 parse 失敗，`\p{IsCJKUnifiedIdeographs}` 測試也無法正常比對 CJK 字面量
- 修法：check script 一律用 `\p{IsCJKUnifiedIdeographs}` ASCII property name；SKILL.md 本身翻成英文（符合 asset-set#17）

**asset-set 必要檔缺漏不報錯**
- 觸發條件：game-sikulix-index 建立時只有 README.md + SKILL.md，USER-PROMPT.md + KNOWLEDGE.md 沒建
- 現象：系統不會主動警告，execute-item check script 才在 item-001 RED 爆出
- 修法：建 skill 時依 asset-set 四檔清單一次建齊；USER-PROMPT.md 空白可接受但檔案必須存在
