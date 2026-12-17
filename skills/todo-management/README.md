# Purpose — todo-management

- 讓 Claude 以最低 token 成本維護一份共用 TODO.md
- 支援 remote-git、local-folder、skill-link 三種 sync target
- Sync target 從 MEMORY `reference_todo_sync_target.md` 解析，SKILL 不硬編路徑或主機資訊
- TODO.md 所有變更透過 session scratchpad `todo-staging.md` 中介，不對 TODO.md 直接使用 Read / Write / Edit tool
- TODO.md 條目格式固定為 `- [ ] **[Category] Summary** <model>` 加 2-space 縮排 Notes
- Category tag `[XXX]` 對應 `## [XXX]` heading，append-only 不 reorder 既有條目
- 每個條目帶 model 標記（haiku / sonnet / opus），依任務複雜度標記，預設 sonnet
- 附件（plan / evidence / draft）存於 sync 目標對應位置（remote-git 場景放 repo `07-plans/`），TODO 條目引用絕對路徑
- Remote-git 場景透過 asset script（由 MEMORY `[[reference-asset-storage-path-asset-script]]` 解析）呼叫 backend，Claude 不硬編 script 路徑或 backend 連線資訊
- 刪除條目直接從 TODO.md 移除，不留 archive；git history 為稽核軌跡
- 本 SKILL 只維護 TODO.md 本體，不與 Google Tasks、`calendar_create_todo`、`TaskCreate` 整合
- 檔案結構符合 asset-set functional kind：README.md、USER-PROMPT.md、SKILL.md、KNOWLEDGE.md 四檔，不含 PURPOSE.md / CHECKLIST.md / CHANGELOG.md
- SKILL.md 全英文；README.md、USER-PROMPT.md、KNOWLEDGE.md 使用中文
- KNOWLEDGE.md 以 slug 化條目累積，SKILL.md `## KNOWLEDGE INDEX` 與 KNOWLEDGE.md 條目集合一致
