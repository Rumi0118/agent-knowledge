---
title: iPad Todo App
type: entity
tags: [nas, nodejs, ipad, todo-app, deployment]
created: 2026-08-23
updated: 2026-08-23
sources:
  - sources/2026-08-23-007-session-20260822-0000-nas-todo-app-node/
status: active
---

## Overview

為 iPad 2（iOS 9.3.5 / Mobile Safari）建立的私有 Todo List，部署在 Synology NAS 的 Node.js v12 環境，同時提供 REST API 供 AI Agent 使用。

**開發機原始碼**：`<WORK-SCRIPT>\ipad-todo-app\`

## 最終架構

| 元件 | 位置 |
|---|---|
| NAS server | Node.js v12，port 8001，`/volume1/web/todo-app/server.js` |
| 入口 URL | `http://<NAS-IP>:8001` |
| 資料儲存 | `/volume1/web/todo-app/data/tasks.json`（JSON，無 DB 依賴） |
| 重導向 | NAS port 80 的 `index.html` 設 meta refresh → port 8001 |
| SMB 路徑 | `<NAS-SMB>\web\todo-app\` |

## NAS 啟動設定

DSM → 控制台 → 工作排程器 → 建立觸發的工作：
- 觸發事件：開機
- 使用者：root
- 指令碼：`node /volume1/web/todo-app/server.js &`

## server.js 技術規格

- 純 Node.js built-in 模組（`http`, `fs`, `path`, `url`）— 無 npm 依賴，相容 Node.js v12
- REST API：GET/POST/PATCH/DELETE `/api/tasks`，GET `/api/categories`
- 重複任務：PATCH `is_completed=1` 且 `is_recurring=1` → 自動新增下一次（`next_due = 今日 + interval 天`）
- `data/tasks.json` 用 `next_id` 自增管理 ID

## 前端 ES5 相容規則（iOS 9）

- `var` 取代 `const`/`let`，`function(){}` 取代箭頭函式
- `XMLHttpRequest` 取代 `fetch`，callback 取代 async/await
- CSS：`-webkit-` prefix，無 CSS Grid，`min-height: 44px` touch target

## 部署方案演進（全部失敗直到最後）

| 方案 | 結果 | 原因 |
|---|---|---|
| FastAPI + Docker on NAS | 放棄 | NAS 約 10 年機齡，效能不足跑 Docker |
| NAS PHP (Web Station) | 失敗 | Nginx 302 redirect 所有 .php 請求；啟用 PHP-FPM 後改 500 |
| Windows PC Node.js | 被使用者拒絕 | PC 記憶體 91%、CPU 68%，不應再加負擔 |
| **NAS Node.js v12** | **採用** | NAS 已裝 Node.js v12，直接跑 server.js |

**規則：此 PC 資源已滿，任何常駐 server 只能部署到 NAS，不得佔用 PC。**

## 踩雷

**PHP redirect loop**
觸發：部署 `api.php`，Nginx 302 redirect 所有 .php 請求到根目錄，路徑被剝除（`/ipad-todo-app/api.php` → `/?resource=tasks`）
現象：Web Station 啟用 PHP 後改 500（PHP-FPM 設定問題）
修法：放棄 PHP，改用 Node.js 部署至 NAS

**PHP 封存位置**：`<NAS-SMB>\web\_archived_20260820\`（api.php, test.php, ping.php）

## Relationships

- [[Home Infrastructure]] — NAS IP <NAS-IP>，Node.js Package Center 安裝
- [[Todo Management System]] — 主要 TODO.md 管理系統；此 app 是 iPad 專屬輕量版
