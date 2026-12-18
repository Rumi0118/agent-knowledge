# KNOWLEDGE

累積下來的踩坑筆記 + 非顯而易見的規則。每項有 stable slug 給 `SKILL.md` 的 KNOWLEDGE INDEX 對照。

---

## utf8-bom-required-for-cjk-props

**問題**：`fetch-stock-data.ps1` 內含大量中文屬性名稱字串常值（如 `$_.'公司代號'`、`$_.'公司簡稱'`），以及中文 comment。Windows PowerShell 5.1 在 CP950 環境下，如果檔案沒有 UTF-8 BOM，會用 ANSI 解讀，中文字被 mojibake 後 property lookup 失敗。

**表現**：script 執行時中文欄位比對永遠 miss；`$_.'公司代號' -like "*東方風能*"` 一定 false。

**根因**：Write tool 整檔重寫時**不會**保留 BOM；Edit tool 保留。

**規則**：一律用 **Edit 工具**改 script。若真的需要整檔重寫，事後要用 `Out-File -Encoding UTF8` 補回 BOM（PowerShell 的 `UTF8` 預設含 BOM，注意跟其他 API 的 UTF8 no-BOM 不同）。

**相關**：`[[finance-verify-twse-data]]` skill Step 6 有同樣記錄。

---

## where-object-single-item-count-trap

**問題**：PowerShell `Where-Object` 過濾結果剛好一筆時，回傳的是**單一物件**不是陣列，沒有 `.Count` 屬性（或者說 `.Count` 存在但值是 `$null`，而 `$null -gt 0` 判定為 false）。

**表現**：`if ($match -and $match.Count -gt 0)` 這種寫法在「剛好一筆」時悄悄失效——`$match` 不為 null（有東西），但 `$match.Count -gt 0` 為 false，整個 if 掉入 else 分支。

**根因**：PowerShell 對「單一物件 vs 陣列」的靜態型別區別無法在 pipeline 期間自動 unify。

**正確寫法**：
- 用 `@()` 強制包成陣列：`@($match).Count -gt 0`
- 或直接判斷存在性：`if ($match)`（單一物件、多筆陣列、null 都能正確判斷）

**踩到的情境**：方案 5 除權息預先格式化實作時，`TWT48U_ALL` 對同一代號只回一筆，`$match.Count -gt 0` 悄悄 false 導致 `exDividendInfo.hasRecentExDividend` 永遠 false。

**相關**：`[[finance-verify-twse-data]]` skill Step 6 有同樣記錄。

---

## metadata-verify-loop-discipline

**驗收流程**：改完 script 一律連跑兩次同一個代號，確認第二次的 `newDataQualityFlags` count = 0。

**為什麼**：`Update-Metadata` 的機制是「新值跟舊值不一致就 flag 並寫回」——如果 script 產生的新值本身有問題（例如小數精度變了、日期格式漂移），第一次跑會把新值寫進 metadata 當「舊值」，第二次跑再拿新值比對就會匹配，看起來沒事。**只有第一次跑會抓到 parser drift**。

**修正流程**：
1. 改 script
2. 跑第一次，看 `newDataQualityFlags` 有沒有異動
3. 有異動 → 判斷是 TWSE 真的修正歷史數字（罕見）還是自己 script 解析壞了
4. Script 解析壞了 → 修 script → 手動清除 metadata 裡誤入的錯值（或用備份還原）→ 重跑驗證

**加新功能時**：故意造一次異常（例如手動改 metadata 檔的舊值），跑一次確認 flag 有正確觸發，再清除該筆測試假 flag。

---

## exdiv-window-native-definition

**背景**：`exDividendInfo.hasRecentExDividend` 的判斷是「證交所 `TWT48U_ALL` 端點有沒有回這支代號」，**不是**「script 自己算的天數門檻」。

**為什麼**：`TWT48U_ALL` 是證交所每日維護的「除權除息預告表」，資料範圍本身就是**查詢當天往前約 3 天、往後約 5-6 週**，且同一代號同一批資料**最多只出現一列**。所以「有沒有比對到」等於「近期（TWSE 公告窗口內）有除權息安排」——不需要另外定義「近期」是多少天。

**設計含意**：如果未來想改成「未來 60 天內」或「過去 30 天內」這種自訂窗口，得換資料源；`TWT48U_ALL` 的窗口是固定的。

---

## 0050-no-pnl-no-advice

**規則**：查 `0050`（元大台灣50 ETF）時，subagent 只給客觀近況（淨值 / 股價 / 除息），**不算損益、不做買賣建議**。

