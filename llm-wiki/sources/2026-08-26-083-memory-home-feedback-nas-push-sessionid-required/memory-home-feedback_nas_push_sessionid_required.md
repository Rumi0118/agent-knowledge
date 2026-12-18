---
name: feedback-nas-push-sessionid-required
description: "workflow-backup-git.ps1 v2.0.3起-SessionId自動讀env:CLAUDE_CODE_SESSION_ID，NAS push不用再手動帶session id——記錄此事的演變，避免誤以為仍需手動操作"
metadata:
  type: feedback
---

**已於 2026-07-26 自動化，這條規則本身現在只是背景知識，不用再手動照做**：`workflow-backup-git.ps1` v2.0.3 起，`-SessionId` 參數預設會自動讀 `$env:CLAUDE_CODE_SESSION_ID`（Claude Code harness 本身就會設定這個環境變數，值跟 scratchpad 路徑裡的 GUID 一致）。呼叫 `commit-push`/`push` 時**不需要**再手動從 scratchpad 路徑取出 session id 帶入 `-SessionId`，直接呼叫即可，NAS push 會自動生效。

**Why 保留這則記錄：** 這條原本記錄的是「Claude 每次都忘記帶 `-SessionId` 導致 NAS 被跳過」的根因與人工解法；使用者後續要求「把固定的地方做成 script 運作，減少讓 Claude 思考處理的比例」，於是把這個人工步驟直接做進 script 本身（讀環境變數），徹底消除這個容易忘記的動作，而不是只補一條「记得要做」的提醒。保留這則記錄是為了說明「為什麼現在不用做」，避免未來看到舊版本認知（例如從 process log 或其他機器同步過來的舊指令）又誤以為需要手動帶入。

**How to apply：**
- 正常呼叫 `workflow-backup-git.ps1 -Action commit-push` 或 `-Action push`，**不用帶 `-SessionId`**
- 只有在 Claude Code 環境之外手動執行這支 script（環境變數不存在）時，才需要自己指定 `-SessionId "<id>"`
- 若某次執行意外看到「SKIP nas push: no session id available」，代表連環境變數都讀不到，屬於非正常情況（例如 script 被複製到別的執行環境），值得跟使用者確認，不是常態

**邊界：** 此參數只影響 `nas` 這個遠端，GitHub（`origin`）push 一律照常進行，跟這個參數無關。
