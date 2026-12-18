---
title: Stock Query System
type: entity
tags: [stock, taiwan, twse, powershell, subagent]
created: 2026-08-20
updated: 2026-08-26
sources:
  - sources/2026-08-20-001-memory-import/project_stock_query_tool.md
  - sources/2026-08-20-001-memory-import/project_tw_stock_holdings.md
  - sources/2026-08-26-036-memory-home-project-stock-query-tool/memory-home-project_stock_query_tool.md
  - sources/2026-08-26-037-memory-home-project-tw-stock-holdings/memory-home-project_tw_stock_holdings.md
status: active
---

## Overview

台股查詢工具鏈，用於定期查詢持股近況。架構：使用者下 `/stock` 指令 → `stock-query-runner` subagent → `fetch-stock-data.ps1` → 分析報告存檔。

## 持股背景

| 股票 | 代號 | 成本 | 數量 | 同業比較標的 |
|---|---|---|---|---|
| 東方風能 | 7786 | 153 | 2張 | 9958 世紀鋼、2072 世紀風電 |
| 0050（夫人） | 0050 | 不明 | — | 純追蹤近況，不計損益 |

**購入時的判斷依據（7786）**：看好營收表現與長期合約，原本預期股價可上看 **200～250**。

**0050（夫人）的追蹤目的**：單純想了解近況與後續發展（成分股調整、配息、大盤連動），**不涉及買賣建議**。沒有成本價，只提供淨值/股價/配息等客觀近況，不計算損益。

**基礎背景鎖定規則**：使用者將此列為「存檔」，要求鎖定為對話的唯一基礎背景——**除非使用者明確表示要更新，否則不應被之後的閒聊內容覆蓋或干擾**。若使用者更新持股或目標價，應同步更新記錄。

## 工具鏈架構

| 元件 | 位置 | 職責 |
|---|---|---|
| Slash command | `~/.claude/commands/stock.md` | 使用者觸發點 |
| `stock-query-runner` subagent | `~/.claude/agents/stock-query-runner.md` | 執行查詢流程 |
| `stock-query-script-maintainer` subagent | `~/.claude/agents/stock-query-script-maintainer.md` | 維護/擴充 script 本身 |
| `fetch-stock-data.ps1` | `<WORK-SCRIPT>\stock-query\` | 資料蒐集＋計算＋報告骨架 |
| metadata JSON | `work-script\stock-query\metadata\` | 資料品質比對（持久化） |
| reports | `work-script\stock-query\reports\` | 存檔的分析報告 |

## Script 功能（全部已完成）

- **方案 1-3**：股價日線、大盤對照、三項自動計算——`weeklyChangePercent`/`marketWeeklyChangePercent`/`relativeToMarket`（週漲跌幅、大盤對照、相對強弱）、`volumeAnomaly`/`volumeRatio`（最新交易日量 vs 前幾日均量，≥2 倍標記異常）、`institutionalSummary`（三大法人本週買賣超合計、主導法人、與股價方向是否一致）。用 2330、0050 實測，數字與手動分析吻合。
- **方案 4**：`-PeerCodes` 同業比較。大盤/全市場收盤/除權息這類不分股票的資料**只下載一次**所有代號共用；三大法人 T86（單日全市場快照）改以「日期」為單位下載，主要代號＋所有同業共用同一份結果各自篩選，不因同業數量增加而重複下載。輸出多出 `peers`（每檔完整資料）與 `peerComparison`（並排比較表）。
- **方案 5**：`exDividendInfo` 除權息預格式化（讀 `TWT48U_ALL`）。欄位：`hasRecentExDividend`(布林)、`exDate`(ISO)、`type`(原文「息」/「權」/「權息」)、`cashDividendPerShare`、`stockDividendRatio`（空字串轉 `null`）、`daysFromToday`（正=未來、負=已過）、`status`(`upcoming`/`today`/`past`)。原始未格式化的那一列仍保留在 `exDividendFlag`，沒有砍掉。
- **方案 6**：`-GenerateReport` Markdown 骨架自動產生（存成 `report_skeleton_<代號>.md`），留 `## 展望` 與 `## 資料來源連結` 兩個佔位區塊。格式化 helper：`Format-Val`（null 顯示「—」）、`Format-BoolZh`、`Format-DirectionZh`（buy/sell/flat → 買超/賣超/持平）、`Format-NumberZh`（千分位）、`Format-SignedNumberZh`（千分位＋明確正負號）、`Get-WeekdayZh`（如 `07/13 (一)`）。
- **方案 7**：`-AskChatGPT` 整包量化資料送 ChatGPT 網頁版，取回三段質化分析（近況判讀/展望/風險）填入骨架。`-AskChatGPT` 會自動觸發 `-GenerateReport`。

