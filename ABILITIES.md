# ABILITIES

## 這份文件記錄什麼

各項能力的詳細內容各自記錄在自己的 `SKILL.md`／`README.md` 裡，這裡只記錄摘要——一句話講清楚「實際應用面」。

## 摘要

| 能力 | 位置 | 實際應用面 |
|---|---|---|
| qa-execution-mode | `behaviors/qa-execution-mode/` | 以 QA 工程師視角塑形每則回覆，降低缺陷逃逸到 production 的機率 |
| game-fix | `skills/game-fix/` | 修正／改良 Nikke／GF2／PokeCard／ankulua-gf 單一函式的標準流程與 SikuliX 維護方法論 |
| game-sikulix-index | `skills/game-sikulix-index/` | 遊戲自動化任務的入口：系統架構、現行腳本、關鍵路徑與規則 |
| game-sikulix-gf2 | `skills/game-sikulix-gf2/` | GF2.py 函式層級索引與專屬踩雷 |
| game-scheduler-index | `skills/game-scheduler-index/` | 改 game-scheduler.ps1 前的觸發規則、關鍵路徑、改版流程索引 |
| game-log-bridge | `skills/game-log-bridge/` | 遊戲 log 的 Dropbox→R:→NAS 三層封存管理 |
| creditcard-statement-sync | `skills/creditcard-statement-sync/` | 信用卡帳單 PDF 解密、記入 Google Sheet 記帳、繳款核對與保單電信 PDF 歸檔 |
| finance-verify-twse-data | `skills/finance-verify-twse-data/` | 用證交所 OpenAPI 查證台股股價、營收、財報數字 |
| weather-cwa-commute | `skills/weather-cwa-commute/` | 用中央氣象署開放資料查通勤路線逐 3 小時降雨機率 |
| claude-backup | `skills/claude-backup/` | workflow-backup 的每日備份、NAS 鎖機制與 SKILL 封存程序 |
| delegation-maintenance | `skills/delegation-maintenance/` | 派工 verb／MCP tool／subagent 的新增、修改、合併、退役 |
| delegation-enhance | `skills/delegation-enhance/` | 派工與流程檢討：問題→原因→建議，不動手改 |
| start-mission | `skills/start-mission/` | Session 開場初始化與入口回報 |
| gemini-cli-deploy | `skills/gemini-cli-deploy/` | Gemini CLI 的 workspace 邊界、工具能力、配額與 WorkDir 用法 |
| meta-create-skill | `skills/meta-create-skill/` | 建立新 SKILL 的 SOP：分類、命名、模板、位置、驗證 |
| meta-skill-writing-guide | `skills/meta-skill-writing-guide/` | SKILL 內容該寫什麼、不該寫什麼的判斷規範 |
| meta-skill-taxonomy | `skills/meta-skill-taxonomy/` | Claude Code 擴充功能（Skill／Subagent／Command／Hook／Plugin）分類 |
| meta-crystallize-workflow | `skills/meta-crystallize-workflow/` | 把重複流程固化成互動式 script 的方法論 |
| grilling | `skills/grilling/` | 持續追問使用者，壓力測試計畫、決策或想法 |
| grill-me | `skills/grill-me/` | 精簡版訪談，磨利計畫或設計 |
| tdd | `skills/tdd/` | 測試先行開發：red-green-refactor 與整合測試 |
| llm-wiki | `llm-wiki/` | 個人 LLM wiki 的本體：`SCHEMA.md` 規則、`inbox/` 待整合筆記、`sources/` 原始來源、`wiki/` 整合後頁面；由 wiki-save／wiki-ingest／wiki-lint 維護 |
| desktop-tools | `desktop-tools/` | 桌面端輔助工具：`stock-query/`（台股查詢腳本、SKILL 與查詢暫存資料） |
| framework-install-v4 | `skills/framework-install-v4/` | `/framework-install-v4`：從 NAS claude-skills 找較新的 agent-framework、agent-space-rumi 壓縮檔，併入本機 clone 後接 `/framework-install`、`/space-install` |
| framework-feedback-v4 | `skills/framework-feedback-v4/` | `/framework-feedback-v4`：把 agent-framework／agent-space-rumi 的安裝或使用問題寫成單檔 MD 放到 NAS feedback 資料夾，附 asset 辨識與前因後果 |
