---
title: Session Lifecycle System
type: concept
tags: [workflow, session, delegation, start-mission, close]
created: 2026-08-20
updated: 2026-08-20
sources:
  - inbox/start-mission-PURPOSE.md
  - inbox/start-mission-KNOWLEDGE.md
  - inbox/delegation-enhance-PURPOSE.md
  - inbox/delegation-enhance-KNOWLEDGE.md
  - inbox/delegation-maintenance-PURPOSE.md
  - inbox/delegation-maintenance-KNOWLEDGE.md
  - inbox/execute-item-PURPOSE.md
  - inbox/execute-item-KNOWLEDGE.md
  - inbox/execute-division-KNOWLEDGE.md
  - sources/2026-08-22-003-session-20260822-0000-llm-wiki-setup/session-20260822-0000-llm-wiki-setup.md
updated: 2026-08-22
status: active
---

## Definition

Claude Code session 的三段生命週期架構（2026-08-10 重構自舊 work-mode v2.4.0）：

```
/start-mission → [中段] delegation-planning → /close
     開頭              執行               收尾+稽核
```

每段各自獨立，不嵌套。

## 三段架構

### 開頭：start-mission

**觸發語**：`/start-mission` / `start mission` / `開始任務`（舊語 `啟用工作模式`/`work mode`/`開工`/`/start` 永久停用）

**職責**：
1. 載入 `delegation-planning` SKILL
2. 探查 permission-lifecycle 稽核狀態
3. 輸出四行入口回報

```
任務啟動 ON
  中段主線：delegation-planning <✓ | ✗ 未安裝>
  權限稽核：<有 N 筆待稽核 | 無 | 無法讀取>
  收尾：完成後請呼叫 /close
```

**不做**：任何中段執行決策、持續每輪注入（舊 work-mode 的 12 行 routing table 已全部移除）

### 中段：delegation-planning

原 `workflow-orchestrator` 改名而來。負責中段任務規劃與派工，不在 start-mission 範疇內。

### 收尾：/close

收尾稽核、delegation-enhance 審查、delegation-maintenance 改善動作，全部統一在 `/close` 處理。

## 稽核層（delegation-enhance）

**職責**：對一段已完成工作做一次 audit，找出：
- 重複派工可以固化的地方
- Cost mismatch（大砲打小鳥 / 應派沒派）
- 值得自動化的重複動作
- 值得沉澱的知識
- 既有資產可以擴充/合併/退役
- 結果與預期的落差及原因

**輸出格式**：固定三段 `問題 → 原因 → 建議怎麼改`

**嚴格界線**：delegation-enhance **只輸出建議，不動手改**。實作動作交棒給 `delegation-maintenance`。

## 實作層（delegation-maintenance）

接收 delegation-enhance 的建議，實際修改 SKILL / 腳本 / INDEX / asset.ps1。

## 執行紀律：execute-item（TDD Red → Green）

`execute-item` SKILL 提供 TDD 驅動的執行框架，在 delegation-planning 中段使用：

**核心規則：**
- 每個 Execute Item 描述「WHAT MUST BE TRUE」（不描述 HOW）
- 每個 item 有獨立可跑的 verification（test / script / command / inspection / agent / file-check）
- **Red-first invariant**：任何 item 進入 GREEN 前必須先出現過 RED；沒 RED 直接 GREEN = verification 沒有 discriminating power
- **一次只推進一個 item**：`current_item` GREEN 才能前進到下一個，不允許批次實作再批次 verify
- Execute Items 只服務本次 execution（不是 Skill 的永久 checklist）

**Context 管理：**
- 執行狀態記錄在 `~/.claude/executions/<execution_id>.json`
- 所有 items GREEN 且滿足 red-first invariant → COMPLETE
- 完成或中止後 context 檔刪除，`~/.claude/executions/_audit.log` 留 hash-only 稽核記錄

**邊界機制：**
- PreToolUse hook 對 write 類工具強制 `current_item.allowed_paths` 邊界（防 cross-item leakage）
- read-only 工具不受限

**PURPOSE 覆蓋規則（design 前必讀）：**
從所有 `purposes[]` 的 PURPOSE.md body 抽出所有單行 bullet，**每條 bullet 都必須至少對應到一個 item 的 `covers[]`**——無 skip，無 bypass，少一條即為 design 未完成。

## SessionStart Hooks（settings.json，2026-08-22 現況）

| # | Hook | 功能 |
|---|---|---|
| 1 | `permission-lifecycle/hook-session-start.ps1` | permission audit watermark 探查 |
| 2 | `work-script/hooks/memory-index-size-hook/check-memory-index-size.ps1` | MEMORY.md index 大小檢查 |
| 3 | `hooks/auto-load-qa-mode/hook-session-start.ps1` | 自動載入 qa-execution-mode SKILL |
| 4 | `hooks/llm-wiki-pull/hook-session-start.ps1` | 背景 `git pull --ff-only` workflow-backup（含 llm-wiki）|

hook #4 使用 `Start-Job` 非阻塞；`--ff-only` 確保不自動 merge；失敗（SSH/NAS 問題）靜默忽略。

## Key Properties

- 只在 Claude Code CLI surface 有效（Cowork 無 hook 機制，slash command 仍可手動觸發但無自動化加速）
- Hook 是可選的（未安裝時手動執行三步啟動程序即可）
- Hook script 內部全英文（PowerShell 5.1 CP950 環境不寫 CJK，見 [[Claude Tool Rules]]）
- 測試 hook 時不能用 PowerShell pipe 餵 CJK（會被 console codepage 吃掉），改用 cmd 檔案重導向

## 舊系統沿革

| 舊名稱 | 新名稱 | 變化 |
|---|---|---|
| `work-mode` | `start-mission` | 責任縮到只剩「開頭」，v1.0.0 起算 |
| `workflow-orchestrator` | `delegation-planning` | 改名，繼承版本號 |
| `delegation-enhance` 未拆分 | `delegation-enhance` + `delegation-maintenance` | 判斷層/實作層拆開 |

## Relationships

- [[Claude Workflow Rules]] — 相關的確認/回溯審查工作流程
- [[Permission Lifecycle]] — 收尾時的稽核對象
- [[Memory and Skill System]] — SKILL 建立/管理規則

## Notes

使用者明確表示不要做成「很完整的企業級 workflow platform」——Proposal/Approval/phase management/metadata 等重量級 governance 都不要。