**方案 4 的除權息欄位曾修正**：2026-07-19 發現原本誤用 `TWTB4U`——那個欄位其實是**當沖限制註記，跟除權息無關**，已改為 `TWT48U_ALL`。

**「近期」的定義**：`TWT48U_ALL` 本身就是證交所每日維護的除權除息預告表，「有沒有比對到」等於「TWSE 公告窗口內有無安排」，不需自訂天數門檻。

**方案 7 的 prompt 與失敗處理**：採 ask-chatgpt-web SKILL § Level 2 persona+template 模式（persona = senior Taiwan equity analyst、明講 "Decide, do not ask."、要求 line-oriented reply 以避開 innerText 抹平 markdown table 的問題、明確要求量化數字以 script 為準，衝突時在展望段落標註落差而不改數字）。呼叫失敗時（usage limit exit 4 / login required exit 5 / page state unknown exit 6）在 `## 展望` 插入警示、報告仍照常存檔，**不 auto-retry**（避免遮蔽 root cause）。佔位取代用 `String.Replace()` 字面取代，**不用 `-replace`**——避免回答內含 `$` 被當 regex substitution 展開。

**測試證據**：方案 4 用 7786+9958+2072 實際持股情境跑通，另用 2330+0050 驗證不同資料型態；連續跑兩次確認 `newDataQualityFlags` count = 0；故意竄改 9958 的 metadata 舊值驗證下次執行正確偵測落差。方案 5 用 6 檔標的涵蓋 true/false/upcoming/past 四種情境。方案 6 骨架數字經肉眼核對（週跌幅 -3.77%、大盤 -5.92%、相對強弱 2.15%、法人買超 195,621 股主導外資）與 script 計算欄位一致。方案 7 測 2330（47 秒 exit 0）與 7786+同業（50 秒 exit 0）。

**資料來源規則**（`finance-verify-twse-data` skill）：數字須與證交所 OpenAPI 比對，不符就不給；回覆風格平和客觀。

## 開發/維護慣例

- 修改 `fetch-stock-data.ps1` 一律用 **Edit 工具**（差異式），不要 Write 整檔重寫（會遺失 UTF-8 BOM，中文字串解析錯誤）
- 修完測試：連續跑兩次確認 metadata 無誤報；新功能造一次異常情境驗證觸發
- 擴充功能（加技術指標、改維度等）交給 `stock-query-script-maintainer` subagent，不在主對話直接改
- **開新 session 要擴充功能時，先讀這頁知道目前架構與已完成項目**
- **分工原則**：能寫死成規則/計算/自動化的都收進 `fetch-stock-data.ps1`，subagent 只做需要人工決策或使用者互動的部分。方案 7 之後 subagent 職責已縮減為「代號解析／判斷要不要動 script／觸發查詢／存到最終位置」
- ChatGPT 需保持登入狀態；冷啟動偶爾 exit 6 flake，重跑一次即可

## 已知地雷

- PowerShell `Where-Object` 篩選剛好一筆時是單一物件不是陣列，沒有 `.Count`，用 `@()` 強制包陣列或直接 `if ($match)`
- TWT48U_ALL：除權息預告表，資料範圍從查詢當天往前約 3 天、往後 5-6 週，同一代號最多一列

## Relationships

- [[Home Infrastructure]] — 這台桌機的 Claude Code session auto-allow 設定（settings.local.json 改完要重開 session 才生效）
- [[Claude Tool Rules]] — 工具選擇規則

## Notes

數字有爭議時以證交所 OpenAPI 為準；若 ChatGPT 分析數字跟 script 不符，在展望段落標註落差，不改數字。