**為什麼**：夫人持有 0050 但無成本價（只追蹤近況）；ETF 的「近況」跟個股不同，不適合套用個股相對強弱等分析框架。

**執行位置**：這個 rule 由 `stock-query-runner` subagent 執行（分析階段判斷），script 本身不區別代號。

**相關**：`[[finance-verify-twse-data]]` skill 有同樣記錄。

---

## 7786-hold-context-and-peers

**規則**：查 `7786`（東方風能）時，套用使用者持股背景（**成本 153、目標 200~250**），並自動用 `-PeerCodes "9958","2072"` 一次抓齊同業比較。

**為什麼**：
- 7786 是使用者實際持股（153 買進 2 張），比較有意義的同業是 9958（世紀鋼）跟 2072（世紀風電），都在離岸風電供應鏈。
- 用 `-PeerCodes` 一次抓齊，不要對每個同業重新呼叫腳本。

**執行位置**：subagent 判斷。

**相關**：memory `home/project_tw_stock_holdings.md`；`[[finance-verify-twse-data]]` skill。

---

## t86-per-date-shared-download

**機制**：三大法人買賣超（T86）是「單日全市場快照」端點——同一天的 T86 只要下載一次，主要代號跟所有同業代號都從同一份快照篩選各自資料。

**為什麼**：`-PeerCodes` 有 N 檔同業時，如果每檔各自迴圈抓最近 5 個交易日的 T86，會打 `(1+N) × 5` 次 API。改成以「日期」為單位下載，只打 `5` 次，同業數量不影響。

**實作**：`fetch-stock-data.ps1` line 510 附近的日期迴圈，下載完後才進 line 528 的 `Get-InstitutionalForCode` 逐代號篩選。

---

## askchatgpt-line-oriented-reply

**規則**：`-AskChatGPT` 送給 ChatGPT 的 prompt 明確要求「Reply in Traditional Chinese. Line-oriented only (no markdown tables, no code fences)」。

**為什麼**：`[[ask-chatgpt-web-script]]` SKILL.md § reply-side constraints 記載——ChatGPT 網頁版的 markdown table 會被 `innerText` 抽取器轉成 tab-separated 文字（沒有 header separator）、code fence 會變成語言名稱獨立一行 + 純文字 code；如果讓 ChatGPT 用 table 或 fence 回答，寫進 `## 展望` 的內容會 render 錯亂。

**設計含意**：三段結構（近況判讀 / 展望 / 風險）用純文字 + `- ` bullet 就好，不要要求 ChatGPT 用 table。

---

## askchatgpt-string-replace-not-regex

**問題**：把 ChatGPT 回答填進骨架的 `## 展望` 佔位時，用 `-replace` 會把回答內容當 regex substitution 展開——如果回答裡有 `$1`、`$&`、或裸 `$` 符號（例如「營收 $500M」），會被當成 back-reference 而錯亂。

**正確做法**：用 `String.Replace()` 方法（字面取代）：
```powershell
$reportMarkdown = $reportMarkdown.Replace($placeholder, $chatGPTContent)
```
**不要用**：
```powershell
$reportMarkdown = $reportMarkdown -replace [regex]::Escape($placeholder), $chatGPTContent  # ← $chatGPTContent 內若有 $ 會被展開
```

**實作位置**：`fetch-stock-data.ps1` 尾端 `-AskChatGPT` 分支。

---

## askchatgpt-no-auto-retry

**規則**：`-AskChatGPT` 遇到 `ask-chatgpt-web.ps1` FAIL（exit 4 usage limit / exit 5 login / exit 6 page state unknown）時，**保留 FAIL reason 到 `## 展望` 頂端，不 auto-retry**。

**為什麼**：呼應 `[[ask-chatgpt-web-script]]` KNOWLEDGE.md § `log-first-fix-on-confirmed-cause` 方法論——auto-retry 會遮蔽 root cause，遇到 flake 應先蒐集 forensic 資料（ask-chatgpt-web 已在 exit 6 分支自動 dump DIAG）。

**Cold-start flake 的實際處置**：使用者第一次呼叫某天遇到 exit 6，script 走 FAIL 分支照常存檔並顯示警告；使用者直接重跑通常會 PASS（cold-start 現象，第二次 Chrome 已 warm）。

---

## report-skeleton-composition-order

**骨架區塊順序**（由 `New-ReportMarkdown` 產出，line 243 起）：

