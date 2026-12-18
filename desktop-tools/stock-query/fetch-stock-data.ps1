<#
股票查詢資料蒐集腳本 — 供 stock-query-runner subagent 呼叫使用
資料來源與解析方式遵循 SKILL: finance-verify-twse-data 的規則
(openapi.twse.com.tw + www.twse.com.tw/rwd 兩個網域，PowerShell 解析，不用 python)

用法:
  # 用名稱查代號(公司名稱模糊比對)
  .\fetch-stock-data.ps1 -Name "東方風能" -OutDir "<暫存目錄>"

  # 用代號抓完整資料(股價本週history + 大盤 + 除權息旗標 + 三大法人買賣超，選配月營收/季報)
  .\fetch-stock-data.ps1 -Code "7786" -OutDir "<暫存目錄>" [-IncludeRevenue] [-IncludeFinancials]

  # 同業比較：主要代號 + 多個同業代號一次抓齊，summary 裡會多出 peers(每檔同業各自完整資料)
  # 跟 peerComparison(主要代號+同業並排比較表，方便直接讀取不用自己拼)
  .\fetch-stock-data.ps1 -Code "7786" -PeerCodes "9958","2072" -OutDir "<暫存目錄>"

  # 報告 Markdown 骨架(方案 6)：帶 -GenerateReport 時，改印出/存檔 Markdown 骨架字串(而不是 JSON)，
  # 固定格式的表格部分(股價週趨勢/大盤對照/除權息/三大法人/同業比較)由 script 產生，
  # subagent 只需要用 WebSearch 補「展望」段落的佔位區塊，不用自己從頭排版整份報告
  .\fetch-stock-data.ps1 -Code "7786" -PeerCodes "9958","2072" -OutDir "<暫存目錄>" -GenerateReport

籌碼面(三大法人買賣超)資料來源是 www.twse.com.tw/rwd/zh/fund/T86，跟股價一樣是證交所官方網域，
不是第三方資料，不用額外查證比對；但這個端點是「單日快照」不是月資料，所以會逐日迴圈抓最近 5 個
交易日(比照主要代號股價本週資料的日期)組成一週趨勢，一次查詢會多打 5 次 API。這 5 次是以「日期」
為單位下載(每個交易日的 T86 全市場快照只下載一次)，主要代號跟所有同業代號共用同一份下載結果各自
篩選比對，不會因為同業數量增加而重複下載同一天的 T86 資料。

輸出:
  - $OutDir 底下的原始 JSON + 一份 summary_<Code>.json(結構化摘要，供 subagent 直接讀取分析)
  - exDividendInfo：除權息預先格式化欄位(方案 5)，主要代號跟每檔同業都有一份，欄位含
    hasRecentExDividend(布林)/exDate(ISO日期)/type(息、權、權息)/cashDividendPerShare/
    stockDividendRatio/daysFromToday(正=未來、負=已過)/status(upcoming/today/past)。
    exDividendFlag(比對到的原始那一列，未格式化)仍保留，供核對格式化邏輯用。
  - $MetaDir(預設 <WORK-SCRIPT>\stock-query\metadata，跨次查詢持續累積、不像 $OutDir 是暫存)
    底下的 <Code>.json / market_index.json：每個歷史交易日的數值 + 來源 URL + 抓取時間戳。
    每次重新抓資料時，會拿新抓到的值跟這個檔案裡同一天的舊值比對；
    同一個歷史交易日的數字理論上不該變動，如果變了就會被記錄成 flags(標記)，
    寫回檔案永久保留，同時也會回傳「這次新偵測到的 flags」讓呼叫者知道可能要修正 script 或進一步查證。
  - -GenerateReport 時：不印 JSON，改印出 Markdown 骨架字串(同時存成 $OutDir\report_skeleton_<Code>.md)。
    骨架涵蓋股價週趨勢表(含大盤對照)、除權息資訊、三大法人買賣超摘要、(有 -PeerCodes 才有)同業比較表、
    資料日期/來源標註、資料品質提醒(有 newDataQualityFlags 才有)，並留一個「## 展望」佔位區塊
    (`<待補充：請根據 WebSearch 產業動態與公司近況補充質化分析>`) 跟「## 資料來源連結」佔位區塊，
    給 subagent 用 WebSearch 補質化內容後直接填入存檔，不用自己從頭排版整份報告。
#>

param(
    [string]$Code,
    [string]$Name,
    [Parameter(Mandatory=$true)][string]$OutDir,
    [string]$MetaDir = "<WORK-SCRIPT>\stock-query\metadata",
    [switch]$IncludeRevenue,
    [switch]$IncludeFinancials,
    [string[]]$PeerCodes = @(),
    [switch]$GenerateReport,
    # AskChatGPT(方案 7，2026-08-12 新增)：帶此 switch 時，script 產完骨架後會把量化資料
    # 丟給 ChatGPT 網頁版(呼叫 ask-chatgpt-web.ps1)拿質化分析，直接填進「## 展望」佔位區塊，
    # 完全取代原本 subagent 用 WebSearch 補展望的流程。使用此 switch 會自動觸發 -GenerateReport
    # (骨架是填入目標，沒有骨架就沒東西可填)。
    # ChatGPT 回答為準的範圍：僅「## 展望」段落的質化敘述；量化數字仍以 script 從證交所抓的為準，
    # ChatGPT 若做出方向不同的判讀，會由 prompt 指令要求它在展望段落內明確標註落差。
    # 失敗時(exit 4 usage limit / exit 6 page state unknown 等)不 auto-retry，
    # 保留原佔位文字並在展望段落頂端插入 FAIL reason 警示，報告仍照常存檔。
    [switch]$AskChatGPT,
    # 回溯歷史週用(2026-07-21新增)：格式 yyyyMMdd(西元)，指定後「本週」窗口改成
    # 以這個日期為基準往前抓最近幾個交易日，而不是查詢當下的最新交易日。
    # 例如要查 2026-07-13~07-17 那一週，帶 -AsOfDate "20260717" 即可。
    # 不帶此參數時行為不變(用查詢當下最新資料)。除權息資訊(exDividendInfo)
    # 仍以實際系統今天為準，因為那是前瞻性公告資訊，不隨歷史回溯窗口變動。
    [string]$AsOfDate = $null
)

