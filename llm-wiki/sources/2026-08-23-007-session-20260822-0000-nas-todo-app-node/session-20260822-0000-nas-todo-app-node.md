---
title: iPad 2 Todo List — NAS Node.js 部署歷程與最終方案
date: 2026-08-22
cwd: <WORK-SCRIPT>\ipad-todo-app
topics: [nas-deployment, nodejs, ipad-ios9, todo-app]
status: raw
---

## §A 關鍵問題

為 iPad 2（iOS 9.3.5 / Mobile Safari）建立私有 Todo List，需部署到 Synology NAS，前端限 ES5，後端提供 REST API 供 AI Agent 使用。

---

## §B 結論・決策・解法

### 部署方案演進（全部失敗直到最後）

| 方案 | 結果 | 原因 |
|------|------|------|
| FastAPI + Docker on NAS | 放棄 | NAS 約10年機齡，效能不足跑 Docker |
| NAS PHP (Web Station) | 失敗 | Nginx 未啟用 PHP → 302 redirect；啟用後 PHP-FPM 500 |
| Windows PC Node.js | 使用者拒絕 | PC 記憶體 91%、CPU 68%，不應再加負擔 |
| **NAS Node.js v12（最終）** | **採用** | NAS 已裝 Node.js v12，直接跑 server.js |

### 最終架構

- NAS Node.js server：port 8001，`/volume1/web/todo-app/server.js`
- 入口：`http://<NAS-IP>:8001`
- NAS port 80（Web Station）的 `index.html` 設 meta refresh redirect → `http://<NAS-IP>:8001`
- 資料存於：`/volume1/web/todo-app/data/tasks.json`（JSON，無 DB 依賴）

### NAS 啟動設定（使用者待完成）

DSM → 控制台 → 工作排程器 → 建立觸發的工作：
- 觸發事件：開機
- 使用者：root
- 指令碼：`node /volume1/web/todo-app/server.js &`

---

## §C 長期事實

**環境**
- NAS IP：<NAS-IP>，NAS 已裝 Node.js v12（Package Center）
- NAS web root SMB 路徑：`<NAS-SMB>\web\` → NAS 路徑：`/volume1/web/`
- Todo app NAS 路徑：`/volume1/web/todo-app/`（SMB：`<NAS-SMB>\web\todo-app\`）
- 原始碼（Windows 開發機）：`<WORK-SCRIPT>\ipad-todo-app\`

**server.js 技術規格**
- 純 Node.js built-in 模組（http, fs, path, url）— 無 npm 依賴，相容 Node.js v12
- REST API：GET/POST/PATCH/DELETE `/api/tasks`，GET `/api/categories`
- 重複任務：PATCH is_completed=1 且 is_recurring=1 → 自動新增下一次（next_due = 今日+interval 天）
- 資料格式：JSON file（`data/tasks.json`），`next_id` 自增

**前端 ES5 相容規則（iOS 9 / Mobile Safari）**
- `var` 取代 `const`/`let`，`function(){}` 取代箭頭函式
- `XMLHttpRequest` 取代 `fetch`，callback 取代 async/await
- CSS：`-webkit-` prefix，無 CSS Grid，`min-height: 44px` touch target

**PHP 封存**
- 舊 PHP 檔案封存至 `<NAS-SMB>\web\_archived_20260820\`（api.php, test.php, ping.php）

---

## §D 踩雷

**NAS Nginx 不執行 PHP → redirect loop**
觸發：部署 api.php 到 `<NAS-SMB>\web\`，瀏覽器請求 `/api.php?resource=tasks`
現象：Nginx 302 redirect 所有 .php 請求到根目錄，包含子目錄路徑也被剝除（`/ipad-todo-app/api.php` → `/?resource=tasks`）
修法：Web Station 啟用 PHP，但啟用後改為 500（PHP-FPM 設定問題），最終放棄 PHP 改用 Node.js

**Node.js 部署在 PC → 被使用者拒絕**
觸發：因 NAS PHP 失敗改在 Windows PC 跑 Node.js server（port 8001）
現象：PC 工作管理員顯示記憶體 91%、CPU 68%，使用者截圖要求移除
修法：立即 kill node process、移除 Startup 捷徑，改部署到 NAS
規則：**此 PC 資源已滿，任何常駐 server 只能部署到 NAS，不得佔用 PC**
