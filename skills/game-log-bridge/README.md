# game-log-bridge — 使用說明

## 功能

管理遊戲自動化腳本的三層 log 封存架構：Dropbox（即時寫入）→ DropboxRealSync（鏡像，免開 Dropbox client 可瀏覽）→ NAS（≥1 天舊檔歸檔，釋放 Dropbox 空間）。記錄 push-log.ps1 的設計規則、Task Scheduler 任務名稱、NAS 封存的操作細節與故障排查流程。

## 使用方法

自動觸發：遇到下列情境時，Claude 應主動載入本 SKILL：
- Dropbox 容量快滿
- log 沒被封存到 NAS
- DropboxRealSync 顯示異常
- 修改 push-log.ps1 / pull-scripts.ps1
- Task Scheduler 任務（GameLogBridge_Push / GameLogBridge_Pull）出問題

## 使用限制

- 本 SKILL 描述的路徑為家用機固定路徑，套用到其他機器需確認路徑是否一致
- NAS 封存依賴網路可達性（<NAS-SMB>），NAS 斷線時封存自動跳過
- push-log.ps1 的 /MINAGE:1 不可移除（今日 log 必須留在 Dropbox）

## 功能範圍

涵蓋：
- 三層 log 架構說明與路徑
- push-log.ps1 完整程式碼與執行順序說明
- Task Scheduler 任務操作（查詢/啟用/手動觸發）
- 故障排查（容量滿、DropboxRealSync 堆積、Task 停用）

不涵蓋：
- 遊戲腳本本身的邏輯（見 game-sikulix-skl-deploy）
- Dropbox.exe 啟動/關閉管理（屬獨立 Dropbox TODO）
- pull-scripts.ps1 的完整腳本內容

## 安裝後必要設定 — CLAUDE.md 確認

本 skill 須加入 `~/.claude/CLAUDE.md` 的自動載入清單才會每 session 生效。套用到新機器後，agent 必須確認 CLAUDE.md 包含以下一行：

```
anthropic-skills:game-log-bridge
```

若不存在，加到 CLAUDE.md 的工作模式基準區塊。

## 套用到新機器後（給接手的 agent）

本模式只保證「套進一台機器能運作」。套用到本機後，請先確認下列路徑在目標機器上存在，並依實際路徑修改 push-log.ps1：
- `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog`
- `<DROPBOX-REAL-ROOT>\Game\Ankulua\0AutoLog`
- `<NAS-SMB>\OldData\00 Old Game Log\Record`

路徑確認後再開始使用，路徑不對會導致 /MOV 把檔案移到錯誤位置。

## 相關資產

- `game-sikulix-index` — 遊戲自動化整體資源入口索引
- `game-sikulix-skl-deploy` — 腳本修改後打包 SKL + git push
- `<WORK-SCRIPT>\dropbox-game-bridge\push-log.ps1` — 實際執行的腳本