# -AskChatGPT 自動觸發 -GenerateReport(骨架是填入目標)
if ($AskChatGPT -and -not $GenerateReport) {
    $GenerateReport = $true
}

$ErrorActionPreference = "Stop"

if (-not (Test-Path $OutDir)) {
    New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
}
if (-not (Test-Path $MetaDir)) {
    New-Item -ItemType Directory -Force -Path $MetaDir | Out-Null
}

function ConvertTo-PlainNumber($s) {
    if ($null -eq $s -or $s -eq "") { return 0 }
    return [double]("$s" -replace ',', '')
}

# TWT48U_ALL 的 Date 欄位是民國年 yyyMMdd(例如 "1150728" = 2026-07-28)，轉成 ISO 日期字串。
function ConvertFrom-RocDate($rocStr) {
    if ($null -eq $rocStr -or "$rocStr" -eq "") { return $null }
    $s = "$rocStr"
    $yearPart = $s.Substring(0, $s.Length - 4)
    $monthPart = $s.Substring($s.Length - 4, 2)
    $dayPart = $s.Substring($s.Length - 2, 2)
    return "{0}-{1}-{2}" -f ([int]$yearPart + 1911), $monthPart, $dayPart
}

function Get-Json($Url, $FilePath) {
    curl.exe -s $Url -o $FilePath
    if (-not (Test-Path $FilePath) -or (Get-Item $FilePath).Length -eq 0) {
        throw "下載失敗或空回應: $Url"
    }
    return Get-Content $FilePath -Raw -Encoding UTF8 | ConvertFrom-Json
}

# 把新抓到的資料跟 metadata 檔裡的舊值比對，回傳「這次新偵測到」的落差清單，
# 並把最新值 + 來源 URL + 抓取時間戳整批寫回 metadata 檔(永久保留，含歷史 flags)。
function Update-Metadata {
    param(
        [string]$MetaFile,
        [string]$KeyField,
        [array]$NewRecords,
        [string]$SourceUrl
    )

    $now = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    $existing = @{}
    $allFlags = @()

    if (Test-Path $MetaFile) {
        $loaded = Get-Content $MetaFile -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($loaded.records) {
            foreach ($p in $loaded.records.PSObject.Properties) { $existing[$p.Name] = $p.Value }
        }
        if ($loaded.flags) { $allFlags = @($loaded.flags) }
    }

    $newFlags = @()
    foreach ($rec in $NewRecords) {
        $key = "$($rec.$KeyField)"
        if ($existing.ContainsKey($key)) {
            $old = $existing[$key]
            foreach ($prop in $rec.PSObject.Properties.Name) {
                if ($prop -eq $KeyField) { continue }
                $oldVal = "$($old.$prop)"
                $newVal = "$($rec.$prop)"
                if ($oldVal -ne $newVal) {
                    $newFlags += [PSCustomObject]@{
                        key          = $key
                        field        = $prop
                        oldValue     = $oldVal
                        newValue     = $newVal
                        oldFetchedAt = $old.fetchedAt
                        detectedAt   = $now
                        sourceUrl    = $SourceUrl
                    }
                }
            }
        }
        $rec | Add-Member -NotePropertyName sourceUrl -NotePropertyValue $SourceUrl -Force
        $rec | Add-Member -NotePropertyName fetchedAt -NotePropertyValue $now -Force
        $existing[$key] = $rec
    }

    $allFlags = @($allFlags) + @($newFlags)
    @{ records = $existing; flags = $allFlags } | ConvertTo-Json -Depth 10 | Out-File -FilePath $MetaFile -Encoding UTF8

    return $newFlags
}

function ConvertTo-StockDayRecords($stockDayData) {
    $records = @()
    foreach ($row in $stockDayData) {
        $v = $row
        $parts = $v[0] -split '/'
        $isoDate = "{0}-{1:D2}-{2:D2}" -f ([int]$parts[0] + 1911), [int]$parts[1], [int]$parts[2]
        $records += [PSCustomObject]@{
            date   = $isoDate
            open   = $v[3]
            high   = $v[4]
            low    = $v[5]
            close  = $v[6]
            change = $v[7]
            volume = $v[1]
        }
    }
    return $records
}

function ConvertTo-MarketIndexRecords($marketData) {
    $records = @()
    foreach ($row in $marketData) {
        $d = "$($row.Date)"
        $isoDate = "{0}-{1}-{2}" -f ([int]$d.Substring(0,3) + 1911), $d.Substring(3,2), $d.Substring(5,2)
        $records += [PSCustomObject]@{
            date   = $isoDate
            taiex  = $row.TAIEX
            change = $row.Change
            volume = $row.TradeVolume
        }
    }
    return $records
}

# ---------- 報告 Markdown 骨架產生(方案 6) ----------
# 中文星期縮寫，配合既有報告風格(例如 "07/13 (一)")。
function Get-WeekdayZh($isoDate) {
    $dow = ([datetime]::ParseExact($isoDate, "yyyy-MM-dd", $null)).DayOfWeek
    $map = @{ 'Monday' = '一'; 'Tuesday' = '二'; 'Wednesday' = '三'; 'Thursday' = '四'; 'Friday' = '五'; 'Saturday' = '六'; 'Sunday' = '日' }
    return $map["$dow"]
}

# 沒有值時顯示 "—"，避免 $null 在字串內插時變成空白看起來像格式壞掉。
function Format-Val($v, [string]$Suffix = "") {
    if ($null -eq $v -or "$v" -eq "") { return "—" }
    return "$v$Suffix"
}

function Format-BoolZh($v) {
    if ($null -eq $v) { return "—" }
    if ($v) { return "是" } else { return "否" }
}

