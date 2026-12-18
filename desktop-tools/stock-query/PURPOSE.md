---
kind: functional
---

# PURPOSE

## 使用者原話（逐字保留）

本 asset 的原始建置對話（方案 1-6，2026-07-18/19 期間）發生在 asset-set 架構建立之前，**使用者當時的原話未逐字保留**，僅有事後濃縮的進度紀錄留在 memory `home/project_stock_query_tool.md`。

從方案 7（2026-08-12 資產化重構同一日）起，使用者原話會 append 保留於下方。

---

### 2026-08-12 — 方案 7：串接 ask-chatgpt-web

```
有一個是股票查詢的
然後有 script 可以幫忙查內容
幫我把他加上 script 取得內容接上 ask-chatgpt
讓他可以直接從 chatgpt 得到現在的股票狀況分析
```

---

回答對話開場前的釐清問題時：

- 串接方式：**只跑 ChatGPT 不跑 WebSearch，且完全跳過 subagent 分析**（新增 script mode，script 自己組 prompt、呼叫 ask-chatgpt-web、把回答直接寫進 `## 展望`，subagent 只做代號解析）
- 資料衝突處理：**以 script 量化數字為準，展望段落註明兩者落差**（維持 finance-verify-twse-data skill 的原則：量化數字只信證交所 API，質化敘述僅供參考）

---

### 2026-08-12 — 資產化重構

```
用 asset-set 補足 stock-query 的內容
並建立腳本內容 INDEX 在 SKILL.MD
```

---

## 背景 / 問題

Claude 或 subagent 每次需要查一支台股股票時，會發生兩種常見失控：

1. **數字漂移**：未經證交所比對就把網路搜尋結果當事實回報；同一支股票不同時間查會拿到不一致的數字。
2. **手動重複勞動**：每次都從頭寫抓數字的 script、每次都自己排版表格、每次都自己拼同業比較——沒有累積。

要有一支持續累積能力的資料蒐集腳本，把「能寫死成規則/計算」的都固化下來；同時搭配 subagent 職責邊界，讓 Claude 只做「代號解析、觸發、存檔」這類需要判斷或使用者互動的部分。

## 目標

1. **單一權威腳本**：`fetch-stock-data.ps1` 是唯一持續累積能力的腳本，不再旁邊建平行腳本。
2. **證交所 API 為量化數字的單一來源**：股價 / 大盤 / 除權息 / 三大法人買賣超 / 月營收 / 季報，全部走 `openapi.twse.com.tw` + `www.twse.com.tw/rwd`，遵循 `[[finance-verify-twse-data]]` skill 的抓取與比對規則。
3. **持久化 metadata 比對機制**：每次抓資料都拿新值跟 metadata 存檔的舊值比對同一個歷史交易日，數字不一致就 flag，永久保留、跨次查詢累積。
4. **script 承擔可自動化的計算**：週漲跌幅 / 相對大盤強弱 / 量能異常 / 三大法人買賣方向判讀 / 除權息預先格式化——全部由 script 算好放進 summary，subagent 直接讀結論不重算。
5. **報告骨架自動產生**：`-GenerateReport` 一鍵印出 Markdown 骨架，subagent 不用重排版；表格 / 除權息 / 三大法人 / 同業比較區塊都固化格式。
6. **同業比較效率化**：`-PeerCodes` 一次抓齊主要代號 + 多檔同業，大盤 / 全市場收盤 / 除權息這些不分股票的資料只下載一次共用，T86 以「日期」為單位下載避免同一天重複打 API。
7. **一鍵 ChatGPT 展望**：`-AskChatGPT`（方案 7）自動呼叫 `[[ask-chatgpt-web-script]]` 拿質化分析填入 `## 展望`，完全跳過 subagent 分析；失敗時保留警告不 auto-retry。

## 非目標

1. **不做投資建議**：報告只做客觀近況呈現，語氣平和；`0050` 一律只給客觀近況（淨值/股價/除息），不算損益、不做買賣建議。
2. **不擴散平行腳本**：所有新資料維度都收進 `fetch-stock-data.ps1`，不允許在旁邊建 `fetch-stock-data-v2.ps1` 或 `fetch-<domain>.ps1`。
3. **不做即時報價 / 分鐘線**：本 asset 專注日線 + 週趨勢層級的分析，不做 tick / 分鐘資料。
4. **不用網路搜尋補量化數字**：質化敘述（產業動態、公司近況）才能引用網路來源；任何數字都必須來自證交所 API。
5. **不做多來源籌碼比對**：目前只用證交所 T86（三大法人買賣超），不整合其他券商分點 / 融資融券等第三方籌碼源。

## 設計決策

1. **PowerShell 5.1 為預設執行環境**：Windows 家用機原生環境，不引入 Python / Node，避免額外 runtime 依賴（僅 `-AskChatGPT` 情境會透過另一支 asset 走 Node/Playwright，那是 ask-chatgpt-web 的內部細節，本 asset 只呼叫 wrapper）。
2. **UTF-8 BOM 為腳本檔的必要條件**：script 內含大量中文屬性名稱字串常值（如 `$_.'公司代號'`），CP950 環境沒有 BOM 會 parse 失敗。
3. **subagent 分工原則**：能寫死成規則/計算/自動化的都收進 script；subagent 只做需要語意判斷、使用者互動、或跨系統決策的部分。
4. **持久化 metadata 選檔案而非 DB**：小規模個人使用，JSON 檔可 git-diff / 手動修正，沒必要引入 SQLite。
5. **股票代號解析走 script 而非 subagent**：`-Name` 模式讓 script 用官方公司清單模糊比對，確保結果權威且可重現。
