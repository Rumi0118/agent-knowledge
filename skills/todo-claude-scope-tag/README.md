# todo-claude-scope-tag

在 `todo-management` 的 TODO 項目上標示「Claude 可處理」vs「純現實提醒」的 SKILL，並為 `[提醒]` 項目額外標示場所（供 `todo-google-tasks-sync` 做真實 Google Tasks 分頁路由）。

## 功能

- 新增 TODO 項目時，額外判斷這件事屬於 `[Claude]`（可處理/協助，分類欄位填主題）還是 `[提醒]`（純現實提醒，分類欄位改填場所，從 12 個封閉詞彙選）
- 列表時可依標記或場所篩選只看某一類
- 提供一次性回填流程，讓使用者選擇要不要幫舊項目補標記（僅限未完成項目）

## 使用方法

正常情況下不用手動呼叫——`todo-management` 新增流程會自動一併判斷。想篩選列表，直接說「列出 Claude 可以處理的」「列出現實提醒」或「列出客廳的」。想回填舊項目，說「幫我標一下舊的 TODO」。

## 使用限制

- 場所詞彙表封閉在 12 個值（機車汽車、前陽台、客廳、魚缸、書桌、3D列印、房間、浴室、廚房、後陽台、想買、待處理），來源是使用者 Google Tasks 帳號既有的場所命名 tasklist，不因單一項目新增新值
- 依賴 `todo-management` 提供 TODO.md 讀寫流程，本身不重複定義新增/完成/取消/編輯規則
- 判斷結果（分類 or 場所）是 `todo-google-tasks-sync` 計算 tasklist 路由的唯一依據，兩份 SKILL 格式須保持同步

## 功能範圍

只做「Claude/提醒」標記 + 場所判斷與篩選。涵蓋：判斷規則、封閉詞彙表、列表篩選、既有項目回填流程。不涵蓋：TODO.md 格式規則、新增/完成/取消/編輯流程本身（屬於 `todo-management`）；同步到 Google Tasks、tasklist 實際建立與路由（屬於姊妹 SKILL `todo-google-tasks-sync`）。

## 安裝後必要設定 — CLAUDE.md 確認

本 skill 須加入 `~/.claude/CLAUDE.md` 的自動載入清單才會每 session 生效。
套用到新機器後，agent 必須確認 CLAUDE.md 包含以下一行:
    anthropic-skills:todo-claude-scope-tag
若不存在，加到 CLAUDE.md 的工作模式基準區塊。

## 套用到新機器後（給接手的 agent）

本模式只保證「套進一台機器能運作」。套用到本機後，請先解決本資產與本機既有規範之間的矛盾，
再開始使用——這一步由本機的 agent 接手處理，不由建立端預先解決。

**特別注意**：場所詞彙表（12 值）是綁定「這個 Google 帳號既有的 tasklist 名稱」，不是通用預設值。套用到新機器/新帳號時，agent 必須先查證該帳號實際的 Google Tasks tasklist 清單，重新確認詞彙表是否適用，不可原封不動照搬。

## 相關資產

- `todo-management`（TODO.md 格式與讀寫流程）
- `todo-google-tasks-sync`（Google Tasks 雙向同步、tasklist 路由與遷移）