function Format-NumberZh($n, [int]$Decimals = 2) {
    if ($null -eq $n -or "$n" -eq "") { return "—" }
    $val = [double]("$n" -replace ',', '')
    return $val.ToString("N$Decimals")
}

function Format-SignedNumberZh($n, [int]$Decimals = 2) {
    if ($null -eq $n -or "$n" -eq "") { return "—" }
    $val = [double]("$n" -replace ',', '')
    $decPart = $(if ($Decimals -gt 0) { "." + ("0" * $Decimals) } else { "" })
    $formatStr = "+#,##0$decPart;-#,##0$decPart;0"
    return $val.ToString($formatStr)
}

function Format-DirectionZh($direction) {
    switch ($direction) {
        "buy"  { return "買超" }
        "sell" { return "賣超" }
        "flat" { return "持平" }
        default { return "—" }
    }
}

# 把 summary(單一代號完整資料，含 peers/peerComparison)轉成 Markdown 報告骨架。
# 固定格式的表格/數據部分由這裡產生，只留「展望」跟「資料來源連結」兩個佔位區塊給 subagent 填質化內容，
# 格式比照既有 reports\ 資料夾裡的報告風格(標題階層、表格語法)。
function New-ReportMarkdown {
    param(
        [Parameter(Mandatory = $true)]$Summary,
        [string[]]$PeerCodesClean = @()
    )

    $queryDateIso = "{0}-{1}-{2}" -f $Summary.queryDate.Substring(0, 4), $Summary.queryDate.Substring(4, 2), $Summary.queryDate.Substring(6, 2)
    $lines = @()

    $lines += "# $($Summary.name) ($($Summary.code)) 近況與展望 — 查詢日期 $queryDateIso"
    if ($Summary.asOfDate) {
        $lines += ""
        $lines += "（本次查詢回溯歷史週，股價/大盤/三大法人窗口以 $($Summary.asOfDate) 為基準日往前抓，非查詢當下最新交易週；除權息資訊仍以實際查詢日 $queryDateIso 為準）"
    }
    $lines += ""

    # ---------- 資料來源標註 ----------
    $stockRows = @($Summary.recentDailyData)
    $lastTradeDateIso = $null
    if ($stockRows.Count -gt 0) {
        $p = $stockRows[-1][0] -split '/'
        $lastTradeDateIso = "{0}-{1:D2}-{2:D2}" -f ([int]$p[0] + 1911), [int]$p[1], [int]$p[2]
    }
    $lines += "## 資料來源"
    $lines += "- 個股股價、大盤指數：TWSE OpenAPI STOCK_DAY / FMTQIK（最近一個交易日收盤為 $(Format-Val $lastTradeDateIso)，屬最近交易日收盤，非即時盤中價）"
    $lines += "- 除權息：TWSE OpenAPI TWT48U_ALL（除權除息預告表，查詢當下公告窗口內資料）"
    $lines += "- 三大法人買賣超：TWSE T86（逐日快照，本週共 $(@($Summary.institutionalTrading).Count) 個交易日）"
    if ($PeerCodesClean.Count -gt 0) {
        $lines += "- 同業比較代號：$($PeerCodesClean -join '、')（同一套證交所資料來源）"
    }
    $lines += "- 質化展望段落(若有)：來自 WebSearch，僅作敘述性補充，不影響以上量化數字"
    $lines += ""

    # ---------- 本週股價(個股) ----------
    $priceRows = $stockRows | Select-Object -Last 5
    $lines += "## 本週股價"
    $lines += ""
    $lines += "| 日期 | 開盤 | 最高 | 最低 | 收盤 | 漲跌 | 成交量(股) |"
    $lines += "|---|---|---|---|---|---|---|"
    foreach ($row in $priceRows) {
        $p = $row[0] -split '/'
        $iso = "{0}-{1:D2}-{2:D2}" -f ([int]$p[0] + 1911), [int]$p[1], [int]$p[2]
        $dateObj = [datetime]::ParseExact($iso, "yyyy-MM-dd", $null)
        $label = "{0:D2}/{1:D2} ({2})" -f $dateObj.Month, $dateObj.Day, (Get-WeekdayZh $iso)
        $lines += "| $label | $($row[3]) | $($row[4]) | $($row[5]) | $($row[6]) | $($row[7]) | $($row[1]) |"
    }
    $lines += ""
    $lines += "本週漲跌幅：**$(Format-Val $Summary.weeklyChangePercent '%')**（大盤同期 $(Format-Val $Summary.marketWeeklyChangePercent '%')，相對大盤強弱 $(Format-Val $Summary.relativeToMarket '%')）"
    $lines += ""
    if ($Summary.volumeAnomaly) {
        $lines += "量能異常：是（最新交易日量為前期均量的 $(Format-Val $Summary.volumeRatio) 倍，屬異常放量）"
    } else {
        $lines += "量能異常：否（最新交易日量為前期均量的 $(Format-Val $Summary.volumeRatio) 倍）"
    }
    $lines += ""

    # ---------- 大盤對照 ----------
    $lines += "## 大盤對照（加權指數 TAIEX）"
    $lines += ""
    $lines += "| 日期 | 收盤指數 | 漲跌 |"
    $lines += "|---|---|---|"
    $marketRows = @($Summary.marketIndexRecent) | Select-Object -Last 5
    foreach ($row in $marketRows) {
        $d = "$($row.Date)"
        $iso = "{0}-{1}-{2}" -f ([int]$d.Substring(0, 3) + 1911), $d.Substring(3, 2), $d.Substring(5, 2)
        $dateObj = [datetime]::ParseExact($iso, "yyyy-MM-dd", $null)
        $label = "{0:D2}/{1:D2}" -f $dateObj.Month, $dateObj.Day
        $lines += "| $label | $(Format-NumberZh $row.TAIEX) | $(Format-SignedNumberZh $row.Change) |"
    }
    $lines += ""

    # ---------- 除權息資訊(方案 5 的 exDividendInfo) ----------
    $lines += "## 除權息資訊"
    $lines += ""
    $exdiv = $Summary.exDividendInfo
    if ($exdiv -and $exdiv.hasRecentExDividend) {
        $statusZh = switch ($exdiv.status) {
            "upcoming" { "即將發生" }
            "today"    { "今日" }
            "past"     { "已發生" }
            default    { "$($exdiv.status)" }
        }
        $lines += "- 除權息日：$($exdiv.exDate)（$statusZh，距查詢日 $($exdiv.daysFromToday) 天）"
        $lines += "- 類型：$($exdiv.type)"
        $lines += "- 現金股利：$(Format-Val $exdiv.cashDividendPerShare ' 元/股')"
        $lines += "- 無償配股率：$(Format-Val $exdiv.stockDividendRatio)"
        if ($exdiv.status -eq "past") {
            $lines += "- 注意：除權息已發生，股價基準已調整，比較漲跌時不應與除權息前價格直接對比。"
        }
    } else {
        $lines += "- 目前 TWSE 除權除息預告表（TWT48U_ALL）公告窗口內查無 $($Summary.code) 的除權息安排。"
    }
    $lines += ""

    # ---------- 三大法人買賣超摘要 ----------
    $lines += "## 三大法人買賣超摘要"
    $lines += ""
    $instRows = @($Summary.institutionalTrading)
    if ($instRows.Count -gt 0) {
        $lines += "| 日期 | 外資買賣超(股) | 投信買賣超(股) | 自營商買賣超(股) | 三大法人合計(股) |"
        $lines += "|---|---|---|---|---|"
        foreach ($row in $instRows) {
            $lines += "| $($row.date) | $($row.foreignNet) | $($row.trustNet) | $($row.dealerNet) | $($row.totalNet) |"
        }
        $lines += ""
        $inst = $Summary.institutionalSummary
        if ($inst) {
            $alignedText = if ($inst.alignedWithPriceDirection) { "與股價方向一致" } else { "與股價方向不一致" }
            $lines += "本週三大法人合計**$(Format-DirectionZh $inst.netDirection)** $(Format-NumberZh $inst.weeklyTotalNetSum 0) 股，主導法人為**$(Format-Val $inst.dominantInvestor)**，$alignedText。"
        }
    } else {
        $lines += "本週查無三大法人買賣超資料。"
    }
    $lines += ""

    # ---------- 同業比較(只有帶 -PeerCodes 才輸出，避免留下空表格) ----------
    if ($PeerCodesClean.Count -gt 0 -and $Summary.peerComparison) {
        $lines += "## 同業比較"
        $lines += ""
        $lines += "| 代號 | 名稱 | 本週漲跌幅 | 相對大盤 | 量能異常 | 近期除權息 | 法人動向 | 主導法人 | 與股價一致 |"
        $lines += "|---|---|---|---|---|---|---|---|---|"
        foreach ($peer in @($Summary.peerComparison)) {
            $codeLabel = if ($peer.isPrimary) { "$($peer.code)（主要）" } else { "$($peer.code)" }
            $exLabel = if ($peer.hasRecentExDividend) { "是($(Format-Val $peer.exDividendDate))" } else { "否" }
            $lines += "| $codeLabel | $($peer.name) | $(Format-Val $peer.weeklyChangePercent '%') | $(Format-Val $peer.relativeToMarket '%') | $(Format-BoolZh $peer.volumeAnomaly) | $exLabel | $(Format-DirectionZh $peer.institutionalNetDirection) | $(Format-Val $peer.institutionalDominantInvestor) | $(Format-BoolZh $peer.institutionalAlignedWithPrice) |"
        }
        $lines += ""
    }

    # ---------- 資料品質提醒(只有這次新偵測到落差才輸出) ----------
    $flags = @($Summary.newDataQualityFlags)
    if ($flags.Count -gt 0) {
        $lines += "## 資料品質提醒"
        $lines += ""
        $lines += "本次執行偵測到 $($flags.Count) 筆歷史數字與 metadata 存檔不一致，需人工確認是證交所資料修正還是腳本解析問題："
        foreach ($f in $flags) {
            $lines += "- $($f.key) / $($f.field)：舊值 $($f.oldValue) → 新值 $($f.newValue)（偵測時間 $($f.detectedAt)）"
        }
        $lines += ""
    }

    # ---------- 展望佔位區塊(留給 subagent 填 WebSearch 質化內容) ----------
    $lines += "## 展望"
    $lines += ""
    $lines += "<待補充：請根據 WebSearch 產業動態與公司近況補充質化分析>"
    $lines += ""

    # ---------- 資料來源連結佔位區塊 ----------
    $lines += "## 資料來源連結"
    $lines += ""
    $lines += "<待補充：WebSearch 質化分析引用的新聞/公告連結，格式比照 [標題](URL)>"

    return ($lines -join "`n")
}

