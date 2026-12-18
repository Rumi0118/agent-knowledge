---
name: feedback-process-log-reminder
description: 每天 17:13 提醒更新 process_log，設定方式與注意事項
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 56f68c75-21c9-4ce8-8e36-19283b0e3f27
---

每個 session 開始時，主動設定每日 17:13 提醒更新 `project_process_log.md`。

**Why:** 用戶希望下班前有提醒，但背景 agent 無法自動寫 log（沒有 session 對話記憶），所以改為提醒用戶在 session 內說「幫我更新 process_log」，由 AI 整理當天內容。

**How to apply:** 用 CronCreate 設定：
```
cron: "13 17 * * *"
prompt: "提醒用戶：現在差不多快下班了，要不要更新 project_process_log.md？如果要，請說「幫我更新 process_log」，我馬上整理今天的內容。"
recurring: true
```

⚠️ CronCreate 是 session-only，Claude Code 關掉就消失。每次重開 session 都要重新設定。
