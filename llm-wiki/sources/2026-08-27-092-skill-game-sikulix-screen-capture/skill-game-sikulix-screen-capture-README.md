# game-sikulix-screen-capture — 使用說明

## 功能
記錄 SikuliX 主動截圖的硬體限制（截的是家用機螢幕）與 CRD 開關（OpenRemote/CloseRemote）的 2026-07-25 驗證結果。執行/驗證 SOP 已移至 game-sikulix-run-validate。

## 使用方法
自動觸發：需要了解「SikuliX 截圖截到哪裡」或查閱「CRD 開關驗證結果」時。

執行 SOP（一次性測試腳本、PokeCard 直跑、log 監控）→ 見 `game-sikulix-run-validate`。

## 使用限制
- 遠端遊戲畫面內容（Nikke/GF2/PokeCard 實際遊戲畫面）判讀未驗證
- 點擊/操作腳本必須先取 semaphore 鎖（CRD 開關已驗證，複雜操作未驗證）

## 功能範圍
涵蓋：截圖硬體限制說明、CRD 開關驗證紀錄、semaphore 鎖必要性說明
不涵蓋：執行 SOP（→ game-sikulix-run-validate）、打包 SKL（→ game-sikulix-skl-deploy）

## 安裝後必要設定 — CLAUDE.md 確認
本 skill 須加入 ~/.claude/CLAUDE.md 的自動載入清單才會每 session 生效。
套用到新機器後，agent 必須確認 CLAUDE.md 包含以下一行：
    anthropic-skills:game-sikulix-screen-capture
若不存在，加到 CLAUDE.md 的工作模式基準區塊。

## 套用到新機器後（給接手的 agent）
本模式只保證「套進一台機器能運作」。套用到本機後，請先解決本資產與本機既有規範之間的矛盾，再開始使用——這一步由本機的 agent 接手處理，不由建立端預先解決。

## 相關資產
- game-sikulix-run-validate：執行/驗證 SOP（含一次性測試腳本與 PokeCard 直跑）
- game-sikulix-skl-deploy：打包 SKL 部署 SOP