# ---------- 名稱查代號模式 ----------
if ($Name -and -not $Code) {
    $companyFile = Join-Path $OutDir "company_list.json"
    $companies = Get-Json "https://openapi.twse.com.tw/v1/opendata/t187ap03_L" $companyFile
    $found = $companies | Where-Object { $_.'公司簡稱' -like "*$Name*" -or $_.'公司名稱' -like "*$Name*" }
    if (-not $found) {
        Write-Output (@{ found = $false; query = $Name } | ConvertTo-Json)
        exit 0
    }
    $result = $found | Select-Object @{n='code';e={$_.'公司代號'}}, @{n='name';e={$_.'公司簡稱'}}
    Write-Output (@{ found = $true; matches = $result } | ConvertTo-Json -Depth 5)
    exit 0
}

if (-not $Code) {
    throw "必須提供 -Code 或 -Name"
}

$today = Get-Date -Format "yyyyMMdd"
$todayDate = (Get-Date).Date

# 回溯歷史週(2026-07-21新增)：$effectiveDate 決定「本週」窗口要抓哪個月份/以哪天為終點，
# $cutoffIso 是同一個日期轉成 ISO 字串，用來把已下載的整月/整批資料過濾到「不晚於這天」，
# 讓後面既有的 Select-Object -Last N windowing 邏輯不用改，自然抓到正確的歷史週。
# 不帶 -AsOfDate 時 $cutoffIso 是 $null，過濾邏輯直接略過，行為跟改動前完全一致。
$effectiveDate = if ($AsOfDate) { $AsOfDate } else { $today }
$cutoffIso = $null
if ($AsOfDate) {
    $cutoffIso = "{0}-{1}-{2}" -f $AsOfDate.Substring(0, 4), $AsOfDate.Substring(4, 2), $AsOfDate.Substring(6, 2)
}

