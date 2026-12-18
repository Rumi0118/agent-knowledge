---
name: project-stock-query-tool
description: 可重複使用的台股查詢工具鏈(subagent + /stock command + script)建置進度與待辦清單，開新 session 接續開發時先讀這則
metadata: 
  node_type: memory
  type: project
  originSessionId: 9e1d4260-084f-4ae1-9985-8634ee4f1052
  modified: 2026-08-12T13:41:52.554Z
---

2026-07-18/19 建立了一套可重複使用的股票查詢工具鏈，取代每次手動查證的流程。

## 架構

- Slash command `/stock <代號或名稱>`（`~/.claude/commands/stock.md`）：使用者輸入觸發點
- Subagent `stock-query-runner`（`~/.claude/agents/stock-query-runner.md`）：執行完整查詢流程（檢查/更新 script、抓資料、分析、存檔），資料蒐集規則遵循 [[finance-verify-twse-data]] skill
- Subagent `stock-query-script-maintainer`（`~/.claude/agents/stock-query-script-maintainer.md`，2026-07-19 新增）：專門維護/擴充 `fetch-stock-data.ps1` 本身（新增資料維度、修 bug、更新 SOP/SKILL/memory 文件），跟 `stock-query-runner` 分工——一個負責「查」，一個負責「維護工具」。方案 4/5/6 之後應該交給這個 subagent 做，而不是在主對話直接改
- Script `<WORK-SCRIPT>\stock-query\fetch-stock-data.ps1`：唯一、持續更新的資料蒐集＋計算＋報告骨架產生腳本（帶 `-GenerateReport` 時輸出 Markdown 骨架而非 JSON，見方案 6）
- `metadata\<代號>.json` / `metadata\market_index.json` / `metadata\<代號>_institutional.json`：持久化資料品質比對（新舊值同一歷史交易日不一致就標記 flag，永久保留）
- `reports\<代號>_<yyyyMMdd>.md`：查詢後存檔的分析報告，固定格式的表格部分由 script 的 `-GenerateReport` 骨架產生，subagent 只填「展望」與「資料來源連結」兩個佔位區塊

## 目前 script 已具備的能力（已測試驗證）

- 股價本週日線、大盤加權指數對照、除權息（`TWT48U_ALL`，2026-07-19 修正，原本誤用 `TWTB4U`——那個欄位其實是當沖限制註記跟除權息無關）、三大法人買賣超（`T86`，逐日抓最近 5 個交易日組成週趨勢）
- 自動計算三項（原方案 1+2+3，已完成）：
  - `weeklyChangePercent` / `marketWeeklyChangePercent` / `relativeToMarket`（個股週漲跌幅、大盤對照、相對強弱）
  - `volumeAnomaly` / `volumeRatio`（最新交易日量 vs 前幾日均量，≥2 倍標記異常）
  - `institutionalSummary`（三大法人本週買賣超合計、主導法人、跟股價方向是否一致）
  - 用 2330、0050 實測驗證，數字跟手動分析結果吻合
- 資料品質 metadata 比對機制：測試過「無誤報」「故意注入落差會被抓到」「修正後不重複觸發」三種情境都正常
- **同業比較（方案 4，2026-07-19 完成）**：`-PeerCodes` 參數，主要代號+多檔同業代號一次抓齊，不用 subagent 自己呼叫腳本多次拼表
  - 大盤/全市場收盤/除權息這些不分股票的資料只下載一次、所有代號共用
  - 三大法人 T86（單日全市場快照）改成以「日期」為單位下載，主要代號+所有同業共用同一份下載結果各自篩選，不會因同業數量增加而重複下載同一天資料
  - 每個代號（主要+每檔同業）都走一樣的 metadata 比對流程與三項自動計算，輸出多出 `peers`（每檔同業各自完整資料）與 `peerComparison`（並排比較表：週漲跌幅/相對大盤強弱/量能異常/三大法人動向）
  - 測試：7786(東方風能)+9958(世紀鋼)+2072(世紀風電) 實際持股情境跑通，另用 2330(台積電)+0050(元大台灣50) 驗證不同資料型態；連續跑兩次確認 metadata 無誤報（`newDataQualityFlags` count = 0）；故意竄改 9958 的 metadata 舊值（2026-07-15 收盤改成 999.99）驗證下一次執行正確偵測到落差（1 筆 flag，new/oldValue 正確），驗證後已清除該筆測試假 flag，metadata 資料夾裡目前只留真實查詢資料；不帶 `-PeerCodes` 時行為與改動前完全相容（`peers` 空陣列、`peerComparison` 只有主要代號一列）
  - 已同步更新 `~/.claude/agents/stock-query-runner.md`：第 4 步用 `-PeerCodes` 取代原本「對每個同業重新呼叫腳本」的寫法，第 5 步新增怎麼讀 `peers`/`peerComparison`
