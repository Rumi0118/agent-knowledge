---
name: finance-verify-twse-data
description: 查證台股股價、月營收、季度財報數字時使用。透過證交所 TWSE OpenAPI 下載並比對真實數字，避免引用未經查證的網路資訊；同時包含在這台 Windows 機器上下載/解析 JSON 的正確流程（避開 WebFetch 摘要漏資料、python stub 失敗等已知地雷）。
version: v1.0.0
---

## Loading

When this asset is loaded, before doing any work:

1. Read `README.md` to confirm what "done" looks like.
2. If the current task conflicts with README, stop and clarify with the user before proceeding.

This block runs at load time — it is the self-check that binds every session to README before any action is taken.

---

## 適用範圍/觸發條件
使用者詢問任何台股個股的股價、月營收、季度財報（損益表）數字，或需要跟證交所比對已知數字時觸發。

## 執行流程（SOP）

### Step 1 — 依需求選擇對應的 TWSE OpenAPI 端點
- **股價（前一交易日收盤）**：`GET https://openapi.twse.com.tw/v1/exchangeReport/STOCK_DAY_ALL`
  - 全上市清單，用 `Code` 篩選個股
  - 欄位：Date（民國年）、Code、Name、OpeningPrice、HighestPrice、LowestPrice、ClosingPrice、Change、TradeVolume、TradeValue、Transaction
  - 注意：Date 是最近一個已收盤的交易日，不是即時盤中價，回答時要明確標註資料日期
- **月營收**：`GET https://openapi.twse.com.tw/v1/opendata/t187ap05_L`
  - 用 `公司代號` 篩選
  - 關鍵欄位：資料年月（民國 yyyMM）、營業收入-當月營收、上月比較增減(%)、去年同月增減(%)、累計營業收入-當月累計營收、累計營業收入-前期比較增減(%)（單位：千元）
- **季度綜合損益表（財報）**：`GET https://openapi.twse.com.tw/v1/opendata/t187ap06_L_ci`
  - 用 `公司代號` + `季別` 篩選；同批資料通常只含當期最新公布的季別（Q1 約 5 月中後、Q2 約 8 月中後才更新）
  - 關鍵欄位：年度、季別、營業收入、營業毛利（毛損）、營業利益（損失）、稅前淨利（淨損）、本期淨利（淨損）、基本每股盈餘（元）（單位：千元，EPS 除外）
- **公司基本資料（容易誤認成財報，也用來做名稱查代號）**：`GET https://openapi.twse.com.tw/v1/opendata/t187ap03_L`
  - 回傳的是公司登記資訊（董事長、上市日期、實收資本額、已發行股數），**不是**損益數字，查獲利要用 t187ap06_L_ci
  - 含「公司代號」「公司簡稱」「公司名稱」，可用簡稱/名稱模糊比對反查代號
- **個股股價歷史（整月每日 OHLC）**：`GET https://www.twse.com.tw/rwd/zh/afterTrading/STOCK_DAY?response=json&date=<YYYYMMDD>&stockNo=<代號>`
  - 注意是 `www.twse.com.tw`（不是 `openapi.twse.com.tw`），一樣是證交所官方網域，但走的是舊版端點格式，不是 OpenAPI
  - `date` 只要落在想查的月份內即可（回傳整月），`data` 每一列是**純陣列**（`["115/07/17","97,362,670",...,"2,290.00","-180.00","1,150,086",""]`），不是物件——PowerShell 用 `ConvertTo-Json` 重新序列化陣列的陣列時會顯示成 `{value:[...], Count:N}` 的假象，那只是顯示用的包裝，實際存取要直接當陣列索引（`$row[0]`、`$row[6]` 等），不要寫成 `$row.value`（2026-07-18 因此踩過一次 null array 的 bug）
  - 用 STOCK_DAY_ALL（前一交易日）沒辦法看一週趨勢時，改用這個端點抓整月
- **三大法人買賣超（籌碼面）**：`GET https://www.twse.com.tw/rwd/zh/fund/T86?response=json&date=<YYYYMMDD>&selectType=ALL`
  - 一樣是 `www.twse.com.tw`（證交所官方網域），**單日快照**，不是月資料——要看一週趨勢得逐日呼叫 5 次（一天一個 `date` 參數）
  - `data` 每列 19 欄（純陣列）：[0]證券代號 [1]證券名稱 [2-4]外陸資買/賣/買賣超(不含外資自營商) [5-7]外資自營商買/賣/買賣超 [8-10]投信買/賣/買賣超 [11]自營商買賣超合計 [12-14]自營商(自行買賣) [15-17]自營商(避險) [18]三大法人買賣超合計
  - 最常引用的是 [4](外資)、[10](投信)、[11](自營商合計)、[18](三大法人合計)
  - 這個資料集本身就在證交所官方網域下，不算「第三方來源」，不需要額外查證比對；但如果之後改用非 twse.com.tw 網域的籌碼資料，要在回答裡特別標註來源並提醒未經證交所比對

