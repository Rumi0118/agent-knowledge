<!--
  CLAUDE-delegation-section.template.md
  Ships with delegation-maintenance SKILL. Purpose: seed a fresh machine's
  ~/CLAUDE.md with the ## Delegation pointer block. Append everything BELOW
  the "===8<===" cut-line during bootstrap (see delegation-maintenance §3.4).
  If ~/CLAUDE.md already has a ## Delegation block, reconcile by hand.
-->

===8<=== cut below this line, append to ~/CLAUDE.md ===8<===

## Delegation

派工前先讀 `~/.claude/DELEGATION-INDEX.md`——那裡有所有可派後端的清單（script verbs / MCP tools / subagents），依 cost / fit 挑後端。

挑後端原則：
- `asset.ps1 <verb>` 有覆蓋就用（scripted ops，最省；`asset.ps1 -Action describe` 看即時清單）
- MCP tool 有就用（first-class 也省）
- 需要角色框架 + 判斷的稀有場景才動 subagent（built-in Explore / general-purpose / Plan 優先，custom 慎用）
- 一行翻譯、單一 git status、單檔 read 這種**直接自己做**，別派

原則：讓派工成本配得上任務規模。

維護 INDEX / 新增/編輯/合併/退役 verb / 新機器 bootstrap → 讀 [[delegation-maintenance]] SKILL（含入口 script 建立與強化 SOP、cost hierarchy、bootstrap 七步驟、健康檢查）。
