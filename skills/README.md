---
name: skills
description: 提供共同工作使用的通用 Skill（非 Framework 自管用）：待辦、遊戲自動化、財務查證、備份、方法論與工作模式等領域的 SKILL 集合
---

# skills

每個子資料夾是一個獨立 Skill，部署時以 junction 掛到 `~/.claude/skills/<名稱>`。Framework 自管的 Skill 不放這裡，放在 agent-framework。

## 任務 → Skill 對照

| 任務 | Skill |
|---|---|
| 待辦：新增／讀取／整理 TODO.md | `todo-management` |
| 待辦：判斷 [Claude] / [提醒] 標籤 | `todo-claude-scope-tag` |
| 待辦：TODO.md 與 Google Tasks 雙向同步 | `todo-google-tasks-sync` |
| 修正／改良遊戲腳本某個函式 | `game-fix` |
| 動遊戲自動化前先看系統架構與關鍵路徑 | `game-sikulix-index` |
| 改或查 GF2.py 某功能 | `game-sikulix-gf2` |
| 改 game-scheduler.ps1 前的入口索引 | `game-scheduler-index` |
| 遊戲 log 三層封存（Dropbox→R:→NAS） | `game-log-bridge` |
| 信用卡帳單解密、記帳、繳款核對 | `creditcard-statement-sync` |
| 查證台股股價／營收／財報數字 | `finance-verify-twse-data` |
| 查通勤路線降雨機率 | `weather-cwa-commute` |
| workflow-backup 每日備份、NAS 鎖、SKILL 封存 | `claude-backup` |
| 派工／MCP tool／subagent 的新增、修改、退役 | `delegation-maintenance` |
| 派工後檢討（問題→原因→建議） | `delegation-enhance` |
| Session 開場初始化 | `start-mission` |
| 部署與使用 Gemini CLI | `gemini-cli-deploy` |
| 建立新 SKILL | `meta-create-skill` |
| 撰寫／審查 SKILL 內容 | `meta-skill-writing-guide` |
| 擴充功能（Skill/Subagent/Command/Hook/Plugin）分類 | `meta-skill-taxonomy` |
| 把重複流程固化成互動式 script | `meta-crystallize-workflow` |
| 逼問計畫／設計的盲點 | `grilling`、`grill-me` |
| 測試先行開發（red-green-refactor） | `tdd` |

## 邊界

- 遊戲相關：先讀 `game-sikulix-index`，再依需要進 `game-sikulix-gf2`／`game-scheduler-index`／`game-fix`。
- `grilling` 與 `grill-me` 用途相近（都是逼問計畫或設計），依需要擇一載入。

## 環境資訊占位符

skill 只記方法，不放具體路徑、主機名稱與帳號識別。內文出現的 `<NAS-HOST>`、`<USER-HOME>`、`<ACCOUNT-EMAIL>` 這類 `<占位符>`，實際值記在 agent-space-rumi 的 `project/repeatable/asset-maintain/machine-env/ENV.md`（只在本機使用）。
