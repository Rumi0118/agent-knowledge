---
title: Commute Weather System
type: entity
tags: [weather, commute, cwa, powershell, wpf]
created: 2026-08-20
updated: 2026-08-26
sources:
  - sources/2026-08-20-001-memory-import/project_commute_weather_app.md
  - sources/2026-08-20-001-memory-import/commute_weather_route.md
  - sources/2026-08-26-038-memory-home-project-commute-weather-app/memory-home-project_commute_weather_app.md
  - sources/2026-08-26-039-memory-home-reference-cwa-opendata-api/memory-home-reference_cwa_opendata_api.md
status: active
---

## Overview

固定通勤路線的降雨機率查詢工具，包含一個桌面 WPF 應用程式和 CWA OpenData API 連線配置。

## 通勤路線

**路線**：北投 → 百齡橋 → 重陽橋 → 蘆洲 → 三重 → 新北大橋 → 板橋 → 新北果菜市場 → 亞東醫院

| 方向 | 出發時間 |
|---|---|
| 去程（往亞東醫院） | 07:30–08:40 出發 |
| 返程（往北投） | 17:30–18:40 出發 |

**查詢規則**：問天氣時若未指定路線，預設查整條路線每一站的條件，以表格呈現逐段狀況，不只查起點/終點。

## 桌面 App

**位置**：`<WORK-SCRIPT>\CommuteWeatherApp\`

| 檔案 | 說明 |
|---|---|
| `app.ps1` | WPF GUI 主程式，有 try/catch，錯誤記錄到 `error.log` |
| `config.json` | CWA API key（app 自己的副本）、dataset IDs、路線、通勤時段 |
| `weather.ico` | 自訂圖示 |
| `通勤天氣.lnk` | 桌面捷徑，完整啟動參數：`powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File app.ps1` |
| `test_logic.ps1`、`test_0721.ps1` | headless 測試腳本，保留供未來 debug，正常使用不需要 |

**建置時間**：2026-07-17/18 建置並端對端驗證通過。2026-07-18 從 `<USER-HOME>\CommuteWeatherApp\` 搬到現址（原因見 [[Claude Tool Rules]] 的 work-script 存放慣例）。

**功能**：
- DatePicker 遮蔽過去日期和超出 +6 天的日期（`DisplayDateStart`/`DisplayDateEnd`），對應 CWA 實際資料覆蓋邊界
- 選日期自動觸發查詢（`DatePicker.SelectedDateChanged`），不需按按鈕；查詢按鈕仍保留供手動重觸發；視窗開啟時也會對今天先查一次
- 3 小時精度 PoP（0-3 天）或 12 小時精度（4-6 天）
- 每段取各站 PoP 最大值（worst-case / max-risk-node 方法論），不是取平均
- 通勤時段跨 CWA 時間區塊時（例如 17:30-18:40 跨越 15:00-18:00 / 18:00-21:00 邊界），拆成兩張卡片分別顯示
- CWA 尚未計算 PoP 時（原始值 `-`）顯示說明文字而非空白
- 視窗用 `SizeToContent="Height"`（搭配 `MaxHeight`/`MinHeight` 與內部捲動的 `ScrollViewer`），貼合實際卡片內容，避免結果少時下方留大片空白

**已知陷阱**（修復記錄）：
1. `Invoke-RestMethod` 誤將 UTF-8 解碼為 Latin-1 → 改用 `WebClient.DownloadData` + `UTF8.GetString`
2. 3 日 dataset 實際覆蓋 day+0 到 day+3，不是 day+2；門檻從 `-le 2` 改為 `-le 3`
3. 捷徑開啟後閃退無 log → PowerShell 預設 ExecutionPolicy 限制，捷徑加 `-ExecutionPolicy Bypass` 解決

**除錯起點**：看 `error.log`；捷徑閃退無反應先查 `Get-ExecutionPolicy -List`。

## CWA API

API key 存在本機 knowledge asset：`~/.claude/knowledge/reference-cwa-opendata-api/`（kind=knowledge，遵循 asset-set v0.4.0 規範）。

| 檔案 | 內容 |
|---|---|
| `PURPOSE.md` | asset scope 與非目標 |
| `CONTENT.md` | 授權 key 位置、常用 dataset IDs、query pattern、使用建議 |
| `KNOWLEDGE.md` | 環境陷阱（python3 stub、UTF-8 BOM） |

**維護規則**：要更新資料時**直接編輯 knowledge asset 的 `CONTENT.md`**，不要更新 memory pointer 的內容——knowledge asset 是這份資料的 single source of truth。

**為什麼 memory 端要保留一條 pointer**：agent 常會 grep memory 找 topic keyword。若整條 memory 刪除，agent 搜 `cwa`／`opendata`／`weather` 相關會 miss；保留 pointer 是為了把 agent 導向 knowledge asset。

## Relationships

- [[Home Infrastructure]] — 家用機環境

## Notes

此 app 是獨立執行檔，不需要 Claude Code 就能運作（桌面捷徑雙擊即可）。維護時直接讀 `app.ps1` 為準，這個 wiki page 是摘要/定位器，不是規格文件。
