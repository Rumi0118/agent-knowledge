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
