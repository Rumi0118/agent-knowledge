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
