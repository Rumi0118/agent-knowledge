---
title: /close 後清理決策（2026-08-21 dropbox-game-bridge session）
date: 2026-08-21
cwd: <CLAUDECODE-ROOT>
topics: [game-automation, log-path, memory-cleanup, todo, close-workflow]
status: raw
---

## §A 關鍵問題

/close 掃描後整理出的清理工作：bridge script runtime log 路徑錯置、重複 memory 需刪除、三項文件缺口需追蹤。

---

## §B 結論・決策・解法

### logFile 路徑統一

| 腳本 | 舊 $logFile | 新 $logFile |
|---|---|---|
| `push-log.ps1` | `<WORK-SCRIPT>\dropbox-game-bridge\push-log_run.log` | `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\push-log_run.log` |
| `pull-scripts.ps1` | `<WORK-SCRIPT>\dropbox-game-bridge\pull-scripts_run.log` | `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\pull-scripts_run.log` |

理由：與 game log 統一存放，走 NAS Cloud Sync，遠端手機可查。commit `2db121a`（2026-08-21）。

### memory 清理

- `memory/home/project_game_dropbox_arch_correction.md`：內容多已整合進 wiki inbox `session-20260821-1824-nas-log-backup-path-fix.md`，且有舊錯誤（誤稱 NAS 裝 Dropbox 客戶端，實為 Synology Cloud Sync）→ 已刪除
- `memory/project_game_dropbox_arch_correction.md`（根目錄重複）：同上 → 已刪除
- `memory/MEMORY.md`：移除對應條目，commit `2db121a`

### TODO 新增（commit `2db121a`）

| 項目 | 類型 |
|---|---|
| 手動刪除 `D:\DropboxRealSync`（Windows Explorer） | [Human] |
| `dropbox-game-bridge\README.md` 對齊現況（4 處仍描述 DropboxRealSync） | [Claude] |
| `dropbox-game-bridge\CHANGELOG.md` 補 v1.3.0 條目 | [Claude] |
| 確認 `workflow-backup/plans/game-automation-ops-skill.md` 是否已完成 | [Claude] |

### workflow-backup commit

- hash `2db121a`，38 files changed，GitHub + NAS 均已推送，NAS worktree 同步完畢

---

## §C 長期事實

- **bridge script runtime log 統一位置**：`<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\{push-log,pull-scripts}_run.log`
  - 此目錄走 NAS Cloud Sync（→ Dropbox cloud → 手機），runtime log 遠端可見
  - work-script 目錄下的舊孤兒 log 檔已於 2026-08-21 刪除
- **memory vs KNOWLEDGE 分工**：這台機器 game 系統的路徑/配置事實 → 存進 `game-automation-ops/KNOWLEDGE.md` 或 `game-scheduler/SKILL.md`，不寫 memory；memory 留給「行為規範、操作偏好、外部 reference」類型

---

## §D 踩雷

**架構事實錯寫進 memory**  
觸發條件：釐清 home PC / NAS / Dropbox 路徑架構後，直覺把「這台機器的配置事實」寫進 project memory  
現象：memory 多了一份 `project_game_dropbox_arch_correction.md`，內容跟 KNOWLEDGE 重複且有部分錯誤，/close 時才發現需要清理  
修法：game 系統配置事實首先查 `game-automation-ops/KNOWLEDGE.md` 和 `game-scheduler/SKILL.md`；無對應 slug 才考慮 memory

**wiki-save 只存到 /close 之前的內容**  
觸發條件：/close 後又做了清理工作（log 路徑、memory 刪除、TODO 新增），沒有及時跑第二次 /wiki-save  
現象：第一條 wiki entry 只覆蓋主 session，/close 後的決策在 git log 裡但不在 wiki inbox  
修法：/close 後如果有實質決策（非「確認無誤」），補跑一次 /wiki-save
