# Changelog

## 2026-08-23 — 2尺缸新增燈魚、鼠魚死亡一隻
- 金三角燈 +5（×4 → ×9）
- 紅燈管 +7（Hemigrammus erythrozonus，新入缸，獨立於紅蓮燈列記）
- 鼠魚死亡 1 隻（×2 → ×1），死因未知
- 更新日期標記

## 2026-07-17
- 建立此 SKILL，記錄三缸+沉水過濾槽系統的完整基準資料（缸體配置、生物庫存、流道配置、目前問題與飼養優先序），避免每次討論魚缸問題都要重新詢問。
- 誤判為需要 Cowork 專用，改用 Plugin 容器格式（`.claude-plugin/plugin.json`）打包到 `workflow-backup/plugins/fishtank-status/`。

## 2026-07-18 — 修正：改回標準 Skill 格式，回到共用 skills/
依 `meta-skill-taxonomy` § 4 Step 3 決策程序重新審核：本 SKILL 純粹是知識/背景資料，沒有跨專案分享/版本化管理需求，不需要 Plugin 容器。Skill 格式本身跨 Chat/Cowork/Code 三個 surface 通用（同一份 SKILL.md，Code 端用 `~/.claude/skills/`，Desktop 端打包成 `.skill` 從 Customize → Skills 匯入），不需要在 Code / Cowork 之間二選一。做法沿用 `finance-verify-twse-data` 同日的重構模式：

- 搬回 `workflow-backup/skills/fishtank-status/SKILL.md`（跟其他共用 SKILL 同一層），透過既有 Junction 恢復到 Claude Code 這邊
- 舊的 `plugins/fishtank-status/` 資料夾與其中的 Plugin 格式 zip 已刪除
- 另外打包一份 `.skill`（zip 內只有 `fishtank-status/SKILL.md`，無 plugin.json）供 Customize → Skills 分頁匯入
- 內容本身（缸體配置、生物庫存、流道等）沒有變動，只是儲存格式與位置修正
