---
title: Permission-lifecycle 稽核執行（delta 305 & 312）
date: 2026-08-23
cwd: <CLAUDECODE-ROOT>
topics: [permission-lifecycle, settings-json, audit, rules]
status: raw
---

## §A 關鍵問題

permission-lifecycle hook 偵測到 allow rule count 超出 watermark 門檻（delta 305/416、delta 312/423），執行 Section C 完整稽核流程並處理兩筆 TODO。

## §B 結論・決策・解法

- **稽核結果**：stale=0（111 user-wide rules 全活躍）；[NO RULE] 2 筆；Edit/Write cluster 建議多筆
- **新增 rules（寫入 user-wide `~/.claude/settings.json`）**：
  1. `PowerShell(& "<WORK-SCRIPT>\asset-governance\script\asset-governance-workflow.ps1" -Action *)` — quoted path 版，補原有無引號版的命中缺口（see §D）
  2. `PowerShell(& "<USER-HOME>\.claude\executions\checks\**")` — 覆蓋 checks 子目錄（原有 `\checks\*.ps1` 不匹配子目錄路徑）
  3. `Write(<CLAUDECODE-ROOT>\llm-wiki\**)` — Edit/Write cluster [16x/15 files]
  4. `Edit(<CLAUDECODE-ROOT>\llm-wiki\**)` — Edit/Write cluster [15x/5 files]
- **Watermark 更新**：111 → 115（2026-08-23）
- **312 project-level rules**：`clean-project-local` dry-run 確認 0 筆 one-off，皆為活躍 project-scoped 規則，不需清理
- **`Write(<USER-HOME>\.claude\hooks\**)` 被擋**：auto-mode self-modification 政策阻擋，已加入 TODO [maintenance] 待手動處理（Edit/Write cluster [7x/5 files]）
- **deny-log**：5 筆 rm -rf 攔截，無 FP；**whitelist-log**：空（see §D）
- 兩筆 TODO 完成：commit `964ac92`、`f2b89a4`（workflow-backup main）

## §C 長期事實

- user-wide `~/.claude/settings.json` 目前 115 active rules（watermark 2026-08-23）
- project-level `<CLAUDECODE-ROOT>\.claude\settings.local.json` 約 312 rules，hook-session-start 合計偵測 count=423；整理目標一律寫 user-wide（§D 規範）
- `workflow-backup/settings/global-permissions-allowlist.json` 不存在（未建立的已知 gap）— settings.json 的 permissions.allow 備份目前缺失
- 稽核 CLI：`<USER-HOME>\.claude\hooks\permission-lifecycle\permission-lifecycle-clean.ps1 -Action <verb>`

## §D 踩雷

**quoted vs. unquoted path 導致 rule 無法命中**
觸發：settings.json 有 `PowerShell(& C:\...\asset-governance-workflow.ps1 *)` 無引號 rule，但實際命令執行時路徑有引號 `& "C:\...\asset-governance-workflow.ps1" -Action <verb>` → analyze 顯示 [NO RULE] 24x → 修法：額外加一條 quoted 版本 rule。

**$SCRATCH 變數導致 whitelist scratchpad-cleanup 無法命中**
觸發：scratchpad 清理指令寫法 `SCRATCH="..."; rm -rf "$SCRATCH/subdir"` → hook quote-strip 只移除 `"..."` 內容，`$SCRATCH` 是 shell 變數不展開 → strip 後剩 `rm -rf`（無路徑資訊）→ whitelist pattern 檢查 `/AppData/Local/Temp/claude/` 子字串找不到 → deny-log 記一筆誤擋（但不影響流程，該指令本就被 deny）→ 已知無 fix（hook 在 shell 展開前執行，變數值不可見）。建議做法：scratchpad 清理改用完整字面路徑 `rm -rf "/c/Users/.../scratchpad/xxx"` 而非 $SCRATCH 變數。