### Step 2 — 下載原始 JSON，不要只靠 WebFetch 摘要
WebFetch 會用小模型摘要內容，遇到像 STOCK_DAY_ALL 這種上千筆的大型陣列時可能找不到指定的那一筆（實測查 7786 時 WebFetch 找不到，直接下載比對才成功）。一律用：
```bash
curl -s "<endpoint>" -o "<scratchpad路徑>/xxx.json"
```
下載到當次任務的 scratchpad 目錄。**這個形式（`curl -s "https://openapi.twse.com.tw/...`）已經在 `~/.claude/settings.json` 登記自動允許（域名前綴比對），不用每次手動核准；`curl -s "https://www.twse.com.tw/rwd/...` 這個前綴也一樣登記過了。如果改成別的寫法（例如加 `-L`、換成 `Invoke-WebRequest`）就不會命中，會重新跳出確認。**

### Step 3 — 下載路徑要放在 scratchpad 的 Windows 路徑，不要用 Bash 的 `/tmp`
Bash（Git Bash）裡的 `/tmp` 是 Git Bash 自己的檔案系統視角，Grep / Read 等工具用 Windows 路徑看不到，會報 "Path does not exist"。在 Bash 裡用 `/c/Users/...` 這種形式寫入 scratchpad 目錄的實體路徑，之後 Grep/Read/PowerShell 才讀得到同一個檔案。

### Step 4 — 用 PowerShell 解析 JSON，不要用 python/python3
這台機器 PATH 上的 `python`/`python3` 只是 Windows Store 的執行別名（App Execution Alias），並非真正安裝的 Python，透過 Bash 呼叫會直接失敗（exit code 49，無任何輸出）。可靠做法：
```powershell
Get-Content "<scratchpad路徑>\xxx.json" -Raw -Encoding UTF8 | ConvertFrom-Json | Where-Object { $_.'公司代號' -eq '<代號>' } | ConvertTo-Json -Depth 5
```
**指令要直接以 `Get-Content "<USER-HOME>\AppData\Local\Temp\claude\...` 開頭**（單行 pipeline，不要先寫 `$path = ...` 賦值再用變數），因為 `~/.claude/settings.json` 登記的自動允許規則是比對這個開頭前綴，只認扣進 scratchpad 溫度目錄樹（`<USER-HOME>\AppData\Local\Temp\claude\`）底下的讀取。用 `$path = ` 開頭或讀取目錄樹外的路徑都不會命中，會重新跳出確認（2026-07-17 實測發現）。

### Step 5 — 回答時明確標註資料日期與來源
股價要註明是「最近一個交易日收盤」還是即時（TWSE OpenAPI 沒有即時盤中價，只有前一交易日收盤）。若查不到、或跟其他來源對不上，寧可不給數字，也不要提供未經比對的數字。

### Step 6 — 維護 `fetch-stock-data.ps1`（或任何持久化 PowerShell script）時的已知地雷

這幾個是 2026-07-18/19 建置 `<WORK-SCRIPT>\stock-query\fetch-stock-data.ps1` 時實際踩過的坑，動手改這支 script（或任何常駐 .ps1）前先看一次，避免重複試錯：

- **除權息端點不是 `TWTB4U`，是 `TWT48U_ALL`**：`TWTB4U` 的 `Suspension` 欄位字面像「除權息」，實際定義是「暫停現股賣出後現款買進當沖註記」（當沖限制），跟除權息無關——曾經因此誤判 0050／2330 在某天「除息」，其實是當沖限制公告。要判斷近期除權息安排，改用 `GET https://openapi.twse.com.tw/v1/exchangeReport/TWT48U_ALL`，欄位含 `Exdividend`（除權/息）、`CashDividend`（現金股利）、`StockDividendRatio`（無償配股率）。
- **Write 工具會讓 .ps1 檔失去 UTF-8 BOM，Edit 工具不會**：Windows PowerShell 5.1 沒有 BOM 時會用系統預設編碼（非 UTF-8）讀取 script 原始碼，導致腳本裡的中文屬性名稱字串常值（例如 `'公司簡稱'`）在解析時被讀錯，可能表現成 parse error（`Unexpected token '}'`），也可能不報錯但邏輯悄悄失效（例如比對永遠 false）。**每次用 Write 工具整檔重寫 .ps1 後，一定要立刻用 PowerShell 重新存檔補回 BOM**：
  ```powershell
  $content = Get-Content "<script路徑>" -Raw -Encoding UTF8
  $content | Out-File -FilePath "<script路徑>" -Encoding UTF8
  ```
  （Windows PowerShell 5.1 的 `Out-File -Encoding UTF8` 預設會加 BOM，這點跟 pwsh/Core 不同）。改用 **Edit 工具**（差異式編輯，不是整檔重寫）通常不會動到既有 BOM，是比較安全的維護方式；只有整段重寫（Write）才需要事後補 BOM。
