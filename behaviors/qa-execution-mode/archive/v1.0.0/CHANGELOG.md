# CHANGELOG — qa-execution-mode

## v1.0.0 — 2026-07-23

初版。以 `i-have-adhd` skill 為底盤改造成 QA 工程師專用工作模式。

**原因**：使用者為 QA 工程師，「產品把關最後一關，任何一個步驟都不能忽略細節」；i-have-adhd 的輸出塑形高度契合，需再疊加 QA 驗證層。

**Added**（相對 i-have-adhd 底盤）
- QA 疊層：Verification、Definition of Done、Traceability、Risk-based Testing、Blind spots、Confidence check、Think Like Production。
- reader 由「has ADHD」改寫為「Senior QA Engineer」，供團隊共用。

**Changed**（相對本次草稿，依使用者確認）
- 回覆結構改為**依任務大小縮放**：小任務僅核心三段。
- 時間估計由具體時長改為**複雜度 S/M/L**；僅人工測試計畫用具體工時。

**跨 surface**
- 移除 `disable-model-invocation`，改由 description 限定「僅使用者明確要求開啟時載入」——讓模式在 Chat / Cowork / Code 三個 surface 都能用講的開啟（Chat/Cowork 無斜線命令，該旗標會使其無法觸發）。
- 散佈：Code 放 `~/.claude/skills/`；Chat/Cowork 打包 `.skill` 匯入。

**維持**
- 清單上限 5 項不變。
- 沿用 i-have-adhd 的 lead-with-action / number-steps / restate-state / matter-of-fact-errors / when-to-break / pre-send-check 骨架。
