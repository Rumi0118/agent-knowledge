# Wiki Index

_Last updated: 2026-09-08 — 21 pages total_

## Entities

- [Backup System](backup-system.md) — workflow-backup git repo（GitHub + NAS 雙遠端）、NAS .push-owner 鎖定協議、觸發原則
- [Balcony Succulent System](balcony-succulent-system.md) — 前陽台百盆多肉的分層接力集水系統：空間硬限制、已定案方案、材料與施工重點（規劃完成未施工）
- [Commute Weather System](commute-weather-system.md) — 通勤路線（北投↔亞東醫院）降雨機率 WPF 桌面 app 與 CWA API 配置
- [Creditcard Statement Sync](creditcard-statement-sync.md) — 每月信用卡帳單 PDF 自動整理進 Google Sheets，含各銀行帳單來源、DPAPI 密碼、玉山網銀整合
- [Fishtank System](fishtank-system.md) — 三缸共用沉水過濾槽的水族系統：缸體配置、生物庫存、兩條流道、已知問題與飼養優先序
- [Fitness Baseline](fitness-baseline.md) — 體態數據、慢性傷痛史、每日訓練菜單、公寓環境限制與目標
- [Game Automation System](game-automation-system.md) — SikuliX/Ankulua 按鍵遊戲自動化系統，管理 Nikke/GF2/PokeCard/GirlsFrontline 四款遊戲（2026-09-09 補：2026-09-06 三 session 協作事故＋「已修好」驗證判準、RunCMD 適用範圍呼叫者表；2026-08-26 補：引擎環境、2026-08-04 bat 事故、2026-08-08 deadlock、Nikke 加速計畫、封存決策、semaphore 設計表）
- [Gemini CLI System](gemini-cli-system.md) — @google/gemini-cli 部署、workspace 邊界機制、ask-gemini wrapper、quota 限制
- [Home Infrastructure](home-infrastructure.md) — 家用機桌機規格、實體設備清單、Cowork 停用原因、memory 目錄 junction 架構
- [iPad Todo App](ipad-todo-app.md) — iPad 2（iOS 9）專用 Todo List，NAS Node.js v12 部署，REST API 供 AI Agent 使用
- [Permission Lifecycle](permission-lifecycle.md) — auto-allow 規則的完整生命週期：新增評估、寫法偏好、wildcard target spec（S1–S4）、固化 script 後的規則回收
- [QA Execution Mode](qa-execution-mode.md) — QA 工程師工作模式 SKILL，以 Senior QA Engineer 角色疊加驗證層
- [Stock Query System](stock-query-system.md) — 台股查詢工具鏈（/stock command + subagent + fetch-stock-data.ps1），含持股背景（7786/0050）
- [Todo Management System](todo-management-system.md) — TODO.md 主檔 + Google Tasks 同步，憑證路徑與同步狀態檔位置
- [Wiki Save Skill](wiki-save-skill.md) — `/wiki-save` SKILL：四段摘要筆記寫入 inbox/ 並 git commit，不跑 ingest

## Concepts

- [Memory and Skill System](memory-and-skill-system.md) — Claude Code 的 memory/skill 兩層持久化系統設計，含分類規則、操作工具、asset 管理
- [Session Lifecycle System](session-lifecycle-system.md) — Claude Code session 三段架構（start-mission → delegation-planning → /close），含稽核層與 execute-item TDD 機制

## Summaries

- [Claude Tool Rules](claude-tool-rules.md) — 工具選擇（PowerShell vs Bash）、路徑格式、語言、work-script 存放、交付前測試等操作規範
- [Claude Workflow Rules](claude-workflow-rules.md) — 執行前確認、回溯審查、SKILL SOP 遵循、target-spec 迭代等協作行為規範
- [Dropbox Sync Layer](dropbox-sync-layer.md) — Dropbox Smart Sync reparse point 四症狀同根因、單向通道設計原則、`com.dropbox.ignored` 定案（架構已於 2026-08-20 被 NAS 取代）
- [Pic Click Migration](pic-click-migration.md) — 2026-07-20 舊一代點擊函式 366 處遷移到 `pic_click` 的 7 階段紀錄、本地重複定義陷阱與教訓

## Stubs

_目前無 stub 頁面。_
