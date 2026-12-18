---
title: NAS log 備份路徑架構釐清與修正（dropbox-game-bridge）
date: 2026-08-21
cwd: <CLAUDECODE-ROOT>
topics: [game-automation, nas, dropbox, log-backup, path-mapping]
status: raw
---

## §A 關鍵問題

NAS Dropbox Cloud Sync 認證頻繁被撤銷（NAS auth revoked）。  
根因調查過程中發現 dropbox-game-bridge 所有路徑都指向錯誤目的地（D:\DropboxRealSync），整套 log 備份架構從建立時就已失效。

---

## §B 結論・決策・解法

### 路徑修正（push-log.ps1 / pull-scripts.ps1）

| 腳本 | 欄位 | 舊值（錯誤） | 新值（正確） |
|---|---|---|---|
| `push-log.ps1` | `$dst` | `<DROPBOX-REAL-ROOT>\Game\Ankulua\0AutoLog` | `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog` |
| `pull-scripts.ps1` | `$src` | `<DROPBOX-REAL-ROOT>\Game` | `<NAS-DROPBOX-ROOT>\Game` |
| `pull-scripts.ps1` | `/XD` 排除 | `D:\DropboxRealSync\...\0AutoLog` | `R:\CloudData\...\0AutoLog` |

### 頻率調降

`GameLogBridge_Push` Task Scheduler：2 分鐘 → 10 分鐘  
（`register-tasks.ps1` 已更新，Task Scheduler 實際 interval 確認為 `PT10M`）  
原因：過高頻率的 /MIR 到 NAS Cloud Sync 路徑，造成 Dropbox API 高頻上傳 → auth 被撤銷。

### D:\DropboxRealSync 廢棄

- 確認為 Dropbox Smart Sync 佔位檔資料夾（10,460 個佔位檔），Dropbox 客戶端已不在執行
- 刪除被 permission-lifecycle hook 阻擋，需使用者手動從 Windows Explorer 刪除
- 程式碼已不再引用此路徑

### 文件更新

- `game-scheduler/SKILL.md`：新增「路徑配置」段落（2026-08-21），記錄三層路徑分工
- `game-automation-ops/KNOWLEDGE.md`：新增 `game-folder-dropbox-arch` 條目

---

## §C 長期事實

### 家用機路徑對照表

| Windows 路徑 | 實際對應 | 說明 |
|---|---|---|
| `<DROPBOX-ROOT>\Game\` | 家用機本機磁碟 | 遊戲腳本執行位置，「Dropbox」是歷史遺留命名，家用機**無 Dropbox 客戶端** |
| `R:\` | `<NAS-SMB>\download` | NAS 網路磁碟（永久掛載） |
| `<NAS-DROPBOX-ROOT>\Game\` | NAS `/download/CloudData/ImageShare/Dropbox/Game/` | NAS Synology Cloud Sync 監控路徑，與 Dropbox 根目錄雙向同步 |
| `<NAS-SMB>\OldData\00 Old Game Log\Record` | NAS OldData share | 純封存區，Cloud Sync 不監控此路徑 |
| `O:\` | `<NAS-SMB>\OldData` | NAS OldData 網路磁碟 |
| `Z:\` | `<NAS-SMB>\Private` | NAS Private share |

### NAS Cloud Sync 設定

- 本地路徑：NAS `/download/CloudData/ImageShare/...`
- 遠端路徑：Dropbox 根目錄（所有資料）
- 狀態：雙向同步
- 認證方式：Synology Cloud Sync OAuth（非 Dropbox 桌面客戶端）

### dropbox-game-bridge 正確架構

```
家用機 D:\Dropbox\ImageShare\...\0AutoLog（本機，game scripts 寫 log）
  ↓ push-log.ps1 /MIR 每 10 分鐘
<NAS-DROPBOX-ROOT>\...\0AutoLog（= NAS Cloud Sync 監控路徑）
  ↓ NAS Synology Cloud Sync
Dropbox cloud → 手機 Dropbox App 看 log

家用機 D:\Dropbox\ImageShare\...\0AutoLog（本機）
  ↓ push-log.ps1 /MOV /MINAGE:1 每 10 分鐘
<NAS-SMB>\OldData\00 Old Game Log\Record（NAS 封存，不上 Dropbox）

<NAS-DROPBOX-ROOT>\Game\（NAS，使用者在外改稿）
  ↓ pull-scripts.ps1 /XO 每 10 分鐘
家用機 <DROPBOX-ROOT>\Game\（本機，排程下一輪生效）
```

### 腳本與文件位置

- `dropbox-game-bridge\push-log.ps1` / `pull-scripts.ps1`：`<WORK-SCRIPT>\dropbox-game-bridge\`
- `register-tasks.ps1`：同上，重跑可重建 Task Scheduler 排程
- 路徑架構文件：`~/.claude/skills/game-scheduler/SKILL.md` § 路徑配置

---

## §D 踩雷

**錯誤路徑沿用多個 session 未被發現**  
觸發條件：2026-07-27 建立 dropbox-game-bridge 時，將 D:\DropboxRealSync 設為 $dst，未驗證此路徑是否實際連接到 NAS Cloud Sync 監控資料夾  
現象：push-log.ps1 每 2 分鐘白跑 robocopy 到一個不會 Dropbox 同步的本機資料夾；今日 log 從未到達 NAS Cloud Sync 路徑  
修法：執行 `net use` 確認網路磁碟對應關係，用 `Test-Path` 驗證目標路徑存在後再寫進腳本

**Claude session 把有效步驟整段刪除**  
觸發條件：得知「D:\DropboxRealSync 完全沒在用」後，直覺把 push-log.ps1 的 DropboxRealSync robocopy 整段移除  
現象：今日 log 的遠端可視性路徑被切斷（該步驟是推 log 到 NAS Cloud Sync 的唯一機制，只是目的地路徑錯了）  
修法：正確做法是改正 `$dst` 路徑指向 `R:\CloudData\...`，不是刪整段

**push-log.ps1 每 2 分鐘 /MIR 到 NAS Cloud Sync 路徑 → auth 被撤銷**  
觸發條件：高頻 robocopy 把大量 log 變更推入 NAS Cloud Sync 監控資料夾，觸發 NAS 持續上傳到 Dropbox  
現象：NAS Synology Cloud Sync Dropbox OAuth token 被撤銷，遠端無法看 log  
修法：降頻至每 10 分鐘（log 檔案每 10 分鐘更新一次對遠端查看已足夠）
