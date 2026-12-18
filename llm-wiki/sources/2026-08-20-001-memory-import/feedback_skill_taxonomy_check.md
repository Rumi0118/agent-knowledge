---
name: feedback-skill-taxonomy-check
description: 新增/分類 Skill、Subagent、Slash command、Plugin 相關任務前，一律先查 meta-skill-taxonomy
metadata:
  node_type: memory
  type: feedback
---

任務涉及「新增、分類、或討論 Skill、Subagent、Slash command、Plugin」時，動手前一律先讀 `[[meta-skill-taxonomy]]` 的 § 4 決策程序，不要只依賴當下想到的單一 meta-* SKILL（如 `meta-create-skill`）的 SOP 就動作。

**Why:** 2026-07-18 處理健身內容遷移時，直接套用 `meta-create-cowork-plugin` 的 Plugin 容器格式，沒有跨查 `meta-skill-taxonomy`。事後發現 taxonomy § 4 Step 3 明訂「沒有跨專案分享/版本化管理需求時該用 Standalone `.skill`，不是 Plugin 容器」——三個既有 plugin（fitness-baseline、fishtank-status、finance-verify-twse-data）都可能誤用了 Plugin 格式。單一 SOP 檔案可能在 taxonomy 訂定後沒有同步更新，光靠「照 SOP 字面執行」不足以避免分類錯誤。

**How to apply:** 看到「存成 SKILL」「建 Subagent」「包成 Plugin」「Cowork 要用」等指示時，第一步是讀 taxonomy 決定分類與部署方式，再決定要不要進一步呼叫其他 meta-* SKILL 執行細節。若發現某個 meta-* SKILL 的 SOP 跟 taxonomy 對不上，先跟使用者確認要修哪一邊，不要自己選一個直接做。
