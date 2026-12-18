---
name: feedback-bash-tool-for-scripts
description: "呼叫固化 script 時用 Bash 工具而非 PowerShell 工具，才能命中 auto-allow 規則"
metadata:
  type: feedback
---

呼叫固化 script（crystallized scripts，即 `.ps1`）時，一律使用 **PowerShell 工具**，不用 Bash 工具。

**Why:** `.ps1` 是 PowerShell 原生格式，PowerShell 工具才是直接路徑。Bash 工具需要繞道 `powershell -ExecutionPolicy Bypass -File ...`，語意上不直覺，也容易造成 auto-allow 規則寫法不一致。統一後：PowerShell 工具 → `.ps1` scripts；Bash 工具 → git / ssh / ls 等 POSIX 指令。

**How to apply:** 所有固化 script 的呼叫一律走 PowerShell 工具（2026-07-21 起，`work-script/` 底下依「Claude 主動呼叫」vs「harness 被動觸發」分成 `scripts/` 跟 `hooks/` 兩個子目錄，主動呼叫的固化 script 都在 `scripts/` 下）：
- `PowerShell: powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\scripts\workflow-backup-git\workflow-backup-git.ps1" ...`
- `PowerShell: powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\scripts\skill-manager\skill-manager.ps1" ...`
- `PowerShell: powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\asset\asset.ps1" -Action memory-* ...`

Auto-allow 規則對應格式：`PowerShell(powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\\scripts\\<name>\\<name>.ps1" *)`

新增固化 script 時，在 settings.json 加的是 `PowerShell(...)` 格式，不是 `Bash(...)`，且路徑要放進 `scripts\<name>\`（若是 SessionStart/Stop/PreToolUse 這類被動觸發的 hook，放 `hooks\<name>\`，不需要額外的 PowerShell/Bash 工具 auto-allow 規則，只要在 `hooks.SessionStart`/`hooks.Stop` 的 `command` 欄位填正確路徑）。

**索引**：全部固化 script/hook 的清單見 `workflow-backup/skills/meta-crystallize-workflow/SKILL.md` § 應用清單，或直接看 `work-script/README.md`（目錄層級索引）。TODO.md 存取已改用 `todo-management` SKILL（非固化 script），不適用本條規則。`work-sync.ps1` 已於 2026-07-24 退役，不再是有效範例。
