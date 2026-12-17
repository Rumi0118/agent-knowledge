---
name: weather-cwa-commute
description: 查詢台灣通勤路線精確降雨機率時使用。透過中央氣象署(CWA)開放資料平台官方API取得逐3小時鄉鎮降雨機率，取代爬取商業氣象網站（AccuWeather/Weather.com等JS動態網站爬不到精確數字）的做法；同時包含這台Windows機器上用PowerShell解析CWA JSON的正確流程（避開python3 stub失效、中文編碼亂碼等已知地雷）。
version: v1.0.0
---

## Loading

When this asset is loaded, before doing any work:

1. Read `README.md` to confirm what "done" looks like.
2. If the current task conflicts with README, stop and clarify with the user before proceeding.

This block runs at load time — it is the self-check that binds every session to README before any action is taken.

---

## 適用範圍/觸發條件
查詢通勤路線或特定鄉鎮的精確降雨機率，特別是需要「真數字、不是估的」的情境。

## 執行流程（SOP）

### Step 1：取得 CWA API 授權碼
從本機 settings 裡找 `opendata.cwa.gov.tw` 的 curl 指令，取出 `Authorization=CWA-xxx` 字串。詳見 memory `reference_cwa_opendata_api`。

### Step 2：選 dataset ID

| 縣市 | Dataset ID |
|------|-----------|
| 臺北市（逐 3 小時）| `F-D0047-061` |
| 新北市（逐 3 小時）| `F-D0047-069` |
| 其他縣市 | 用 WebSearch 查「CWA opendata F-D0047 鄉鎮天氣預報 dataset id `<縣市>`」，不要用猜的 |

### Step 3：下載資料
```bash
curl -s "https://opendata.cwa.gov.tw/api/v1/rest/datastore/{dataset_id}?Authorization={key}&format=JSON" \
  -o <scratchpad路徑>.json
```

### Step 4：解析（用 PowerShell）
```powershell
$data = Get-Content -Raw -Encoding UTF8 "<scratchpad路徑>.json" | ConvertFrom-Json
```

**注意**：`python3` 在這台機器（Windows）是損毀的 WindowsApps stub，永遠回傳 exit code 49、無輸出。一律用 PowerShell。

若要把解析邏輯存成可重複使用的 `.ps1` 腳本（內含中文字串如「3小時降雨機率」）：
- **不能用 Write 工具寫檔**——存出來的檔案沒有 UTF-8 BOM，PowerShell 5.1 執行時中文讀成亂碼、拋出 parser error
- 改用 PowerShell 自己的 `Set-Content -Encoding UTF8` 寫入（帶 BOM）
- 呼叫時用變數傳中文參數，不用 CLI 字串：`$d = @("蘆洲區"); & script.ps1 -Districts $d`（CLI 字串傳中文參數會被靜默吃掉）

### Step 5：取目標資料
從 JSON 結果比對 `LocationName` 找目標鄉鎮，取：
- `3小時降雨機率`（PoP）
- `天氣現象`（Wx）
- `溫度` 相關欄位

### Step 6：回報原則
- **取最大風險值**，不做平均——路線只要一段淋雨，整趟通勤就被鎖死
- **出發時間橫跨 CWA 3 小時區間邊界**（例如 17:30–18:40 橫跨 15:00-18:00 和 18:00-21:00 兩區間）時，分段列出，不合併成一個籠統數字

### 補充：如果是寫獨立 PowerShell 腳本/程式（不透過 Bash curl）

Step 3-4 用「Bash curl 下載 → PowerShell 讀存好的檔案」可以繞開下面兩個坑。但如果是寫一個獨立跑的 PowerShell 程式（例如桌面 app、排程腳本），程式本身要直接呼叫 API，就會踩到：

- **`Invoke-RestMethod` / `Invoke-WebRequest` 會把 CWA 回應的中文解碼成亂碼**（UTF-8 被誤判成 Latin-1），導致 `LocationName` 比對全部落空、悄悄回傳空結果、不會報錯。這跟「Write 工具存檔沒 BOM」是不同的坑，發生在直接呼叫 API 的當下，不是存檔讀檔。修法：改用位元組層級手動解碼，不要用 `Invoke-RestMethod`：
  ```powershell
  $wc = New-Object System.Net.WebClient
  $bytes = $wc.DownloadData($url)
  $json = [System.Text.Encoding]::UTF8.GetString($bytes)
  $resp = $json | ConvertFrom-Json
  ```
- **降雨機率欄位可能是字串 `"-"`**（氣象署還沒精算出來，通常發生在 3 天以後的資料），直接 `[int]$value` 轉型會丟例外。要先檢查再轉型：
  ```powershell
  if ($rawValue -match '^\d+$') { $pop = [int]$rawValue } else { $pop = $null }
  ```
  遇到 `$null` 時，UI/回報不要靜默略過該時段，要顯示「氣象署尚未公布這個時段的精確降雨機率」之類的說明，讓使用者知道不是查詢失敗。

## 禁止事項
- 不要用 WebFetch 硬爬 AccuWeather、Weather.com 這類動態載入網站——爬不到真數字，硬編會誤導使用者
- 不要在沒驗證 dataset ID 正確性時用猜的代碼直接查——查不到資料就空手回報，不要編數字
- 不要把 CWA 授權碼原文寫進會被 git 備份的 memory 檔案——金鑰只存在 settings.local.json，memory 只記指引（見 `reference_cwa_opendata_api`）

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `README.md` — understand the intended outcome.
2. Check the personal LLM wiki for any prior caveat matching the current task.
3. Use the capabilities listed in this SKILL to reach the outcome.
4. Self-review against `README.md`'s goal-form bullets before declaring done.
5. If a new error or caveat surfaces that future runs should avoid, record it via `/wiki-save` to the personal LLM wiki instead of an asset-local file.
6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
7. Deliver only when the goal bullets are satisfied.
