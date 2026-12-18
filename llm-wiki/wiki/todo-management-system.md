---
title: Todo Management System
type: entity
tags: [todo, google-tasks, productivity, powershell]
created: 2026-08-20
updated: 2026-08-20
sources:
  - inbox/reference_todo_sync_target.md
  - inbox/reference_google_tasks_connection.md
  - inbox/feedback_todo_edit_triggers_backup_push.md
  - inbox/feedback_feedback_todo_skill_garbled_fallback.md
  - sources/2026-08-20-002-skill-knowledge-import/todo-management-KNOWLEDGE.md
updated: 2026-08-20
status: active
---

## Overview

TODO 管理系統以本機 `TODO.md` 為主檔，透過 Google Tasks 同步讓任務在行動裝置上也能查看。

## 主檔案

| 項目 | 值 |
|---|---|
| 路徑 | `<LEGACY-BACKUP-REPO>\TODO.md` |
| 同步類型 | local-folder |
| Git 備份 | 由 `claude-backup` SKILL 或使用者手動處理，不由 todo-management SKILL 負責 |

## Google Tasks 連線

| 項目 | 位置/值 |
|---|---|
| Tasklist | 使用者 Google 帳號預設清單（ID：`@default`） |
| Client secret | `<WORK-SCRIPT>\todo-google-tasks-sync\client_secret.json` |
| Token | `<WORK-SCRIPT>\todo-google-tasks-sync\token.json` |
| 同步狀態檔 | `<LEGACY-BACKUP-REPO>\todo-google-tasks-sync-state.json` |

同步狀態檔記錄 Google Task ID ↔ TODO.md 項目（dateHeading + titleSnapshot）的對應，避免重複建立 Google Tasks 項目。

## 操作規則

**寫完 TODO.md 後接 claude-backup**：todo-management SKILL 修改 TODO.md 後，必須主動接 `claude-backup commit-push`，不能只靠當下想到，也不能只依賴手動備份。

**SKILL 載入亂碼的 fallback**：todo-management SKILL 透過 Skill() 載入時若出現亂碼，直接讀 `~/.claude/skills/todo-management/SKILL.md` 原檔；完成的項目從 TODO.md 刪除而非留著標記（原 SKILL SOP 定義的正確行為）。2026-08-10 實際踩坑：亂碼後 fallback 到舊習慣標 `[x]`，被使用者糾正——**不能靠記憶套舊行為**。

### 標題標籤：兩個獨立維度

`TODO.md` 是家用機／工作機共用的單一清單，用標題標籤區分主題。

| 位置 | 形式 | 用途 |
|---|---|---|
| 標題**開頭** | `[遊戲點擊]`、`[HA]` 等方括號 | **分類標籤**——快速視覺辨識、搜尋篩選同主題項目 |
| 標題**結尾** | `（家用機）`、`（工作機）` | **owner 標籤**——**純資訊性標記，不是篩選門檻** |

**兩者是獨立維度，不要混為一談或試圖對齊。** 使用者明確表示不用糾結 owner 分類是否精確、也不需要程式化篩選或隱藏——全部項目攤開列出，由使用者自己人工判斷要不要處理。

新增其他主題項目時比照用該主題的方括號標籤，**不要發明新的隨意格式**。

**未來方向**：分類標籤要跟 Google Tasks 的分類系統連動對照（TODO.md 裡有對應項目），但連動機制尚未實作，目前只是設計時的考量點。

## 操作細節（KNOWLEDGE 條目）

### 刪除不需封存
直接從 TODO.md 刪除已完成/取消的項目，不需移到封存區。`git log TODO.md` 是完整的審計軌跡。

### 永遠透過 staging 修改
任何新增/更新/刪除操作：先讀 TODO.md 進 staging（session scratchpad 的 `todo-staging.md`），修改 staging，再透過 script/backend 推送。Direct Write/Edit 工具直接改 TODO.md 會跳過 sync 步驟（remote-git 模式下根本無法直接寫）。

### script 路徑不要硬編
呼叫 asset script 執行 todo-* 動作時，不要硬編絕對路徑（路徑移動後 SKILL 即失效）。

**⚠️ 原記載說要「從 MEMORY slug `reference-asset-storage-path-asset-script` 解析」，但 2026-08-26 查證：`memory/common/` 與 `memory/home/` 都沒有這個 slug，已是懸空引用。** 目前 script 實際位置是 `<WORK-SCRIPT>\asset\asset.ps1`（見 [[Memory and Skill System]]）。若要恢復「從 slug 解析」的機制，需要先建立該 memory。

### Backend 錯誤檢查
呼叫 `synology-git-backend` 或 asset script 後，明確檢查 `$LASTEXITCODE`。Backend 以非零 exit code 結束時，錯誤不會自動傳遞給 Claude，必要時讀 stderr 輸出。

### publish dirty file 問題
`-Action publish` 遇到遠端有新 commit 未 pull 時：`ssh` 進遠端 → `git stash push -u` → `git pull --rebase` → `git stash pop` → 重新 publish。若 stash pop 有衝突，手動解決再 commit 再 push。

## 相關 SKILL

| SKILL | 功能 |
|---|---|
| `todo-management` | TODO.md 格式定義與操作 SOP |
| `todo-google-tasks-sync` | Google Tasks 同步邏輯與腳本說明 |
| `claude-backup` | git commit + push 備份 |

## Relationships

- [[Claude Tool Rules]] — memory/skill 管理規則與這套系統的操作方式

## Notes

- Client secret 和 token 是 per-machine 憑證，不進 git
- 首次 OAuth 授權後 token.json 自動產生，之後靠 refresh token 延續
- 遊戲自動化 TODO 項目加 `[遊戲點擊]` 分類標籤；owner 標籤純資訊不做篩選