# ---------- 全市場最近一日收盤(比對/找股票名稱用，主要代號+同業共用一份) ----------
$allUrl = "https://openapi.twse.com.tw/v1/exchangeReport/STOCK_DAY_ALL"
$allFile = Join-Path $OutDir "stock_day_all.json"
$all = Get-Json $allUrl $allFile

# ---------- 大盤加權指數(週漲跌對照、系統性風險判斷，主要代號+同業共用一份) ----------
$marketUrl = "https://openapi.twse.com.tw/v1/exchangeReport/FMTQIK"
$marketFile = Join-Path $OutDir "market_index.json"
$market = Get-Json $marketUrl $marketFile
if ($cutoffIso) {
    # 回溯歷史週：跟個股 STOCK_DAY 一樣過濾到「不晚於 AsOfDate」，避免混入之後幾天的指數。
    $market = @($market | Where-Object {
        $d = "$($_.Date)"
        $rowIso = "{0}-{1}-{2}" -f ([int]$d.Substring(0, 3) + 1911), $d.Substring(3, 2), $d.Substring(5, 2)
        $rowIso -le $cutoffIso
    })
}

# ---------- 除權息旗標(近期是否除息/除權，避免誤判股價下跌，主要代號+同業共用一份) ----------
# 注意(2026-07-19 修正)：原本用 TWTB4U，欄位雖然叫 Suspension 但實際定義是
# 「暫停現股賣出後現款買進當沖註記」(當沖限制)，跟除權息完全無關，是舊版的誤用。
# 正確的除權息預告表是 TWT48U_ALL，欄位含 Exdividend(除權/息)、CashDividend(現金股利)、
# StockDividendRatio(無償配股率)等，才是真正判斷近期除權息安排要用的資料。
$exdivUrl = "https://openapi.twse.com.tw/v1/exchangeReport/TWT48U_ALL"
$exdivFile = Join-Path $OutDir "exdiv.json"
$exdiv = Get-Json $exdivUrl $exdivFile

# ---------- 選配: 月營收(全市場清單只下載一次，各代號各自篩選) ----------
$revenueAll = $null
if ($IncludeRevenue) {
    $revenueUrl = "https://openapi.twse.com.tw/v1/opendata/t187ap05_L"
    $revenueFile = Join-Path $OutDir "revenue_all.json"
    $revenueAll = Get-Json $revenueUrl $revenueFile
}

# ---------- 選配: 季度財報(全市場清單只下載一次，各代號各自篩選) ----------
$finAll = $null
if ($IncludeFinancials) {
    $finUrl = "https://openapi.twse.com.tw/v1/opendata/t187ap06_L_ci"
    $finFile = Join-Path $OutDir "financials_all.json"
    $finAll = Get-Json $finUrl $finFile
}

# ---------- metadata 比對:大盤指數(只需比對一次) ----------
$marketRecords = ConvertTo-MarketIndexRecords $market
$marketMetaFile = Join-Path $MetaDir "market_index.json"
$marketFlags = Update-Metadata -MetaFile $marketMetaFile -KeyField "date" -NewRecords $marketRecords -SourceUrl $marketUrl

# ---------- 自動計算：大盤本週漲跌幅(只需算一次，各代號用來算相對強弱) ----------
$marketWeeklyChangePercent = $null
$marketWindow = $market | Select-Object -Last 6
if ($marketWindow.Count -ge 2) {
    $marketBaseline = ConvertTo-PlainNumber $marketWindow[0].TAIEX
    $marketLatest = ConvertTo-PlainNumber $marketWindow[-1].TAIEX
    if ($marketBaseline -gt 0) {
        $marketWeeklyChangePercent = [math]::Round((($marketLatest - $marketBaseline) / $marketBaseline) * 100, 2)
    }
}
$marketRecent = $market | Select-Object -Last 10

# ---------- 個股本月日線快取(避免主要代號被重複下載一次) ----------
$stockDayCache = @{}
function Get-StockDayData($TargetCode) {
    if ($stockDayCache.ContainsKey($TargetCode)) { return $stockDayCache[$TargetCode] }
    $url = "https://www.twse.com.tw/rwd/zh/afterTrading/STOCK_DAY?response=json&date=$effectiveDate&stockNo=$TargetCode"
    $file = Join-Path $OutDir "stock_day_$TargetCode.json"
    $sd = Get-Json $url $file
    if ($cutoffIso) {
        # 回溯歷史週：STOCK_DAY 回傳整月資料，過濾到「不晚於 AsOfDate」，
        # 讓後面既有的 Select-Object -Last N 邏輯自然抓到正確的歷史週，不用另外改動。
        $filtered = @($sd.data | Where-Object {
            $p = $_[0] -split '/'
            $rowIso = "{0}-{1:D2}-{2:D2}" -f ([int]$p[0] + 1911), [int]$p[1], [int]$p[2]
            $rowIso -le $cutoffIso
        })
        $sd = [PSCustomObject]@{ data = $filtered }
    }
    $stockDayCache[$TargetCode] = $sd
    return $sd
}

