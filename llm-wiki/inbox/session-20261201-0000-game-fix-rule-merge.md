---
title: game-fix 規則整併、跨專案 item 搬移、提問前 initiative 自檢
date: 2026-12-01
cwd: <LEGACY-BACKUP-REPO>\project\repeatable\game-automation\game-fix
topics: [game-fix, initiative, simply-check, rules]
status: raw
---

## §A 關鍵問題
整理 `/game-fix` 與 `/game-log-review` 的規則，並讓「提問前先用 /initiative 審核自己的修法」成為固定動作。

## §B 結論・決策・解法
- 2026-12-01 規則整併：舊 17 併入 13、舊 18 的 XxxNew 併入 6、舊 14 併入 8(c)。編號不重排，現缺 5、9、14、17。各專案 `runtime/OPERATION-DETAILS.md` 與 `agent/AGENT.md` 的舊號引用已更新，歷史紀錄保留舊號。
- 2026-12-01 規則 2 新增：掃描到歸屬其他專案的 item，搬到負責專案的 `items/`。`/game-log-review` 規則 8 同步（`SPEC-game-log-review.md` 與兩份 `commands/game-log-review.md`）。
- 2026-12-01 提問前自檢：採候選 B，SKILL.md 積極度通則時點改為「開工前、每次 `AskUserQuestion` 提問前、收尾前」；未在規則 12⑥ 複製內容。SPEC-game-fix §1.5 同步，出處指 requirements-raw.md 530-538、584-588。
- simply-check 結果：兩次都先 no 後 yes（unsourced SPEC 限制刪除、§1.5 出處欄修正）；最後 `simply-1 | yes`。
- 詳細記錄：`project/repeatable/game-automation/game-fix/items/todo-ask-before-initiative-audit-of-fix-20261201.md`。

## §C 長期事實
- `~/.claude/skills/game-fix` 與 `workflow-backup/skills/game-fix` 是同一檔（inode 相同）；`~/.claude/commands/*.md` 與 `workflow-backup/commands/*.md` 是兩份獨立副本，要手動同步。
- 提問前自檢沒有硬性攔截，靠 agent 自己做；確認事件是下次 `--all` 的 AskUserQuestion 前實際有跑 /initiative。

## §D 踩雷
- 長 session 壓縮 → 系統附回先前載入的 skill 全文 → 附回的是載入當時的舊版（game-fix 只到規則 14，沒有 15–18）→ 提問前要重讀 /initiative 與 SKILL.md，不要憑記憶。
- 規格表出處欄寫「末段」這類模糊位置 → simply-check 判 no → 要寫 requirements-raw.md 具體行號。
- bash 的 `python` 是 Microsoft Store stub → 改用 Edit 或 sed。
