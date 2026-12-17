---
name: todo-google-tasks-sync
description: Use when TODO.md and Google Tasks need syncing in either direction, or when items landed in the wrong Google Tasks list and need migrating. Routing is driven by the [Claude] / [提醒] tag on each item.
---

# todo-google-tasks-sync

## 觸發條件

- **自動**：`todo-management` 完成一次新增/完成/取消/編輯流程、寫回 TODO.md 之後，若本 SKILL 已部署，接著呼叫 `sync.ps1 -Action push`
- **手動**：使用者說「同步 google tasks」/「跟 google tasks 對一下」→ 呼叫 `sync.ps1 -Action reconcile`（push + pull 都做一次）
- **列表前**：`todo-management` 列表流程執行前，建議先呼叫 `sync.ps1 -Action pull`，讓顯示的是手機上最新勾選狀態；來不及同步不阻塞列表本身，下次自動觸發時機補上即可

---

## 依賴

- TODO.md 格式定義：`[[todo-management]]`（本 SKILL 不重複定義格式規則，只講同步邏輯）
- 連線資訊：`[[reference-google-tasks-connection]]`
- **上游依賴**：`[[todo-claude-scope-tag]]`——每個項目的 `[Claude]`/`[提醒]` 標記與第一個括號的值（分類 or 場所）是本 SKILL 計算 tasklist 路由的唯一依據，必須先由那個 SKILL 判斷完成
- 腳本本體：`<WORK-SCRIPT>\todo-google-tasks-sync\sync.ps1`
- 同步狀態檔：`<LEGACY-BACKUP-REPO>\todo-google-tasks-sync-state.json`（git 追蹤，跨機共用）

---

## 欄位對應

| Google Tasks | TODO.md | 說明 |
|---|---|---|
| Title | `[分類/場所] 摘要`（整段，含前綴） | 不拆開 |
| Notes | `原文：` 縮排區塊內容 | 去除縮排 |
| Status `needsAction` | `- [ ]` | |
| Status `completed`，標題不變 | `- [x]` + `：YYYY-MM-DD 完成。` | |
| Status `completed`，標題加 `[取消] ` 前綴 | `- [x]` + `：YYYY-MM-DD 取消。` | Google Tasks 無「取消」狀態，用標題前綴區分 |

---

## Tasklist 路由規則（v1.1.0 起）

每個項目依 `todo-claude-scope-tag` 判斷出的標記，推進**對應的 Google Tasks tasklist（真分頁）**，不再固定推 `@default`：

| 項目類型 | 目標 tasklist | 名稱/取得方式 |
|---|---|---|
| `[Claude]` | `<分類>(C)` | 例：`遊戲點擊 (C)`、`maintenance (C)`。命名規則：分類值 + 一個空格 + `(C)` |
| `[提醒]`，場所 = `待處理` | 帳號的特殊預設清單 | 直接用 tasklist ID `@default`，不查名稱 |
| `[提醒]`，場所 = 其他 11 值（機車汽車/前陽台/客廳/魚缸/書桌/3D列印/房間/浴室/廚房/後陽台/想買） | 同名既有 tasklist | 依標題文字查找 |

**取得或建立 tasklist（`Get-OrCreateTaskList`，sync.ps1 內函式）**：
1. 呼叫 `GET https://tasks.googleapis.com/tasks/v1/users/@me/lists` 取得帳號所有 tasklist，快取在單次執行內（避免重複打 API）
2. 依標題文字精確比對；找到 → 回傳其 `id`
3. 找不到 → 呼叫 `POST https://tasks.googleapis.com/tasks/v1/users/@me/lists` body `{"title": "<名稱>"}` 建立，回傳新 `id`
4. `待處理`/預設場所不用查找，直接回傳字面值 `@default`

---

## 同步狀態檔格式

`todo-google-tasks-sync-state.json`，陣列，每筆：

```json
{
  "googleTaskId": "abc123",
  "taskListId": "xyz789",
  "dateHeading": "2026-07-24",
  "titleSnapshot": "[分類/場所] 摘要",
  "lastSyncedStatus": "needsAction"
}
```

`taskListId`（v1.1.0 新增欄位）記錄這筆任務目前所在的 tasklist。每次 push/pull 成功後更新對應筆的 `titleSnapshot`/`lastSyncedStatus`/`taskListId`。新項目 push 成功後新增一筆。

---

## Push 流程（TODO.md → Google Tasks）

