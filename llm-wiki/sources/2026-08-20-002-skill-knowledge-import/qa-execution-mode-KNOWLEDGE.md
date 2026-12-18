# KNOWLEDGE — qa-execution-mode

## auto-load-reversed

v1.0.0 初版 SKILL.md description 寫「僅在明確要求時載入」，與使用者實際需求（每 session 自動啟用）相反。v1.1.0 更正為「每個 session 透過 CLAUDE.md 自動啟用」。下次修改 SKILL.md description 前先確認 auto-load 意圖。

## framing-adhd-to-qa

i-have-adhd 是概念底盤來源，SKILL 本體改以「Senior QA Engineer」為敘事角色。若未來有人看到「ADHD」字眼出現在文件中覺得奇怪，原因是此 skill 由 i-have-adhd 改造而來，已在 USER-PROMPT.md 中說明，不是資訊安全問題。

## team-sharing-scope

此 skill 設計為**團隊通用**（QA 同事可直接複用），workflow-orchestrator 和 asset-set 為個人 optional 外掛、非依賴。若分享給他人，接收端只需要這個 skill 資料夾，不需要其他 skill。

## response-scaling-intent

回覆結構刻意設計為「依任務大小縮放」：小任務只用 Next Action / Verification / DoD 三段，避免簡單問答被十段式結構撐爆。這是有意的設計，不是 SKILL.md 寫漏了。
