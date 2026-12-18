---
title: ipad-todo-app 最終確認部署 NAS + session 清理封存
date: 2026-08-22
cwd: <WORK-SCRIPT>\ipad-todo-app
topics: [nas-deployment, nodejs, session-cleanup, archive]
status: raw
---

## §A 關鍵問題

`session-20260822-0000` 寫下的「最終方案」（Node.js on Windows PC）隨即被使用者否決；真正的最終方案是 Node.js 跑在 NAS（Node.js v12 已裝），PC 一行 code 都不留。

此頁補錄翻轉後的實際結果 + /close 清理動作。

---

## §B 結論・決策・解法

### 最終部署狀態（2026-08-22）

- **NAS Node.js server**：port 8001，`/volume1/web/todo-app/server.js`
- **入口**：`http://<NAS-IP>:8001`；NAS port 80（Web Station）`index.html` 設 meta refresh redirect 過去
- **資料**：`/volume1/web/todo-app/data/tasks.json`（auto-created，JSON 格式，無 DB 依賴）
- **NAS server 尚未啟動**：使用者待辦 — DSM → 控制台 → 工作排程器 → 觸發的工作（開機），指令 `node /volume1/web/todo-app/server.js &`

### PC 常駐服務禁止令

使用者截圖工作管理員：記憶體 91%、CPU 68%。明確要求：**任何常駐 server / service 不得跑在這台 PC**，一律部署到 NAS。
詳見 `[[session-20260822-0000-nas-todo-app-node]]` 的踩雷（Node.js 跑 PC 被要求立即移除）。

### /close 清理動作（2026-08-22）

| 動作 | 對象 | 結果 |
|------|------|------|
| 本地刪除 | `~/.claude/plans/idempotent-forging-hamster.md` | 已刪 |
| 本地刪除 | `work-script/ipad-todo-app/start-server.bat` | 已刪（NAS 部署無需 Windows 啟動腳本） |
| 本地刪除 | `work-script/ipad-todo-app/register-task.ps1` | 已刪 |
| 壓縮封存 | `work-script/ipad-todo-app/` → zip | commit `7d1d4c6` |
| 移除本地 zip | archive/work-script/ | commit `5235139` |
| TODO 新增 | `[maintenance] permission-lifecycle audit delta-312` | commit `427fe27` |
| daily flag 重置 | `pending-audit.json` | 已刪 |

---

## §C 長期事實

- **NAS 已裝 Node.js v12**（Synology Package Center），可跑無 npm 依賴的 server.js
- **ipad-todo-app 源碼**封存於 workflow-backup GitHub history：
  - zip 還原：`git checkout 7d1d4c6 -- archive/work-script/ipad-todo-app-20260822.zip`
  - 部署在 NAS SMB 路徑：`<NAS-SMB>\web\todo-app\`（NAS 路徑：`/volume1/web/todo-app/`）
- **規則（反覆確認）**：PC 記憶體與 CPU 長期滿載，不能再加任何常駐程序；NAS 是唯一可接受的 server 執行環境
