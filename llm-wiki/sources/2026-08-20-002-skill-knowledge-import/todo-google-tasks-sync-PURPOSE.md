# PURPOSE

## 使用者原文

以下逐字保留 2026-07-24 對話中觸發本次建立的原話：

> TODO 裡面有一個是把 TODO 關連到 google task
> 這邊已經有先做了一些研究
> 你看這樣還有需要什麼

以及釐清設計決策時的回覆：

> 真雙向同步
> 標成 completed，標題加註記
> 設計兩個 SKILL,一個做(1),一個做(2),和原有的 TODO 獨立分開
> PowerShell + 自動觸發（推薦）

## 背景

`workflow-backup/TODO.md` 有一則 2026-07-20 建立的項目「TODO清單與Google Tasks連動，標示Claude可處理vs現實工作提醒」。使用者先前已請人／自己做了三份研究文件（NAS `<NAS-SMB>\download\google task\`），這次任務是先審視這些研究夠不夠再定案。

審視後發現的落差：

- TODO.md 格式範例沒有 `[分類]` 前綴，跟現行 `todo-management`（v2.0.0，2026-07-24 剛重寫過）實際格式對不上；範例 regex 也用半形 `:`，實際檔案是全形 `：`，直接套用會 match 失敗
- 範例 `sync_google_tasks.py` 的 `main()` 只解析+印出 TODO.md，完全沒有寫入 Google Tasks 的程式碼，只是骨架
- Integration Guide 建議掛在 `todo-manager.ps1` 或 git pre-push hook 上觸發，但 `todo-manager.ps1` 已在同一天被使用者要求整份刪除，現行 `todo-management` 是純聊天驅動的 SKILL 流程，沒有這些掛勾點了
- 完全沒處理「取消」狀態——Google Tasks API 只有 `needsAction`/`completed`，沒有第三種狀態，但 TODO.md 明確區分「完成」跟「取消」兩種 `[x]`
- 完全沒碰原始 TODO 項目的第二件事（Claude可處理 vs 現實提醒標記），拆到姊妹 SKILL `todo-claude-scope-tag` 處理

## 目標

- TODO.md 新增/完成/取消/編輯，自動推到 Google Tasks
- 手機上勾選完成，能同步回 TODO.md（真雙向）
- 取消狀態要能在 Google Tasks 上視覺區分（標題前綴）
- 不新增 Python 依賴，用 PowerShell 直連 REST API，跟這台機器既有固化工具慣例一致

## 非目標

- Google Tasks 上新建的項目不會回寫成 TODO.md 新項目（避免手機隨手打字污染正式格式）
- 不做自動衝突合併判斷，交還使用者
- 不支援多 tasklist

## 設計決策

- **同步狀態檔獨立於 TODO.md 本身**：用 `todo-google-tasks-sync-state.json` 記 Google Task ID ↔ TODO.md 項目的對應，而不是把 Google Task ID 塞進 TODO.md 格式裡，保持 `todo-management` 格式規則不被本 SKILL 污染
- **狀態檔跟 TODO.md 一樣進 git 共用**：因為家用機/工作機共用同一個 Google 帳號，兩台機器要認得同一組 ID 對應，不能各自維護 local 副本
- **憑證（client_secret/token）per-machine、不進 git**：安全考量，跟狀態檔的共用性質相反
- **跟 `todo-management` 用最小 cross-reference 掛勾，不吸收其邏輯**：使用者明確要求兩個新 SKILL 跟既有 TODO 獨立分開

## 新功能追加 — 2026-07-28

**使用者原文（逐字保留）**：

2026-07-28 更新：多 tasklist 路由 + 遷移

使用者原文（逐字保留）：

（否決三層括號第一版計畫時）：
我希望在google task也能看到claude todo而且也照分類分頁，分頁名稱加個c
然後提醒直接把場所當分類就可以縮成兩層了

（後續澄清問答原話）：
也真的推進對應場所清單（客廳/廚房/...）
這次一併搭配遷移邏輯，把舊項目移到對應新分頁
只處理未完成的開放項目（推薦）
類別 + 括號 C（例：「遊戲點擊(C)」）

背景：2026-07-24初版把所有項目塞進單一Google Tasks tasklist（待處理/@default），分類只是Title裡的文字前綴。使用者發現自己Google帳號本來就有12個依房間命名的既有tasklist，且想要Claude可處理項目也能真的分頁瀏覽，才發現單一清單設計沒有利用到這批既有結構、也沒有真正的分頁能力。

目標：sync.ps1改成依Claude/提醒標記把項目真的推進對應Google Tasks tasklist：Claude項目依分類對應到分類(C)命名的新tasklist（不存在則自動建立）；提醒項目依場所值推進對應既有tasklist。已存在但推錯清單的未完成項目要能自動遷移。

非目標：遷移只處理TODO.md裡未完成的項目，已完成/已取消的歷史項目維持留在待處理不動；不新增第13個場所值。

設計決策：推翻2026-07-24不支援多tasklist的非目標。tasklist路由依todo-claude-scope-tag決定的標記值計算。state schema新增taskListId欄位記錄每筆任務所在清單。Google Tasks API沒有跨tasklist搬移任務的端點，遷移用新tasklist insert一筆加舊tasklist delete原本那筆模擬搬移。
