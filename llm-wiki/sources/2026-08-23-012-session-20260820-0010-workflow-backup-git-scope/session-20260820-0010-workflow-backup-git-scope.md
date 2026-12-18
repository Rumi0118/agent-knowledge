---
title: workflow-backup git add 範圍：只碰自己這次建立的檔案
date: 2026-08-20
cwd: <CLAUDECODE-ROOT>
topics: [git, workflow-backup, wiki-save, scope]
status: raw
---

## §A 關鍵問題

wiki-save 或任何 git 操作時，是否應該把 workflow-backup 裡其他 session 的 unstaged 改動一起 commit？

## §B 結論・決策・解法

- **規則**：每次 git add 只 add 本次 session 自己建立/修改的檔案，其他 session 留在 workflow-backup 的 unstaged 改動一律不碰、不 commit。
- 理由：各 session 有各自的 commit 節奏和 context，代替其他 session 提交會造成混亂。

## §D 踩雷

**wiki-save git add 把其他 session 的 unstaged 改動一起帶入**

觸發條件：`git stash && git pull --rebase && git stash pop` 後，stash pop 還原了其他 session 的 unstaged 改動（如 `skills/game-scheduler/SKILL.md`、`work-script/dropbox-game-bridge/*`）；Claude 在 /close 回報時提議「要不要一起推」

現象：使用者糾正：「別的 session commit 你別管」

修法：每次 git add 只 add 明確列出的本次 session 新建路徑（如 `llm-wiki/inbox/<新檔名>`、`memory/common/<新檔名>`）；stash pop 的其餘改動保持原樣、不提議、不 add
