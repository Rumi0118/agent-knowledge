---
name: reference-google-tasks-connection
description: "Google Tasks 連線資訊：tasklist、憑證路徑、同步狀態檔位置，供 todo-google-tasks-sync 使用"
metadata:
  type: reference
---

## Tasklist

- 固定使用使用者 Google 帳號的預設清單（Google Tasks API 特殊 ID `@default`），不建立額外 tasklist。

## 憑證位置（per-machine，不進 git）

- Client secret：`<WORK-SCRIPT>\todo-google-tasks-sync\client_secret.json`（使用者自行從 Google Cloud Console 下載）
- Token：`<WORK-SCRIPT>\todo-google-tasks-sync\token.json`（首次 OAuth 授權後自動產生，之後靠 refresh token 延續）

## 同步狀態檔（git 追蹤）

- `<LEGACY-BACKUP-REPO>\todo-google-tasks-sync-state.json`
- 記錄 Google Task ID ↔ TODO.md 項目（dateHeading + titleSnapshot）的對應，避免重複建立 Google Tasks 項目。

## 對應 SKILL

- TODO.md 格式定義：[[todo-management]]
- 同步邏輯與腳本說明：[[todo-google-tasks-sync]]
