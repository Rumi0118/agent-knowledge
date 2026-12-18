# CHECKLIST

驗收條件，非執行步驟。所有項目初版皆用 `[manual]` tag（尚未建 `script/checks/`，opt-in verify baseline 未啟用）。未來要自動化的項目改成 `[auto:<slug>]` 並在 `script/checks/<slug>.ps1` 建對應 check script。

---

## Required

以下項目**必須全數通過**才算交付：

- [ ] `[auto:asset-set-baseline]` this asset also complies with [[asset-set]] baseline rules
- [ ] `[manual]` 四份 asset-set 檔案（`PURPOSE.md` / `SKILL.md` / `KNOWLEDGE.md` / `CHECKLIST.md`）齊全，且每份的角色分工正確（PURPOSE 不含步驟、SKILL 不含 SOP、KNOWLEDGE 只放踩坑、CHECKLIST 只放驗收條件）
- [ ] `[manual]` `fetch-stock-data.ps1` happy path 通過：`-Code 2330 -OutDir <tmp>` 不帶其他參數，exit 0，`<tmp>\summary_2330.json` 存在且含 `weeklyChangePercent` / `volumeAnomaly` / `institutionalSummary` / `exDividendInfo` 四個主要計算欄位
- [ ] `[manual]` metadata 比對機制運作：同一代號連跑兩次，第二次的 `newDataQualityFlags` count = 0
- [ ] `[manual]` `-GenerateReport` 產出骨架含所有必要區塊（本週股價 / 大盤對照 / 除權息 / 三大法人 / `## 展望` 佔位 / `## 資料來源連結` 佔位），無 `-PeerCodes` 時沒有「同業比較」空表
- [ ] `[manual]` `-AskChatGPT` PASS 路徑：`## 展望` 填入三段結構（一、近況判讀 / 二、展望 / 三、風險），`## 資料來源連結` 填入「來源：ChatGPT 網頁版分析（時間戳）」
- [ ] `[manual]` `-AskChatGPT` FAIL 路徑：ChatGPT 呼叫失敗時（可用 cold-start exit 6 或手動觸發），`## 展望` 插入 `> ChatGPT 呼叫失敗：<reason>` 警示，報告仍照常存檔可讀
- [ ] `[manual]` `fetch-stock-data.ps1` 檔案為 UTF-8 with BOM 編碼（`Get-Content -Encoding Byte -TotalCount 3` 應回 `239 187 191`），確保 PowerShell 5.1 CP950 環境下中文屬性名稱與 comment 正確解析
- [ ] `[manual]` SKILL.md 的「Script content INDEX」function map 涵蓋 script 內所有 top-level function，且每個 function 的 purpose 描述跟實際程式碼行為一致

---

## Quality

以下項目**未通過不阻塞交付**，但值得優化：

- [ ] `[manual]` `-PeerCodes` 效能：同業比較不重複下載共用資料（大盤 / 全市場收盤 / 除權息 / T86 皆一次下載共用）；用 3 檔同業測試，raw JSON 檔案數應該 = 「單獨查一檔」的檔案數 + 每檔同業 1 個 STOCK_DAY 檔
- [ ] `[manual]` `exDividendInfo.status` 判斷正確：`upcoming`（未來）/ `today`（除權息當日）/ `past`（已過）三種狀態能對應到現實情境，且 `daysFromToday` 正負號正確
- [ ] `[manual]` SKILL.md 的 script content INDEX 行號跟實際檔案偏差不超過 ±5 行（大改動後應該更新）
- [ ] `[manual]` KNOWLEDGE INDEX（SKILL.md）跟 KNOWLEDGE.md 的實際 slug 一對一對應，沒有孤兒 INDEX 條目或未 index 的 slug

---

## Not blocking

以下項目本 asset **不承諾**（避免 CHECKLIST 膨脹）：

- 執行時間效能上限（TWSE API 回應速度、ChatGPT 回答速度都在 asset 外部）
- ChatGPT 回答內容品質（外部服務，asset 只負責串接與失敗處理）
- 跨 Windows / PowerShell 版本相容性（只保證 Windows 10 + PowerShell 5.1）
