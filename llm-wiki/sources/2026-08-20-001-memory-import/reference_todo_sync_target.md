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
