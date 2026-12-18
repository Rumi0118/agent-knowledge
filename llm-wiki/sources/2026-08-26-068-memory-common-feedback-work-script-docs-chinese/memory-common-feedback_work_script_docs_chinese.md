---
name: feedback-work-script-docs-chinese
description: "work-script 工具文件(README/USAGE/CHANGELOG)一律用繁中撰寫，不要漂移回英文"
metadata:
  type: feedback
---

`work-script/` 底下每個工具的文件（README.md、USAGE.md、CHANGELOG.md 新條目）一律用繁體中文撰寫，不要用英文。程式碼/指令/參數名/檔名/路徑不用翻譯。

**Why：** 2026-07-21 盤點時發現部分工具（`game-log-query` 全部、其餘 6 個工具的 USAGE.md）是英文，使用者明確指出這是不該發生的漂移（"以免你運作又都跳成英文"），要求全部改回中文並固定為慣例。已把這 7 個工具的 USAGE.md 內容併入新建的 README.md 並翻譯成中文（見 [[project_stock_query_tool]] 之外的 work-script 通用工具，非股票查詢專屬）；`game-log-query` 的 CHANGELOG.md 歷史英文條目也已補譯成中文。

**How to apply：** 之後新增或修改 `work-script/<tool>/` 底下的 README.md、USAGE.md（如果還沒併入 README）、CHANGELOG.md 條目時，內容一律寫中文；如果沿用既有英文模板或看到既有英文文件，主動先翻譯再繼續，不要延續英文。既有 CHANGELOG 的歷史條目原則上不回頭改寫（見 [[workflow_target_spec_iteration]] 的迭代精神——但這次是使用者明確要求連歷史內容都翻譯，屬於例外指示，之後預設仍是「新增中文、舊條目不追溯改寫」，除非使用者再次明確要求）。

**額外發現（非本則主題，但同次盤點浮現，值得之後處理）：** `todo-manager` 與 `workflow-backup-git` 這兩個工具，本機 `<WORK-SCRIPT>\` 執行版跟 `workflow-backup\work-script\` 參考副本已經**功能性分岔**（不只是文件語言問題）——`todo-manager` 本機是 v1.4(單一GitHub TODO.md，含 edit action)，workflow-backup 副本卻是 v2.0(GitHub+GitLab雙repo，缺 edit action)；`workflow-backup-git` 的 workflow-backup 副本多一個 `pull` action。需要找時間人工核對決定往哪個方向補齊。