- **除權息預先格式化（方案 5，2026-07-19 完成）**：新增 `exDividendInfo` 欄位，主要代號＋每檔同業都套用同一套邏輯，把原本要 subagent 自己從 `TWT48U_ALL` 比對到的原始那一列裡挑欄位的工作收進 script：`hasRecentExDividend`(布林)、`exDate`(ISO 日期)、`type`(`Exdividend` 欄位原文"息"/"權"/"權息")、`cashDividendPerShare`(`CashDividend` 轉數字，空字串轉 `null`)、`stockDividendRatio`(同上)、`daysFromToday`(距查詢當天天數，正=未來負=已過)、`status`("upcoming"/"today"/"past")；原始比對到的那一列（未格式化）仍保留在 `exDividendFlag`，沒有砍掉
  - 「近期」的定義：`TWT48U_ALL` 本身就是證交所每日維護的「除權除息預告表」，資料範圍是查詢當天往前約 3 天、往後約 5-6 週，且同一代號同一批資料最多只出現一列，所以「有沒有比對到」本身就等於「近期（TWSE 公告窗口內）有除權息安排」，不需要再自訂天數門檻
  - 踩到的新地雷：PowerShell `Where-Object` 篩選結果剛好一筆時是單一物件不是陣列，沒有 `.Count`（`$null -gt 0` 在 PowerShell 判定為 false），導致 `if ($match -and $match.Count -gt 0)` 這種寫法在「剛好一筆」時悄悄失效；已記錄進 `finance-verify-twse-data` skill Step 6，正確寫法是 `@()` 強制包陣列或直接 `if ($match)`
  - 測試：7786(東方風能，upcoming，2026-07-28 除息 5.6 元)、9958(世紀鋼，upcoming，2026-07-23 除息 4.5 元)、2072(世紀風電，`hasRecentExDividend=false`)、2330(台積電，false)、0050(元大台灣50，upcoming，2026-07-21 除息 0.6 元)、006208(富邦台50，已過，`status="past"`、`daysFromToday=-3`) 都驗證正確；true/false/upcoming/past 四種情境都測到；連續跑兩次確認 `newDataQualityFlags` count 皆為 0，無誤報
  - 已同步更新 `~/.claude/agents/stock-query-runner.md` 第 5 步（改讀 `exDividendInfo` 格式化欄位）與 `finance-verify-twse-data` skill CHANGELOG.md（走 skill-manager.ps1 script）
- **報告 Markdown 骨架自動產生（方案 6，2026-07-19 完成，規劃清單最後一項）**：新增 `-GenerateReport` switch 參數，帶這個參數時腳本不印 JSON，改印出（並存成 `$OutDir\report_skeleton_<代號>.md`）一份 Markdown 骨架字串，內容涵蓋本週股價表格（含大盤對照）、除權息資訊（讀 `exDividendInfo`）、三大法人買賣超摘要、（有 `-PeerCodes` 才有）同業比較表格（讀 `peerComparison`）、資料日期/來源標註、（有 `newDataQualityFlags` 才有）資料品質提醒，並留兩個佔位區塊 `## 展望` 與 `## 資料來源連結` 給 subagent 用 WebSearch 補質化內容後直接填入
  - 骨架格式比照既有 `reports\2330_20260718.md` 的風格（標題階層、表格語法），新增的格式化 helper：`Format-Val`(null 顯示"—")、`Format-BoolZh`(布林轉"是"/"否")、`Format-DirectionZh`("buy"/"sell"/"flat" 轉"買超"/"賣超"/"持平")、`Format-NumberZh`(千分位)、`Format-SignedNumberZh`(千分位+明確正負號，用在大盤漲跌欄位)、`Get-WeekdayZh`(日期轉中文星期縮寫，例如 "07/13 (一)")
  - 不帶 `-GenerateReport` 時行為與改動前完全相容（仍印 JSON），只有帶這個參數才切換輸出模式
  - 測試：7786(東方風能)+`-PeerCodes "9958","2072"` 實際持股情境，骨架含完整 5 段(資料來源/本週股價/大盤對照/除權息/三大法人)+同業比較表(3 檔並排)+展望與資料來源連結佔位區塊，數字經肉眼核對(週跌幅 -3.77%、大盤 -5.92%、相對強弱 2.15%、法人買超 195,621 股主導外資)皆與 script 計算欄位一致；2330(台積電)不帶 `-PeerCodes` 單獨測試，確認沒有同業比較區塊(不留空表格)，除權息區塊正確顯示「查無安排」的文字分支，量能異常正確顯示"是"(2.75 倍)；連續執行確認 `newDataQualityFlags` count 皆為 0，無誤報；`-GenerateReport` 前後兩種輸出模式(JSON vs Markdown)各自獨立測過，互不影響
  - 已同步更新 `~/.claude/agents/stock-query-runner.md` 第 6 步：改成「呼叫 script 帶 `-GenerateReport` 拿骨架 → 把 WebSearch 展望內容填進 `## 展望` 佔位區塊、引用連結填進 `## 資料來源連結` 佔位區塊 → 存檔」，取代原本要 subagent 自己從頭排版整份報告的寫法