# ---------- 三大法人買賣超(籌碼面)：T86 是單日快照，以「日期」為單位下載，
# 主要代號+所有同業代號共用同一份下載結果各自篩選，不會因同業數量增加而重複下載同一天資料 ----------
$primaryStockDay = Get-StockDayData $Code
$recentTradeDates = ($primaryStockDay.data | Select-Object -Last 5) | ForEach-Object {
    $parts = $_[0] -split '/'
    "{0}{1:D2}{2:D2}" -f ([int]$parts[0] + 1911), [int]$parts[1], [int]$parts[2]
}
$t86ByDate = @{}
foreach ($d in $recentTradeDates) {
    $t86Url = "https://www.twse.com.tw/rwd/zh/fund/T86?response=json&date=$d&selectType=ALL"
    $t86File = Join-Path $OutDir "t86_$d.json"
    try {
        $t86ByDate[$d] = Get-Json $t86Url $t86File
    } catch {
        # 非交易日/查無資料時跳過，不中斷整體查詢流程
    }
}

function Get-InstitutionalForCode($TargetCode) {
    $institutional = @()
    foreach ($d in ($t86ByDate.Keys | Sort-Object)) {
        $row = $t86ByDate[$d].data | Where-Object { $_[0] -eq $TargetCode }
        if ($row) {
            $isoDate = "{0}-{1}-{2}" -f $d.Substring(0,4), $d.Substring(4,2), $d.Substring(6,2)
            $institutional += [PSCustomObject]@{
                date            = $isoDate
                foreignNet      = $row[4]   # 外陸資買賣超股數(不含外資自營商)
                foreignDealerNet = $row[7]  # 外資自營商買賣超股數
                trustNet        = $row[10]  # 投信買賣超股數
                dealerNet       = $row[11]  # 自營商買賣超股數(合計)
                totalNet        = $row[18]  # 三大法人買賣超股數(合計)
            }
        }
    }
    return $institutional
}

