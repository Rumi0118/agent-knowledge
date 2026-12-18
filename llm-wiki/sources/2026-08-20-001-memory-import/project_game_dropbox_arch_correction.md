---
name: project-game-dropbox-arch-correction
description: "家用機無Dropbox客戶端；D:\Dropbox是純本機資料夾(待改名)；NAS是唯一Dropbox上傳端；D:\DropboxRealSync從一開始就是死路"
metadata:
  type: project
---

## 架構更正（2026-08-20 使用者親確認）

**⚠️ 本條修正 [[home/project-sikulix-game-automation]] 內多處基於錯誤前提的分析**

### 實際架構

| 節點 | 真實狀態 |
|---|---|
| 家用機 `D:\Dropbox\...` | **純本機資料夾**，家用機**未安裝**任何 Dropbox 客戶端；路徑名稱「Dropbox」是歷史遺留，使用者計劃將來改名 |
| NAS (<NAS-IP>) | **裝有 Dropbox 客戶端**，是系統內唯一上傳到 Dropbox cloud 的節點 |
| `D:\DropboxRealSync` | 從未接上任何 Dropbox 客戶端，push-log.ps1 對它的 robocopy 從一開始就是死程式碼（2026-08-20 已移除） |

### 實際 log 流向

```
家用機 D:\Dropbox\...\0AutoLog
   ↓ push-log.ps1 robocopy /MOV /MINAGE:1（每 10 分鐘）
NAS <NAS-SMB>\OldData\00 Old Game Log\Record （封存區）
   ↓ NAS Dropbox 客戶端上傳
Dropbox cloud
   ↓
使用者手機 Dropbox App 瀏覽
```

**設計缺口（待釐清）**：/MINAGE:1 只移昨日以前的 log，今日 log 留在家用機。NAS Dropbox 能不能看到今日 log？需確認 NAS Dropbox 客戶端是否同時也監控 `OldData` 路徑或另一個資料夾。

### 對舊分析的影響

[[home/project-sikulix-game-automation]] 內「Dropbox Smart Sync 佔位檔」、「com.dropbox.ignored」、「DropboxRealSync 實測驗證」等段落的問題根因分析，是基於「家用機有 Dropbox 客戶端」這個錯誤前提推導出來的，實際上那些 Smart Sync race condition 問題發生在 NAS 端（若有）而非家用機端。

### 待辦

- 將 `<DROPBOX-ROOT>\Game\` 改名為不含 Dropbox 字眼的路徑（長期，涉及大量腳本路徑修改）
- 確認 NAS Dropbox 客戶端監控的目錄範圍（今日 log 是否有上傳到 cloud 的路徑）
