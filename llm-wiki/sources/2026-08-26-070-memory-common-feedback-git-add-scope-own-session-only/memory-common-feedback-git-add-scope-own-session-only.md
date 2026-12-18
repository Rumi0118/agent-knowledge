---
name: feedback-git-add-scope-own-session-only
description: git add 範圍只限本次 session 自己建立的檔案，不碰其他 session 的 unstaged 改動
metadata: 
  node_type: memory
  type: feedback
  originSessionId: d90d0079-f7e8-4d19-ad01-226735ffc38d
  modified: 2026-08-23T14:31:34.374Z
---

wiki-save 或任何 git 操作時，只 add 本次 session 明確建立/修改的檔案路徑。

**Why:** workflow-backup 裡常有其他 session 留下的 unstaged 改動（stash pop 還原後可見），代替其他 session commit 會打亂各自的節奏和 context。使用者明確糾正：「別的 session commit 你別管」。

**How to apply:** 每次 git add 列出明確的檔名（如 `llm-wiki/inbox/<新檔名>`），不使用 `git add -A` 或 `.`；看到 stash pop 帶出的其他改動一律忽略，不提議一起推。