# ---------- 單一代號完整處理(抓日線、除權息比對、三大法人、metadata 比對、三項自動計算) ----------
# 主要代號跟每一檔同業代號都會呼叫這個函式，走一模一樣的流程，確保資料品質比對機制一致套用。
function Get-StockData($TargetCode) {
    $stockDay = Get-StockDayData $TargetCode
    $stockDayUrl = "https://www.twse.com.tw/rwd/zh/afterTrading/STOCK_DAY?response=json&date=$today&stockNo=$TargetCode"

    $thisStock = $all | Where-Object { $_.Code -eq $TargetCode }
    $exdivMatch = $exdiv | Where-Object { $_.Code -eq $TargetCode }
    $institutional = Get-InstitutionalForCode $TargetCode

    # ---------- 除權息預先格式化(方案 5) ----------
    # TWT48U_ALL 本身就是證交所每日維護的「除權除息預告表」，實測(2026-07-19)範圍是
    # 查詢當天往前約 3 天到往後約 5-6 週(當天可查到的最遠公告日)，且每個代號在同一批資料裡
    # 最多只出現一列(沒有同代號多筆的情形)。因此「有沒有比對到」本身就等於「近期(TWSE 目前
    # 公告窗口內)有除權息安排」，不需要再另外加一層自訂天數門檻去猜；但額外算出 daysFromToday
    # 讓 subagent 能分辨「已過的除權息(股價基準已調整)」跟「即將發生(股價可能反映預期)」。
    $exDividendInfo = [PSCustomObject]@{
        hasRecentExDividend  = $false
        exDate               = $null
        type                 = $null
        cashDividendPerShare = $null
        stockDividendRatio   = $null
        daysFromToday        = $null
        status               = $null
    }
    if ($exdivMatch -and (@($exdivMatch).Count -gt 0)) {
        $row = @($exdivMatch)[0]
        $exIso = ConvertFrom-RocDate $row.Date
        $daysFromToday = $null
        $status = $null
        if ($exIso) {
            $exDateObj = [datetime]::ParseExact($exIso, "yyyy-MM-dd", $null)
            $daysFromToday = ($exDateObj - $todayDate).Days
            $status = if ($daysFromToday -gt 0) { "upcoming" } elseif ($daysFromToday -eq 0) { "today" } else { "past" }
        }
        $exDividendInfo = [PSCustomObject]@{
            hasRecentExDividend  = $true
            exDate               = $exIso
            type                 = $row.Exdividend            # "息"/"權"/"權息"
            cashDividendPerShare = $(if ("$($row.CashDividend)" -ne "") { ConvertTo-PlainNumber $row.CashDividend } else { $null })
            stockDividendRatio   = $(if ("$($row.StockDividendRatio)" -ne "") { ConvertTo-PlainNumber $row.StockDividendRatio } else { $null })
            daysFromToday        = $daysFromToday
            status               = $status
        }
    }

    $revenue = $null
    if ($IncludeRevenue -and $revenueAll) {
        $revenue = $revenueAll | Where-Object { $_.'公司代號' -eq $TargetCode }
    }
    $financials = $null
    if ($IncludeFinancials -and $finAll) {
        $financials = $finAll | Where-Object { $_.'公司代號' -eq $TargetCode }
    }

    # metadata 比對:個股股價
    $stockRecords = ConvertTo-StockDayRecords $stockDay.data
    $stockMetaFile = Join-Path $MetaDir "$TargetCode.json"
    $stockFlags = Update-Metadata -MetaFile $stockMetaFile -KeyField "date" -NewRecords $stockRecords -SourceUrl $stockDayUrl

    $instMetaFile = $null
    $institutionalFlags = @()
    if ($institutional.Count -gt 0) {
        $instMetaFile = Join-Path $MetaDir "$TargetCode`_institutional.json"
        $institutionalFlags = Update-Metadata -MetaFile $instMetaFile -KeyField "date" -NewRecords $institutional -SourceUrl "https://www.twse.com.tw/rwd/zh/fund/T86"
    }

    # 自動計算 1：本週漲跌幅 ＋ 相對大盤強弱
    # 用最近 6 個交易日：第一天收盤當基準(對應「上週最後一個交易日」)，最後一天收盤是最新。
    $weeklyChangePercent = $null
    $relativeToMarket = $null
    $closeWindow = $stockDay.data | Select-Object -Last 6
    if ($closeWindow.Count -ge 2) {
        $baselineClose = ConvertTo-PlainNumber $closeWindow[0][6]
        $latestCloseVal = ConvertTo-PlainNumber $closeWindow[-1][6]
        if ($baselineClose -gt 0) {
            $weeklyChangePercent = [math]::Round((($latestCloseVal - $baselineClose) / $baselineClose) * 100, 2)
        }
    }
    if ($null -ne $weeklyChangePercent -and $null -ne $marketWeeklyChangePercent) {
        $relativeToMarket = [math]::Round($weeklyChangePercent - $marketWeeklyChangePercent, 2)
    }

    # 自動計算 2：異常量價(最新交易日量 vs 前面幾日均量)
    $volumeAnomaly = $false
    $volumeRatio = $null
    $volumeWindow = ($stockDay.data | Select-Object -Last 6) | ForEach-Object { ConvertTo-PlainNumber $_[1] }
    if ($volumeWindow.Count -ge 2) {
        $latestVolume = $volumeWindow[-1]
        $priorVolumes = $volumeWindow[0..($volumeWindow.Count - 2)]
        $avgPriorVolume = ($priorVolumes | Measure-Object -Average).Average
        if ($avgPriorVolume -gt 0) {
            $volumeRatio = [math]::Round($latestVolume / $avgPriorVolume, 2)
            $volumeAnomaly = ($volumeRatio -ge 2)
        }
    }

    # 自動計算 3：三大法人買賣方向判讀(本週加總、主導法人、跟股價方向是否一致)
    $institutionalSummary = $null
    if ($institutional.Count -gt 0) {
        $sumForeign = ($institutional | ForEach-Object { ConvertTo-PlainNumber $_.foreignNet } | Measure-Object -Sum).Sum
        $sumTrust   = ($institutional | ForEach-Object { ConvertTo-PlainNumber $_.trustNet }   | Measure-Object -Sum).Sum
        $sumDealer  = ($institutional | ForEach-Object { ConvertTo-PlainNumber $_.dealerNet }  | Measure-Object -Sum).Sum
        $sumTotal   = ($institutional | ForEach-Object { ConvertTo-PlainNumber $_.totalNet }   | Measure-Object -Sum).Sum

        $components = @(
            [PSCustomObject]@{ name = "外資";   value = $sumForeign }
            [PSCustomObject]@{ name = "投信";   value = $sumTrust }
            [PSCustomObject]@{ name = "自營商"; value = $sumDealer }
        )
        $dominant = $components | Sort-Object { [math]::Abs($_.value) } -Descending | Select-Object -First 1

        $netDirection = if ($sumTotal -gt 0) { "buy" } elseif ($sumTotal -lt 0) { "sell" } else { "flat" }
        $priceDirection = if ($weeklyChangePercent -gt 0) { "up" } elseif ($weeklyChangePercent -lt 0) { "down" } else { "flat" }
        $alignedWithPrice = ($netDirection -eq "buy" -and $priceDirection -eq "up") -or ($netDirection -eq "sell" -and $priceDirection -eq "down")

        $institutionalSummary = [PSCustomObject]@{
            weeklyForeignNetSum       = $sumForeign
            weeklyTrustNetSum         = $sumTrust
            weeklyDealerNetSum        = $sumDealer
            weeklyTotalNetSum         = $sumTotal
            dominantInvestor          = $dominant.name
            netDirection              = $netDirection
            priceDirection            = $priceDirection
            alignedWithPriceDirection = $alignedWithPrice
        }
    }

    $recentDays = $stockDay.data | Select-Object -Last 10
    $newFlags = @($stockFlags) + @($institutionalFlags)

    return [PSCustomObject]@{
        code                  = $TargetCode
        name                  = $thisStock.Name
        recentDailyData       = $recentDays
        exDividendFlag        = $exdivMatch
        exDividendInfo        = $exDividendInfo
        institutionalTrading  = $institutional
        institutionalSummary  = $institutionalSummary
        weeklyChangePercent   = $weeklyChangePercent
        relativeToMarket      = $relativeToMarket
        volumeAnomaly         = $volumeAnomaly
        volumeRatio           = $volumeRatio
        revenue               = $revenue
        financials            = $financials
        latestClose           = $thisStock
        newDataQualityFlags   = $newFlags
        metadataFiles         = @{ stock = $stockMetaFile; institutional = $instMetaFile }
    }
}

# ---------- 主要代號 + 同業代號逐一處理 ----------
$peerCodesClean = @($PeerCodes | Where-Object { $_ -and $_ -ne $Code } | Select-Object -Unique)
$allCodes = @($Code) + $peerCodesClean

$codeSummaries = [ordered]@{}
foreach ($c in $allCodes) {
    $codeSummaries[$c] = Get-StockData $c
}
$primarySummary = $codeSummaries[$Code]
$peerSummaries = @($peerCodesClean | ForEach-Object { $codeSummaries[$_] })

# ---------- 同業並排比較表：週漲跌幅、相對大盤強弱、量能異常、三大法人動向，方便直接讀取比較 ----------
$peerComparison = @($allCodes | ForEach-Object {
    $s = $codeSummaries[$_]
    [PSCustomObject]@{
        code                            = $s.code
        name                            = $s.name
        isPrimary                       = ($s.code -eq $Code)
        weeklyChangePercent             = $s.weeklyChangePercent
        relativeToMarket                = $s.relativeToMarket
        volumeAnomaly                   = $s.volumeAnomaly
        volumeRatio                     = $s.volumeRatio
        hasRecentExDividend             = $s.exDividendInfo.hasRecentExDividend
        exDividendDate                  = $s.exDividendInfo.exDate
        institutionalNetDirection       = $(if ($s.institutionalSummary) { $s.institutionalSummary.netDirection } else { $null })
        institutionalDominantInvestor   = $(if ($s.institutionalSummary) { $s.institutionalSummary.dominantInvestor } else { $null })
        institutionalWeeklyTotalNetSum  = $(if ($s.institutionalSummary) { $s.institutionalSummary.weeklyTotalNetSum } else { $null })
        institutionalAlignedWithPrice   = $(if ($s.institutionalSummary) { $s.institutionalSummary.alignedWithPriceDirection } else { $null })
    }
})

