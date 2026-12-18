---
title: NAS hooks/update 規則 I-1-1 假陽性修復 + d14018d 真違規現況確認
date: 2026-09-10
cwd: <LEGACY-BACKUP-REPO>
topics: [nas-hook, contract-i1, backup-system, git-concurrency]
status: raw
---

## §A 關鍵問題

NAS `hooks/update` 的 I-1 規則 1（Contract 必須先於 Evidence）連續回報兩個被擋案例；本次 session 獨立查證，確認一個是 hook 邏輯 bug（已修好部署）、另一個是真違規（`d14018d`，維持現狀）——事後才發現已有專案完整記錄同一事故。

## §B 結論・決策・解法

- 規則 I-1-1 的 `EARLIER=$(git rev-list "$OLDREV".."$COMMIT" -- "$PLAN_MD" | tail -n +2)` 在「此 commit 本身不碰 `$PLAN_MD`」的常見情況下會誤刪唯一一行早期 Contract commit，造成假陽性 REFUSE。已改用 `PARENT=$(git rev-parse "$COMMIT^")` 後查 `"$OLDREV".."$PARENT"` range 修好，靠 range 建構本身排除自我匹配，不需要 tail 字串處理。已部署到 `<NAS-WORK-SHARE>\claude-workflow-backup.git\hooks\update`（commit `307547e`，備份見 `settings/nas-hooks-backup/update.bak-20260909`）。
- `d14018d`（"拆解 sikulix-game-automation" commit）把新 plan `game-wait-click-fail-reduction` 的 `## Contract` 檔跟它的 `evidence/` 檔綁在同一個 commit——這是**真違規**，不是 hook bug，NAS 判定 REFUSE 是對的。此 commit 已在 GitHub origin 上（`local==origin` 完全同步），只有 NAS 落後（截至 2026-09-10 落後 24 個 commit）。使用者 2026-09-09 決定「今天先不管」，2026-09-10 再問一次時維持同一決定不處理。
- 詳細現況、已準備好的 `tmp-split`／`backup-pre-split-54db8c5` 修復分支、跟這次 hook bug 修復的完整記錄都在 [[Backup System]]（`project/repeatable/asset-maintain/backup-maintain/`，commit `8778f3f`、`92b7477`）——**之後再遇到 NAS push 被擋，先讀這個專案，不要重新查證**。

## §C 長期事實

- `workflow-backup-git.ps1 -Action commit-push` 內部用 `git pull --rebase --autostash`。高並發工作區下，這一步曾在自動回放 stash 時衝突失敗（"applying them resulted in conflicts"），把其他 session 的未提交 WIP 卡進 `stash@{0}` 沒回到工作區，`git status` 一度顯示那些檔案完全乾淨（看起來像 WIP 消失）。手動 `git stash pop stash@{0}` 後成功復原，確認沒有真的遺失內容。
- NAS hook 目前是「兩個歷史 bug 都已修好」的狀態：2026-08-30 修的是 Contract 段抽取用 awk range 的 bug（commit `1108a10`），這次修的是 EARLIER 判定用 rev-list tail 的 bug（commit `307547e`）——同一份 hook、不同段落的獨立問題。

## §D 踩雷

觸發條件：跨 session 訊息回報「NAS push 被 I-1 擋」→ 現象：直接動手獨立查證（讀 hook 原始碼、寫測試 harness），沒有先 `Glob project/repeatable/asset-maintain/backup-maintain/` → 修法：這類問題應該先查這個專案（`INDEX.md` 開宗明義說這就是它存在的目的），這次繞了一圈才發現已有完整記錄，還重複問了使用者一次已經在 2026-09-09 決定過的事。

觸發條件：`workflow-backup-git.ps1 commit-push` 在高並發工作區執行 → 現象：`git pull --rebase --autostash` 自動回放 stash 失敗，別的 session 未提交的檔案短暫從工作區消失 → 修法：`git stash list` 確認多出一個 autostash entry，`git stash pop stash@{0}` 手動回放，套用前後用 `git status` 核對內容有沒有真的復原（本次是安全的：唯一一個看起來「無變化」的檔案，核對後是對方 session 自己已經把同樣內容 commit 上 origin，不是遺失）。