- **同一個 TWSE 端點，回傳陣列的包裝方式可能不同，寫死假設會出錯**：`STOCK_DAY` 的 `data` 是「陣列包陣列」；`FMTQIK`（大盤指數）則是直接回傳一個**扁平陣列**，沒有外層 `{value:[...]}` 包裝——曾經誤寫成 `$market.value` 抓不到資料。每加一個新端點，先實際下載一筆資料觀察真實結構，不要照抄別的端點的存取寫法。
- **PowerShell 用 `ConvertTo-Json` 重新序列化「陣列的陣列」時會顯示成 `{value:[...], Count:N}` 的假象**：這只是 `ConvertTo-Json` 的顯示包裝，不是 `ConvertFrom-Json` 解析出來的真實物件結構；真實存取時每一列本身就是陣列，用 `$row[0]`、`$row[6]` 索引，不要寫成 `$row.value`（不然會在後續處理時丟出 "Cannot index into a null array"）。
- **PowerShell `Where-Object` 篩選結果剛好一筆時是單一物件，不是陣列，沒有 `.Count`**：`$match = $exdiv | Where-Object {...}` 如果剛好比對到一筆，`$match` 會是單一 PSCustomObject 而不是陣列，這個物件沒有 `.Count` 屬性，存取 `$match.Count` 會回傳 `$null`；而 PowerShell 裡 `$null -gt 0` 會被當成 `0 -gt 0` 判定為 `$false`，導致像 `if ($match -and $match.Count -gt 0)` 這種寫法在「剛好一筆」的情況下整個條件悄悄判定為 false（2026-07-19 加除權息預先格式化欄位時，測試確定有除權息公告的 7786/9958，`hasRecentExDividend` 卻一直顯示 false，才抓到這個 bug）。正確寫法：先用 `@()` 強制包成陣列再取 `.Count`（`if ($match -and (@($match).Count -gt 0))`），或者更簡單直接用 `if ($match)` 判斷真值即可，不需要刻意檢查 Count。

## 邊界與禁止事項
- 不要用 WebFetch 直接對 STOCK_DAY_ALL 這類大型陣列做「摘要式」查詢來取得精確數字，一定要下載原始 JSON 自行比對。
- 不要嘗試用 python/python3 處理資料，這台機器上一定失敗。
- 不要把下載的檔案存到 Bash 的 `/tmp`，之後其他工具讀不到。
- 不要把 t187ap03_L（公司基本資料）誤當財報使用。
- 沒有查到 100% 確定的數字時，不要用其他來源的資訊硬湊出答案。
- curl 下載一律用 `curl -s "https://openapi.twse.com.tw/..."` 這個固定寫法（自動允許規則比對這個前綴），PowerShell 解析一律以 `Get-Content "<USER-HOME>\AppData\Local\Temp\claude\..."` 開頭，不要換寫法或先用變數賦值，否則會繞過自動允許、重新跳出確認。

---

## 持股背景（存檔，鎖定為對話基礎背景）

**目前庫存**
- 東方風能 (7786)：購入價 153，兩張

**購入時的判斷依據**
- 看好營收表現與長期合約
- 原本預期股價可上看 200～250

**同產業比較標的（一併追蹤）**
- 世紀鋼 (9958)
- 世紀風電 (2072)

**夫人的持股（另一個追蹤標的）**
- 元大台灣50 (0050)：購入價不明，無法提供成本，因此**不做損益/報酬率分析**
- 追蹤目的：單純想了解近況與後續發展（例如成分股調整、配息、大盤連動），不涉及買賣建議

除非使用者明確表示要更新，否則這份持股背景應鎖定為對話基礎，不應被之後的閒聊內容覆蓋或干擾。若使用者更新持股或目標價，應同步更新此檔案。

## 語氣與查證政策

**語氣**：回答要平和、客觀，不使用聳動或誇張的語言。

**資料來源權威性**：以證交所 OpenAPI（https://openapi.twse.com.tw/）作為主要資料來源。

**數字查證原則**：
- 若無法從證交所 OpenAPI 取得 100% 同步且確定無誤的數據，寧可不給數字，也絕不提供任何未經比對的即時報價。
- 從網路其他來源抓取到的股價資訊，都必須先經過證交所 API 比對確認無誤，才能提供給使用者。

**延伸分析**：除了直接持股外，也要主動納入同產業相關個股的狀況一併判斷（世紀鋼 9958、世紀風電 2072），以及其他認為需要考量的因素，這部分可以自由發揮、拉高分析層級。

**0050 的特別規則**：沒有成本價，回答時只提供淨值/股價/配息等客觀近況，不計算損益、不做買賣建議。

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `README.md` — understand the intended outcome.
2. Check the personal LLM wiki for any prior caveat matching the current task.
3. Use the capabilities listed in this SKILL to reach the outcome.
4. Self-review against `README.md`'s goal-form bullets before declaring done.
5. If a new error or caveat surfaces that future runs should avoid, record it via `/wiki-save` to the personal LLM wiki instead of an asset-local file.
6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
7. Deliver only when the goal bullets are satisfied.
