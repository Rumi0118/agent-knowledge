# Changelog

## v4.0.0 — 2026-08-03

**首發（major，介面完全新設計，無 v3.x 前身實作）**

### Added
- `-Action list-open` / `list-categories` / `add` / `complete` 4 個內容動作
- Backend-agnostic 介面：`-BackendScript` + `-BackendArgs @{...}` (hashtable) + `-RemotePath` pass-through 給任意 asset-storage-path 契約 backend
- CJK-safe 輸入：`-BodyFile` / `-CommitMessageFile` 走 file-based，避開 PowerShell -File 編碼陷阱
- Auto commit：傳 `-CommitMessageFile` 自動接 backend `-Action publish`；不傳只 write
- Auto staging cleanup：finally block 清 `todo-mgr-<pid>-<action>.md` + basehash sidecar

### Design
- 完全不綁定具體 backend（synology-git-backend / SMB / GitHub 都適用）
- 連線 identity 全 caller 傳入
- Baseline guard 屬 backend 選配特性，script 不依賴
- 無 `-Force`，衝突就是重跑

### Context
- 對應 plan `07-plans/todo-manager-v4-backend-agnostic.md`（本 session 建立）
- 取代 stale plan `07-plans/todo-manager-v3-optimization.md`（asset-local-path 已刪、synology-git-sync 已換 synology-git-backend）
- 對應 TODO：`[maintenance] 優化 todo-management 流程節省 token 與時間`
