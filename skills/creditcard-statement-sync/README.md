# creditcard-statement-sync

把信用卡帳單 PDF 自動整理進 Google Sheet 記帳，並自動化每月新增分頁與公式參照更新的固化工具。

## 功能

- 掃描 `<CREDITCARD-DIR>` 資料夾內的信用卡 PDF 帳單，解密、判讀消費明細，寫入 Google Sheet 對應月份分頁
- 消費分類由 Claude 判斷，會參考歷史月份的商家→分類慣例；正確區分「繳款/轉帳」（排除不記）與「現金回饋/紅利」（記為非薪水收入正數）
- 國泰卡的蝦皮消費另外比對實際購買品項輔助分類，依序嘗試蝦皮內部 API → 捲動比對訂單金額 → 使用者截圖三層備援
- 部分銀行帳單（實測案例：匯豐 HSBC）PDF 用特殊字型導致商家欄位讀不出文字，v1.2.0 起自動用 Windows 內建 OCR 辨識補救，不需要使用者截圖
- 每月可一鍵新增月份分頁（複製上月、改公式參照、總表插欄），全機械化操作
- 密碼透過 Windows 本機 DPAPI 加密檔取用，使用者用獨立的 `set-bank-password.ps1` 自己輸入密碼，Claude 全程不經手密碼明碼、不需安裝任何第三方軟體
- 支援讀取使用者已登入的網路銀行頁面（目前驗證：玉山E.SUN），把存款帳戶當月異動記入Sheet，判讀時遵循使用者的「會計月份」歸屬慣例（不單純依交易日期）
- 支援信用卡繳款核對：繳款前確保交易紀錄完整、繳款後比對Sheet應繳金額(對角儲存格機制)與實際銀行轉帳記錄(金額+對方銀行代碼)是否一致

## 使用方法

在對話中告訴 Claude「處理信用卡帳單」或「新增下個月分頁」，見 `SKILL.md` §「觸發條件」。手動觸發，不排程。

```bash
powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\creditcard-statement-sync\creditcard-sync.ps1" -Action scan
```

首次使用需要先完成密碼設定（`set-bank-password.ps1`，使用者自己在自己的終端機執行）與 Google Cloud Console 的 OAuth 設定，見 `SKILL.md` §「密碼設定」/§「OAuth 設定」。

## 使用限制

- 只認得 Google Sheet 表頭裡已存在的信用卡欄位，新增卡片需先在 Sheet 手動加欄
- 依賴使用者已對每家銀行執行過 `set-bank-password.ps1`，見 `SKILL.md` §「密碼設定」
- 密碼綁定「這台機器 + 這個 Windows 帳號」（DPAPI 特性），換機器需要重新設定
- 蝦皮品項比對依賴 Claude in Chrome 且使用者已登入蝦皮，不可用時自動退回帳單原始說明
- 只支援有文字層的電子帳單 PDF，純掃描影像（無文字層可辨識）不支援；有文字層但編碼特殊讀不出來的情況已用 OCR 備援解決
- OCR 備援依賴 Windows 內建「繁體中文(台灣)」語言套件，換機器需確認該語言套件存在
- 網銀讀取流程只驗證玉山一家，其他銀行未測試；依賴Claude in Chrome且使用者需自行登入目標網銀，Claude不做登入自動化
- 繳款核對的銀行代碼對照表只驗證過5家(匯豐/國泰世華/台北富邦/元大/台新)，其餘銀行代碼未實測

## 功能範圍

涵蓋：信用卡 PDF 帳單判讀寫入、月份分頁新增與公式維護、存款帳戶（如玉山）網銀交易讀取寫入、信用卡繳款核對（繳款前/繳款後兩階段）。不涵蓋：房貸/保費/薪水/被動收入等第16-19列固定項目（維持手動）、排程自動化。

## 安裝後必要設定 — CLAUDE.md 確認

本 skill 須加入 `~/.claude/CLAUDE.md` 的自動載入清單才會每 session 生效。
套用到新機器後，agent 必須確認 CLAUDE.md 包含以下一行:
    anthropic-skills:creditcard-statement-sync
若不存在，加到 CLAUDE.md 的工作模式基準區塊。

## 套用到新機器後（給接手的 agent）

本模式只保證「套進一台機器能運作」。套用到本機後，請先解決本資產與本機既有規範之間的矛盾，
再開始使用——這一步由本機的 agent 接手處理，不由建立端預先解決。

套用到本機後：

1. 確認 `<CREDITCARD-DIR>\`（或依實際機器調整的路徑）存在，且使用者已把當月各銀行 PDF 放入
2. 完成 `SKILL.md` §「密碼設定」與 §「OAuth 設定」的手動步驟（每台機器都要重新對每家銀行跑一次 `set-bank-password.ps1`，DPAPI 加密不能跨機器沿用；`client_secret.json`/`token.json` 同樣每台機器獨立）
3. 確認 `bank-passwords.enc.json` 已依實際銀行/卡片建好，且 Google Sheet 表頭的信用卡欄位跟使用的銀行別名稱能對得上
4. 確認 `bin\poppler\pdftotext.exe` 存在且版本是 `v24.08.0-0`（若換機器需重新下載 portable Poppler，**不要下載最新版**，見 `SKILL.md` §「已知地雷」第1點——較新版本已知會在密碼錯誤時直接崩潰）

## 相關資產

- `todo-google-tasks-sync`（OAuth token 樣板參考來源）
- `meta-crystallize-workflow`（script-Claude 分工介面設計依據）
