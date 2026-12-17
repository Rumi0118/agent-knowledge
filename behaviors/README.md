---
name: behaviors
description: 塑形 agent 行為模式的資產（回覆風格、執行紀律），可搭配 SessionStart hook 自動啟用
---

# behaviors

每個子資料夾是一組行為模式資產。其中的 Skill 部署到 `~/.claude/skills/<名稱>`，Command／Hook 依 agent-framework 的 manifest（`source_subpath: behaviors/...`）部署。

## 任務 → 資產對照

| 任務 | 資產 |
|---|---|
| 讓每則回覆採 QA 工程師視角（先給動作、可驗證步驟、揭露假設與風險） | `qa-execution-mode`（Skill；指令 `/qa-execution-mode` 在其 `commands/`） |

## 尚未收錄

agent-framework manifest 另外指向 `behaviors/qa-execution-mode-sessionstart/` 與 `behaviors/context-overflow-recovery/` 的 hook，目前這台沒有來源檔，尚未放入。