1. 讀 TODO.md 目前內容 + state 檔
2. 對每個 TODO.md 項目，依上方路由規則算出目標 `taskListId`
3. 逐一比對 TODO.md 裡的項目跟 state 檔：
   - state 裡找不到對應（`dateHeading` + `titleSnapshot` 前身都比不上）→ 視為新項目 → 在算出的目標 tasklist 呼叫 `tasks.insert`，寫入 state（含 `taskListId`）
   - state 裡有，且 `entry.taskListId` 跟這次算出的目標 `taskListId` **不同** → **觸發遷移**（見下方「已存在項目的清單遷移」）
   - state 裡有，`taskListId` 相同，但 TODO.md 狀態/標題變了 → 在原 tasklist 呼叫 `tasks.patch`，更新 state
   - state 裡有，狀態/清單都沒變 → 略過
4. 完成/取消的標題前綴依欄位對應表處理

### 已存在項目的清單遷移

Google Tasks API **沒有**跨 tasklist 搬移任務的端點，用「新增+刪除」模擬：
1. 在新的 `taskListId` 呼叫 `POST https://tasks.googleapis.com/tasks/v1/lists/{newTaskListId}/tasks` 建立一筆內容相同的任務，取得新 `googleTaskId`
2. 在舊的 `taskListId` 呼叫 `DELETE https://tasks.googleapis.com/tasks/v1/lists/{oldTaskListId}/tasks/{oldGoogleTaskId}` 刪除原本那筆
3. 更新 state 該筆的 `googleTaskId`/`taskListId` 為新值

**範圍限制**：遷移只處理 TODO.md 裡**未完成**（`- [ ]`）的項目；已完成/已取消（`- [x]`）的歷史項目維持留在原本的清單（多半是 `待處理`）不動，不花力氣搬。

---

## Pull 流程（Google Tasks → TODO.md）

1. 查詢範圍 = state 檔裡出現過的所有 `taskListId` ∪ 本次 TODO.md 所有項目算出的目標 `taskListId`（聯集,可能是十幾個 tasklist）
2. 對每個 tasklist 呼叫 `GET https://tasks.googleapis.com/tasks/v1/lists/{taskListId}/tasks?showCompleted=true`,結果依 task id 合併（Google Task id 本身跨 list 唯一)
3. 找出「Google Tasks 是 `completed`，但 state 檔記錄 `lastSyncedStatus` 是 `needsAction`」的項目
4. 到 TODO.md 對應項目（用 state 檔的 `dateHeading` + `titleSnapshot` 定位）：
   - `[ ]` → `[x]`
   - 標題加刪除線：`**[分類/場所] 摘要**` → `**~~[分類/場所] 摘要~~**`
   - 標題後補：`：YYYY-MM-DD 完成。（Google Tasks 勾選）`（日期用執行當下日期）
   - **原文區塊不動**
5. 更新 state 檔 `lastSyncedStatus`

## 衝突處理

若同一筆項目，TODO.md 端跟 Google Tasks 端在上次同步後**都**變了（狀態跟 state 檔記錄的都不一致）→ **不自動選邊**，印出雙方目前內容，回報使用者手動決定要留哪一版，state 檔該筆先不更新。

---

## OAuth 設定（使用者一次性手動步驟，Claude 不能代勞）

1. 前往 Google Cloud Console，建立專案，啟用 **Google Tasks API**
2. 「OAuth 同意畫面」填基本資訊，測試使用者加自己的帳號
3. 「憑證」→ 建立 OAuth 用戶端 ID → 應用程式類型選「桌面應用程式」→ 下載 JSON
4. 重新命名成 `client_secret.json`，放到 `<WORK-SCRIPT>\todo-google-tasks-sync\`
5. 執行 `sync.ps1`（任一 Action）會自動開瀏覽器要求登入授權，授權後在本機產生 `token.json`（之後靠 refresh token 自動延續，不用每次登入）

`tasks` scope 已涵蓋 tasklists 的讀寫（本次新增的 tasklist 建立/查詢功能），不需要重新授權或加 scope。

---

## 使用方式

```bash
powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\todo-google-tasks-sync\sync.ps1" -Action push
powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\todo-google-tasks-sync\sync.ps1" -Action pull
powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\todo-google-tasks-sync\sync.ps1" -Action reconcile
```

Windows 上一律用 **Bash 工具**呼叫（命中 auto-allow 規則），不用 PowerShell 工具直接呼叫。

---

## 明說不支援

- Google Tasks 上新建的、TODO.md 沒有對應項目的工作不會回寫成 TODO.md 新項目（單向：新項目只能從 TODO.md 建立，避免手機隨手打字污染正式 TODO 記錄格式）
- 不支援刪除同步：TODO.md 沒有「刪除項目」的概念，只有完成/取消，Google Tasks 端最多是被標成 completed，不會被刪除
- 場所 tasklist 詞彙表封閉在 12 個（見 `todo-claude-scope-tag`），不因單一項目自動新建第 13 個場所 tasklist；`<分類>(C)` 這一側則會依 `[分類]` 自由文字自動建立對應 tasklist，數量不設限
- 已完成/已取消的歷史項目不參與遷移，維持留在原本清單
