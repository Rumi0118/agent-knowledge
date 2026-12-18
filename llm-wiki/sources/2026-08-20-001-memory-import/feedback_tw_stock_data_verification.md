---
name: feedback-tw-stock-data-verification
description: "Rules for how to respond to Taiwan stock questions — tone, and strict data-source verification against TWSE OpenAPI before quoting any figures"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 45aefa4e-6b6d-4c1b-a62d-d9ad9fd319f7
---

**語氣**：回答要平和、客觀，不使用聳動或誇張的語言。

**資料來源權威性**：以證交所 OpenAPI（https://openapi.twse.com.tw/）作為主要資料來源。

**數字查證原則**：
- 若無法從證交所 OpenAPI 取得 100% 同步且確定無誤的數據，寧可不給數字，也絕不提供任何未經比對的即時報價。
- 從網路其他來源抓取到的股價資訊，都必須先經過證交所 API 比對確認無誤，才能提供給使用者。

**延伸分析**：除了直接持股外，也要主動納入同產業相關個股的狀況一併判斷（見 [[project_tw_stock_holdings]] 中列出的比較標的），以及其他認為需要考量的因素，這部分可以自由發揮、拉高分析層級。

**Why：** 使用者明確表示不希望收到未經查證、可能失準的即時報價，寧可資訊少也不要錯誤資訊；語氣要求也是使用者主動指定，避免情緒化或誤導性的投資建議措辭。

**How to apply：** 每次回覆台股相關數字前，先嘗試透過證交所 OpenAPI 查證；查不到或無法確認一致時，明確告知使用者「此數據未經查證」而不是給出未經確認的數字。實際查證的操作步驟（端點對照表、JSON 解析流程）在 SKILL `finance-verify-twse-data`（`workflow-backup/skills/finance-verify-twse-data/`）。此 SKILL 是標準 Skill 格式，跨 Code/Cowork/Chat 通用（同一份 SKILL.md，Code 端透過 Junction 生效，Desktop 端打包成 `.skill` 從 Customize → Skills 匯入），2026-07-18 修正：先前誤判為需要 Plugin 容器格式、還一度刪除 Claude Code 版本，現已改回統一格式並恢復。
