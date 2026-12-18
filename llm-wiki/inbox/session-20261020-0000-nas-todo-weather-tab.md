---
title: NAS todo app 加入天氣分頁 — 前端完成與部署
date: 2026-10-20
cwd: <CLAUDECODE-ROOT>
topics: [nas-node-app, weather-tab, cwa-api, ios9-compat]
status: raw
---

## §A 關鍵問題

把通勤天氣查詢整合進 NAS Node.js 待辦事項 app，做成分頁介面（待辦 + 天氣），部署到 NAS。

---

## §B 結論・決策・解法

- **全部 4 個檔案** 已在 2026-08-27 成功部署至 `<NAS-SMB>\web\todo-app\`：
  - `config.json`（CWA API key + 通勤路線）
  - `server.js`（加入 `/api/weather` endpoint）
  - `index.html`（分頁 UI，ES5 相容）
  - `style.css`（tab bar + 天氣卡片樣式）
- `index.html` 完全重寫，改為雙分頁架構：
  - 固定 tab bar（50px）在最上方
  - 預設顯示「待辦」分頁；點「天氣」首次切換時自動查今日天氣
  - 天氣分頁：日期選擇器 + 查詢按鈕 → XHR 呼叫 `/api/weather?date=YYYY-MM-DD`
- `style.css` 修改：
  - 新增 `#tab-bar`、`.tab-btn`、`.tab-btn.active`
  - `#add-bar { top: 0 }` → `top: 50px`
  - `#task-list { margin-top: 110px }` → `160px`
  - 新增 `#weather-bar`、`#weather-result`、`.wx-card`、`.pop-low/.pop-mid/.pop-high/.pop-unknown` 等天氣卡片樣式
- NAS Node server **尚未重啟**：SSH port 22 被拒（見 §D），需手動從 DSM 重啟
- 前一個 session（`session-20260822-0000-nas-todo-app-node.md`）負責 server.js + config.json，本 session 完成 index.html + style.css

---

## §C 長期事實

- **NAS app 位址**：`http://<NAS-IP>:8001`（內網）
- **檔案路徑（NAS）**：`/volume1/web/todo-app/`，SMB 為 `<NAS-SMB>\web\todo-app\`
- **iOS 9 Safari ES5 限制**：不能用 `const`/`let`、arrow function、template literal、`fetch`；一律用 `var`、`function`、字串拼接、`XMLHttpRequest`
- **API key 安全規則**：CWA key 只放 `config.json`（NAS 本地），絕對不進 frontend JS
- **天氣顏色規範**：
  - `pop-low`（< 35%）：`#e6f1fb` 藍底 / `#0c447c` 文字
  - `pop-mid`（35–59%）：`#faeeda` 橘底 / `#633806` 文字
  - `pop-high`（≥ 60%）：`#fcebeb` 紅底 / `#791f1f` 文字
  - `pop-unknown`（null）：`#f2f2f7` 灰底 / `#636366` 文字
- **CWA PoP `"-"` 值**：氣象署尚未計算時回傳字串 `"-"`，前端 `parsePop()` 以 `/^\d+$/.test(v)` 過濾，傳 `null`，UI 顯示「機率尚未公佈」
- **worst-case 原則**：通勤路線取各路段 PoP 最大值（不平均）

---

## §D 踩雷

**SSH port 22 被拒** → `ssh admin@<NAS-IP>` 回 `Connection refused` → Node server 無法遠端重啟
- 觸發：部署完 4 個檔案後嘗試 SSH 連進 NAS kill + restart server.js
- 現象：`ssh: connect to host <NAS-IP> port 22: Connection refused`
- 修法：改從 DSM Web 介面的「工作排程器」手動執行 restart task，或確認 NAS SSH port（可能改過預設 port）