- **一鍵 ChatGPT 展望（方案 7，2026-08-12 完成）**：新增 `-AskChatGPT` switch，帶此參數時 script 產完骨架後直接呼叫 `<WORK-SCRIPT>\ask-chatgpt-web\ask-chatgpt-web.ps1`，把量化資料整包（骨架中「## 展望」之前的所有段落）當 context 送給 ChatGPT 網頁版，把回傳的質化分析（一、近況判讀 / 二、展望 / 三、風險 三段結構）填入「## 展望」佔位；`## 資料來源連結` 自動改為「來源：ChatGPT 網頁版分析（時間戳），無外部連結。」`-AskChatGPT` 會自動觸發 `-GenerateReport`（骨架是填入目標，沒有骨架就沒東西可填），單獨帶 `-GenerateReport` 仍走舊行為（留 WebSearch 佔位）
  - Prompt 設計採 ask-chatgpt-web SKILL.md § Level 2 persona+template 模式：persona="senior Taiwan equity analyst"、明講 "Decide, do not ask."、指令要求 line-oriented reply（避開 SKILL § reply-side constraints 提到的 innerText 抹平 markdown table / code fence 問題）、明確 RULE 要求量化數字以 script 為準（衝突時在展望段落標註落差，不改數字）
  - 失敗處理：ChatGPT 呼叫失敗（usage limit exit 4 / page state unknown exit 6 / login required exit 5 等）時，`## 展望` 插入 `> ChatGPT 呼叫失敗：<reason>` 警示，`## 資料來源連結` 改為「來源：ChatGPT 呼叫失敗（時間戳），無外部連結。」報告仍照常存檔，**不 auto-retry**（避免遮蔽 root cause，符合 ask-chatgpt-web KNOWLEDGE.md § log-first-fix-on-confirmed-cause 原則）
  - 佔位取代用 `String.Replace()` 字面取代，不用 `-replace`（避免 ChatGPT 回答內若含 `$` 符號被當 regex substitution meta 展開）
  - 測試：2330 單獨測試（47 秒 exit 0，`newDataQualityFlags` count 0，三段結構正確填入，展望內容準確識別「跑輸大盤」訊號並引用 CoWoS / 熊本 fab 等 Reuters 新聞）；7786+PeerCodes 9958,2072 測試（50 秒 exit 0，同業比較表 + 三段展望均正確）；FAIL 分支自然覆蓋在首次 2330 執行的 cold-start exit 6 flake（body_preview 顯示未登入 ChatGPT 網頁），佔位取代、警告插入、報告存檔均正確
  - 已同步更新 `~/.claude/agents/stock-query-runner.md` 第 6 步：改用 `-AskChatGPT` 取代原本 WebSearch 補展望的流程，subagent 職責縮減為「代號解析 / 判斷要不要動 script / 觸發查詢 / 存到最終位置」，質化分析全部固化到 script（分工原則：能自動化的規則收進 script，subagent 只做需要決策/使用者互動的部分）
  - 已知副作用：ChatGPT 有免費層次數上限，密集查詢會撞到 exit 4；Chrome 冷啟動偶爾撞 exit 6 flake（KNOWLEDGE.md 記載中），需重跑一次；ChatGPT 網頁版 regular window 需保持登入狀態才能拿到答案

## 規劃清單(方案 1~7)已全部完成

架構總覽（方案 7 之後）：Script 負責「抓資料＋算數字＋產骨架＋呼叫 ChatGPT 補展望」，subagent 只負責「代號解析、判斷要不要更新 script、觸發查詢、把最終報告存到 `reports\` 資料夾」。之後若要再擴充（例如加技術指標、加更多同業比較維度、換更即時的資料來源、改變 ChatGPT prompt 模板等），延續同一個分工原則：能寫死成規則/計算/自動化的都收進 `fetch-stock-data.ps1`，subagent 只做需要人工決策或使用者互動的部分。

**How to apply（維護慣例，供之後接續開發參考）：**
- 開新 session 要擴充功能時，先讀這則記憶知道目前架構跟已完成項目
- 改 `fetch-stock-data.ps1` 一律用 **Edit 工具**（差異式編輯），不要用 Write 整檔重寫——會遺失 UTF-8 BOM 導致腳本裡中文屬性名稱字串常值解析錯誤，詳見 [[finance-verify-twse-data]] skill 的「Step 6：已知地雷」；若真的需要整檔重寫，事後要用 `Out-File -Encoding UTF8` 補回 BOM
- 改完都要重新測試：至少連續跑兩次確認 metadata 無誤報，新功能要故意造一次異常情境驗證有正確觸發
- 這台機器 `<CLAUDECODE-ROOT>` 專案下 `Bash`／`PowerShell` 工具已經整個設定自動允許（`settings.local.json`），但**要重開 Claude Desktop session 才會生效**，改設定檔不會讓當前 session 立即拿到新規則