# ---------- 組成摘要 ----------
$newFlags = @($marketFlags)
foreach ($c in $allCodes) { $newFlags += @($codeSummaries[$c].newDataQualityFlags) }

$summary = @{
    code               = $primarySummary.code
    name               = $primarySummary.name
    queryDate          = $today
    asOfDate           = $cutoffIso
    recentDailyData    = $primarySummary.recentDailyData
    marketIndexRecent  = $marketRecent
    exDividendFlag     = $primarySummary.exDividendFlag
    exDividendInfo     = $primarySummary.exDividendInfo
    institutionalTrading = $primarySummary.institutionalTrading
    institutionalSummary = $primarySummary.institutionalSummary
    weeklyChangePercent = $primarySummary.weeklyChangePercent
    marketWeeklyChangePercent = $marketWeeklyChangePercent
    relativeToMarket   = $primarySummary.relativeToMarket
    volumeAnomaly      = $primarySummary.volumeAnomaly
    volumeRatio        = $primarySummary.volumeRatio
    revenue            = $primarySummary.revenue
    financials         = $primarySummary.financials
    latestClose        = $primarySummary.latestClose
    peers              = $peerSummaries
    peerComparison     = $peerComparison
    newDataQualityFlags = $newFlags
    metadataFiles      = @{ stock = $primarySummary.metadataFiles.stock; market = $marketMetaFile; institutional = $primarySummary.metadataFiles.institutional }
}

$summaryFile = Join-Path $OutDir "summary_$Code.json"
$summary | ConvertTo-Json -Depth 10 | Out-File -FilePath $summaryFile -Encoding UTF8

if ($GenerateReport) {
    # 方案 6：直接印出/存檔 Markdown 骨架，取代 JSON 輸出。
    $reportMarkdown = New-ReportMarkdown -Summary $summary -PeerCodesClean $peerCodesClean

    # 方案 7(2026-08-12)：-AskChatGPT 時，把量化資料丟給 ChatGPT 拿質化分析，填進「## 展望」佔位。
    if ($AskChatGPT) {
        $askScript = "<WORK-SCRIPT>\ask-chatgpt-web\ask-chatgpt-web.ps1"
        $ts = Get-Date -Format "yyyy-MM-dd HH:mm"

        # 取「## 展望」之前的量化區塊當上下文(避免把佔位文字送給 ChatGPT)
        $quantSection = ($reportMarkdown -split '## 展望')[0].TrimEnd()

        $prompt = @"
You are a senior Taiwan equity analyst. Analyze the quantitative snapshot below and provide outlook. Be direct. Decide, do not ask.

RULE: The quantitative numbers below are authoritative (sourced from TWSE official API). Do not restate them. If your qualitative view conflicts with a number's direction, explicitly call out the discrepancy in your analysis.

$quantSection

Reply in Traditional Chinese. Line-oriented only (no markdown tables, no code fences). Use this exact structure with the three headings verbatim:

一、近況判讀
（3 到 5 句，說明本週價量與法人動向反映的市場情緒）

二、展望
（含產業/公司近期動態；如你有相關背景知識請引用，沒有就以量化數字為依據做判斷）

三、風險
（列 3 點以內，每點一行，格式：- 風險描述）
"@

        $outlookContent = $null
        $sourceLine = $null
        $askOk = $false

        try {
            if (-not (Test-Path $askScript)) {
                throw "ask-chatgpt-web.ps1 not found at $askScript"
            }
            $askOutput = & $askScript -Prompt $prompt 2>$null
            $askExit = $LASTEXITCODE
            $status = ($askOutput | Select-Object -First 1)
            $body = (($askOutput | Select-Object -Skip 1) -join "`n").Trim()

            if ($status -eq "PASS" -and $askExit -eq 0 -and $body) {
                $outlookContent = $body
                $sourceLine = "來源：ChatGPT 網頁版分析（$ts），無外部連結。"
                $askOk = $true
            } else {
                $reason = if ($body) { $body } else { "unknown (exit $askExit, first line: $status)" }
                $outlookContent = "> ChatGPT 呼叫失敗：$reason`n>`n> 保留量化資料，展望需人工補充。"
                $sourceLine = "來源：ChatGPT 呼叫失敗（$ts），無外部連結。"
            }
        } catch {
            $outlookContent = "> ChatGPT 呼叫失敗：$($_.Exception.Message)`n>`n> 保留量化資料，展望需人工補充。"
            $sourceLine = "來源：ChatGPT 呼叫失敗（$ts），無外部連結。"
        }

        # 用 .Replace() 做字面取代(避免 -replace 把 ChatGPT 回答裡的 $ 當 regex substitution meta)
        $placeholder1 = '<待補充：請根據 WebSearch 產業動態與公司近況補充質化分析>'
        $placeholder2 = '<待補充：WebSearch 質化分析引用的新聞/公告連結，格式比照 [標題](URL)>'
        $reportMarkdown = $reportMarkdown.Replace($placeholder1, $outlookContent)
        $reportMarkdown = $reportMarkdown.Replace($placeholder2, $sourceLine)
    }

    $reportSkeletonFile = Join-Path $OutDir "report_skeleton_$Code.md"
    $reportMarkdown | Out-File -FilePath $reportSkeletonFile -Encoding UTF8
    Write-Output $reportMarkdown
} else {
    Write-Output ($summary | ConvertTo-Json -Depth 10)
}

