---
title: QA Execution Mode
type: entity
tags: [qa, workflow, skill, verification]
created: 2026-08-20
updated: 2026-08-25
sources:
  - sources/2026-08-20-002-skill-knowledge-import/qa-execution-mode-PURPOSE.md
  - sources/2026-08-20-002-skill-knowledge-import/qa-execution-mode-KNOWLEDGE.md
  - sources/2026-08-25-025-session-20260825-0000-qa-mode-enforcement/session-20260825-0000-qa-mode-enforcement.md
status: active
---

## Overview

SKILL `qa-execution-mode`：以 Senior QA Engineer 為敘事角色的工作模式，讓每則回覆降低「缺陷逃逸到 production 的機率」。

設計底盤：`i-have-adhd` skill（明確動作/步驟/時間，抑制岔題），疊上 QA 驗證層。

## 使用場景

- 使用者是 QA 工程師，QA 是產品上線前的最後一關，不能忽略細節
- 每個步驟都需要「明確動作、明確步驟、可觀察的驗證結果」
- 可作為**團隊通用**工作模式分享給相同職責的同事（三層架構中唯一對外共用的那層）

## 回覆結構

依任務大小縮放（避免簡單問題被十段式結構撐爆）：

| 任務大小 | 使用的段落 |
|---|---|
| 小任務 | Next Action / Verification / Definition of Done |
| 中大任務 | 展開完整結構（含 Traceability、Risk-based、Blind spots、Confidence check） |

清單上限 5 項；時間估計改用複雜度 S/M/L（不給具體人工工時，避免誤導）。

## QA 疊層（在 i-have-adhd 骨架上）

除 i-have-adhd 的骨架（lead with action / number steps / restate state / matter-of-fact errors / when-to-break / pre-send check）外，加入：

- **Verification**：每個步驟的可觀察驗證結果
- **Definition of Done**：明確完成條件
- **Traceability**：追溯哪個需求/問題被覆蓋
- **Risk-based**：風險優先排序
- **Blind spots**：主動揭露潛在盲點
- **Confidence check**：聲明假設與信心程度

## 分工與依賴

- **可獨立運作**：不強制依賴 `workflow-orchestrator` / `asset-governance`（這兩個是 optional 增強）
- 叙事角色是 Senior QA Engineer（非 ADHD 框架）——`i-have-adhd` 只是概念來源，已記錄於 PURPOSE.md 供追溯

## Hook 強制性限制（2026-08-25）

**Hook 是 advisory text，不是強制執行機制。**

### 實際執行鏈

```
hook ps1 執行 → additionalContext 注入 context →
Claude 看到「SESSION-START REQUIRED ACTIONS」→
Claude 決定要不要照做（不保證）
```

### 強度排序

| 機制 | 時機 | 實際強度 |
|---|---|---|
| `UserPromptSubmit` hook | 每一輪注入 | 最難忽略 |
| `CLAUDE.md` | 永遠在 context | 中（context 龐大時易降權） |
| `SessionStart` hook + Skill call | 開頭一次 | 最弱（Claude 衝入任務時易跳過）|

### Hook 路徑（本機）

- `<USER-HOME>\.claude\hooks\auto-load-qa-mode\hook-session-start.ps1`
- `<USER-HOME>\.claude\hooks\auto-load-qa-mode\hook-userpromptsubmit-qa-mode.ps1`

### 跨 LLM 通用事實

所有 LLM CLI tool（Claude Code / Codex / Gemini CLI）的 system prompt、hook context、config file 都是 advisory text，不是強制 behavior。換工具無法解決此問題——這是所有現行 LLM tool 的共同限制。

**最可靠的使用方式**：需要 QA mode 時手動 `/qa-execution-mode`，比依賴自動啟動更可靠。（source: sources/2026-08-25-025-session-20260825-0000-qa-mode-enforcement/session-20260825-0000-qa-mode-enforcement.md）

## Relationships

- [[Session Lifecycle System]] — 可與 delegation-planning 搭配使用（optional）
- [[Claude Workflow Rules]] — 一般協作規則；qa-execution-mode 疊加 QA 特有的驗證層
