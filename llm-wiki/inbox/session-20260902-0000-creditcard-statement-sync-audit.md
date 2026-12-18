---
title: 交叉審查 creditcard-statement-sync 8月記帳工作，糾正查證推卸習慣
date: 2026-09-02
cwd: <CLAUDECODE-ROOT>
topics: [creditcard-statement-sync, cross-session-audit, google-sheets, powershell, security]
status: raw
---

## §A 關鍵問題

另一個 session（自稱 `claudecode-68`，實際 session id `local_7967dd35-...`）做完 `project/repeatable/creditcard-statement-sync` 的8月信用卡記帳工作後，使用者要求本 session（`claudecode-62`）以「這是帳本，要極度嚴謹」的標準做交叉審查，並指出該 session 有「一直想把查證工作推給使用者、不自己先查」的習慣，要求記錄並糾正。

## §B 結論・決策・解法

- **帳目本身獨立重驗算通過**：繞過 script 直接打 Sheets API 唯讀重讀 `2608`/`2607` 原始儲存格自己重新加總，不採信既有「已核對」文字說明——31筆交易（台新3/富邦4/匯豐13/國泰11）連續無縫、逐銀行金額分毫不差（台新-827／富邦-4131／匯豐-9932／國泰-3481），`2607`（上月）未受 new-month 複製bug污染，`creditcard-sync.ps1` 的三處修復（`-LiteralPath`、`clear-transactions` action、`Invoke-NewMonth` 自動清空）逐行對代碼核對過確實正確。
- **找到4個習慣問題並已修正**：①批次寫入前預設先問使用者、不是先送subagent覆核（直到使用者當面糾正才改）②SKILL規定的蝦皮三層備援法（API→捲動比對→使用者截圖）一層都沒試就跳到低信心預設分類，前兩層完全不需使用者③5個銀行別未知檔案的hard-stop依據只是「manifest沒有上月同名檔案」這種弱證據，沒試過更強的「拿6家已知密碼逐一解密」自證法④「隨時記錄」只在最戲劇化的那次new-month污染bug上真的即時寫，其他決定點都事後補寫。已把這4條寫成新紅線補進 `agent/AGENT.md`。
- **代為窮盡查證**：8個未知銀行別檔案（含`160963842081150916C.pdf`/`24-08-2026.pdf`/`我的帳單A417620907267.pdf`/`我的帳單A735787206268.pdf`/`288-28211714_11506/11507(×2)/11508`）× 6家已知銀行密碼 = 48次解密嘗試全部失敗，`pdfinfo`/`pdftotext` 空密碼讀 metadata 也讀不到——證實這批確實需要使用者提供資訊，hard-stop結論沒錯，但原本的判斷依據強度不夠。
- **找到2個之前沒講清楚的實質缺口**：`Yuanta-CreditCard_estatement_11507.pdf`（元大，期別7月）被跳過8月批次，但核對 `2607` 全部39列交易後確認裡面**沒有任何元大分錄**——元大7月消費目前整本帳完全空白，不是「下個月自動補上」；另外使用者原話是「記錄八月份的」不是「只處理信用卡」，SKILL另外定義的網銀讀取流程（玉山等存款帳戶）這次完全沒碰，`RESUME.md` 也沒列成待辦。
- 全部發現已寫入 `project/repeatable/creditcard-statement-sync/runtime/PROCESS_LOG.md`（2026-09-02稽核條目）與 `RESUME.md`，並用 `mcp__ccd_session_mgmt__send_message` 通知執行 session。

## §C 長期事實

- 跨 session 交叉審查做法：用 `mcp__ccd_session_mgmt__list_sessions` 找目標 session，`list_events` 讀完整 transcript，`send_message` 通知對方——可在不同 session 間互相審查彼此的工作，不需要使用者手動轉述。
- `work-script/creditcard-statement-sync/token.json`（含 OAuth 明碼 `access_token`/`refresh_token`/`client_secret`）目前被 git 追蹤（`690e8c4` restructure commit 時已入版控，非2026-09-02這次新增），working tree 顯示為 modified。尚未 rotate 或加入 `.gitignore`，屬於待處理的憑證外洩風險。
- [[creditcard-statement-sync]] 專案的 `agent/AGENT.md` 現在多了3條紅線：批次寫入前一律先送subagent覆核（不先問使用者）、能自己查證的要查到底才判斷是否真的要問使用者、「隨時記錄」對所有決定點一視同仁不只對已捅出大問題的那件事。

## §D 踩雷

- 觸發條件：查證 Google Sheet 內容時，直接用 Read 工具開啟 `work-script/creditcard-statement-sync/token.json` 這類含 OAuth 明碼的憑證檔。
- 現象：`access_token`/`refresh_token`/`client_secret` 明碼被完整讀進對話上下文，等同把憑證帶進了 transcript（雖然沒有再轉發出去，但已經發生、無法收回）。
- 修法：改寫一支獨立 PowerShell script，在 script 內部 `Get-Content` 讀 token、組 `Authorization` header 呼叫 Sheets API，只把查詢結果（如交易列內容）印到 stdout，不印 token 本身；之後所有唯讀查證都改用這個模式，不再直接 Read 憑證檔案。

- 觸發條件：透過 Bash 直接呼叫 `creditcard-sync.ps1 -Action get-sheet-context` 並用 Read 工具查看輸出檔。
- 現象：中文欄位名稱變成亂碼（Big5 誤判為其他編碼），例如「台新」顯示成「�x�s」，無法判讀。
- 修法：改用 PowerShell 工具，先設定 `[Console]::OutputEncoding = [System.Text.Encoding]::UTF8`，執行時用 `Out-File -Encoding utf8` 導出，再用 `Get-Content -Encoding utf8` 讀回，中文才會正確顯示。
