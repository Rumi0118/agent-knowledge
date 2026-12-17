# todo-google-tasks-sync

TODO.md 與 Google Tasks（Google 待辦事項）雙向同步的 SKILL，並依 `[Claude]`/`[提醒]` 標記把項目路由到對應的 Google Tasks tasklist（真分頁）。

## 功能

- **Push**：TODO.md 新增/完成/取消/編輯 → 自動推到 Google Tasks，並依標記推進正確的 tasklist（`[Claude]`→`<分類>(C)`、`[提醒]`→對應場所清單）
- **Pull**：手機上勾選完成 → 同步回 TODO.md（會跨所有相關 tasklist 查詢，不限單一清單）
- 取消狀態用標題前綴 `[取消] ` 在 Google Tasks 上跟真正完成區分（Google Tasks API 本身沒有「取消」狀態）
- **遷移**：已存在但目前所在 tasklist 跟重新計算的目標不同的未完成項目，自動搬到正確清單（新增+刪除模擬，已完成項目不搬）
- 衝突（兩邊都變了）不自動合併，回報使用者手動決定

## 使用方法

正常情況下不用手動呼叫——`todo-management` 完成一次寫入後會自動觸發 push。想立刻雙向對一次帳，可以說「同步 google tasks」。

```bash
powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\todo-google-tasks-sync\sync.ps1" -Action reconcile
```

首次使用需要先完成 Google Cloud Console 的 OAuth 設定，見 `SKILL.md` §「OAuth 設定」。

## 使用限制

- Tasklist 路由完全依賴 `todo-claude-scope-tag` 算出的標記值，那個 SKILL 沒判斷完成的項目不會被正確路由
- 場所 tasklist 詞彙表封閉在 12 個（見 `todo-claude-scope-tag`），`<分類>(C)` 這一側則會依 `[分類]` 自由文字自動建立，數量不設限
- 遷移只處理未完成項目，已完成/已取消的歷史項目不會被搬動

## 功能範圍

涵蓋：TODO.md ↔ Google Tasks 的狀態/內容同步、tasklist 路由計算、tasklist 自動建立、跨清單遷移。不涵蓋：「哪些項目 Claude 可以處理」「場所值怎麼判斷」是姊妹 SKILL `todo-claude-scope-tag` 的範圍。

## 安裝後必要設定 — CLAUDE.md 確認

本 skill 須加入 `~/.claude/CLAUDE.md` 的自動載入清單才會每 session 生效。
套用到新機器後，agent 必須確認 CLAUDE.md 包含以下一行:
    anthropic-skills:todo-google-tasks-sync
若不存在，加到 CLAUDE.md 的工作模式基準區塊。

## 套用到新機器後（給接手的 agent）

本模式只保證「套進一台機器能運作」。套用到本機後，請先解決本資產與本機既有規範之間的矛盾，
再開始使用——這一步由本機的 agent 接手處理，不由建立端預先解決。

套用到本機後：

1. 確認 `reference_google_tasks_connection.md` 已存在（沒有的話先跑 memory-manager 建立）
2. 完成 `SKILL.md` §「OAuth 設定」的手動步驟（每台機器各自的 `client_secret.json`/`token.json`，`tasks` scope 已涵蓋 tasklist 讀寫不用額外授權）
3. 確認 `workflow-backup/todo-google-tasks-sync-state.json` 存在且是最新版（`git pull`）
4. **場所詞彙表是綁定原帳號既有 tasklist 名稱的**，換帳號套用時要先查證該帳號實際的 tasklist 清單（呼叫 `GET https://tasks.googleapis.com/tasks/v1/users/@me/lists`），不可原封不動照搬

## 相關資產

- `todo-management`（TODO.md 格式與讀寫流程）
- `todo-claude-scope-tag`（`[Claude]`/`[提醒]` 標記與場所判斷，本 SKILL 的路由依據）