1. 標題 + 查詢日期
2. `## 資料來源`
3. `## 本週股價`（含日線表）
4. `## 大盤對照（加權指數 TAIEX）`
5. `## 除權息資訊`
6. `## 三大法人買賣超摘要`
7. `## 同業比較`（**條件**：有 `-PeerCodes` 才有）
8. `## 資料品質提醒`（**條件**：`newDataQualityFlags` 非空才有）
9. `## 展望`（佔位或 ChatGPT 填入）
10. `## 資料來源連結`（佔位或 ChatGPT 標註填入）

**新增區塊時**：
- 決定新區塊該插在哪個位置（例如「基本面指標」該放三大法人之後、同業比較之前）
- `New-ReportMarkdown` 內按上表順序 append `$lines`
- 對應更新 SKILL.md 的 script content INDEX

---

## edit-tool-only-for-script-changes

**規則**：改 `fetch-stock-data.ps1` **一律用 Edit 工具**（差異式編輯），不要用 Write 整檔重寫。

**為什麼**：Write 會遺失 UTF-8 BOM（見 [[utf8-bom-required-for-cjk-props]]）。

**例外**：真的需要整檔重寫時，事後手動確認 BOM（用 hex viewer 或 `Get-Content -Encoding Byte -TotalCount 3`，應該看到 `EF BB BF`），或用 `Out-File -Encoding UTF8` 補回。

---

## write-tool-drops-bom-add-back-with-utf8encoding

**問題**：Write tool 建立新 `.ps1` 檔案時**不寫 UTF-8 BOM**；若檔案含中文字元（string literal、comment、XAML 內文），PowerShell 5.1 在 CP950 locale 環境下會用 ANSI 解讀而 parse 失敗或 property lookup mojibake。

**表現**：檔案剛建好時 syntax 檢查會過（parser 用 CLR 解，不受 codepage 影響）；實際跑起來，字串常值與 comment 內的 CJK 字元變成亂碼。GUI 標題還 OK（XAML 走 XML entity 或 XAML 自己 UTF-8 parse），但 `$var = "中文"` 這種 PowerShell 常值就死了。

**修法**（每次 Write 新增含 CJK 的 .ps1 檔後執行一次）：
```powershell
$p = "<path-to-new-ps1>"
$content = [System.IO.File]::ReadAllText($p, [System.Text.Encoding]::UTF8)
[System.IO.File]::WriteAllText($p, $content, [System.Text.UTF8Encoding]::new($true))
# 驗證：前 3 bytes 應為 239, 187, 191
[System.IO.File]::ReadAllBytes($p)[0..2] -join ','
```

**替代方案**：用 Edit tool 逐段編輯已有 BOM 的檔案（Edit 保留原編碼）；但新檔案第一次一定要 Write，就一定要補 BOM。

**相關**：[[utf8-bom-required-for-cjk-props]]（同一根因，不同觸發時機）。

---

## gui-dispatches-not-embeds

**規則**：`gui.ps1` 不 embed `fetch-stock-data.ps1` 的邏輯，一律以 `powershell.exe -File fetch-stock-data.ps1 <args>` 方式呼叫。

**為什麼**：
1. **Claude Code 相容性**：subagent / slash command / 手動 CLI 呼叫走的是同一支 `fetch-stock-data.ps1`；GUI 也走同一支。任何新能力（新參數、新輸出欄位）加到 fetch script 後，GUI 自動受益，不需要同步兩份程式碼。
2. **失敗隔離**：GUI 的 UI 執行緒跟 fetch script 的 error / exception 完全隔離——fetch script 出錯只影響那個 subprocess 的 exit code + stderr，UI 主流程用 `$LASTEXITCODE` 判斷後顯示 status，不會 crash 整個視窗。
3. **debug 對稱性**：從 GUI 觸發跟從 CLI 觸發的行為完全一致；使用者反映的 bug 可以直接用 CLI 重現，不需要 attach debugger 到 WPF process。

**含意**：GUI 只做「使用者輸入解析 → 呼叫 fetch script → 展示結果」三段。不做任何 fetch script 該做的事（不重算 metadata、不重排 markdown、不自己組 ChatGPT prompt）。若發現 GUI 內開始寫「業務邏輯」，該邏輯要往 fetch script 移。

---

## Version history compact

- **v1.1.0** (2026-08-12) — 新增 `gui.ps1`（WPF 視窗）+ `stock-query.cmd`（雙擊 launcher）。GUI 一路呼叫既有 `-AskChatGPT` pipeline，不 embed 邏輯，Claude Code 使用路徑不變。
- **v1.0.0** (2026-08-12) — 資產化：把散在 memory `home/project_stock_query_tool.md` 的方案 1-7 完整能力補足成 asset-set 4 檔（PURPOSE / SKILL / KNOWLEDGE / CHECKLIST）。腳本本身無 breaking change；歷史演進見 git log。
