---
name: feedback-work-script-convention
description: "Standalone scripts/apps Claude builds on this machine go under <WORK-SCRIPT>\\<ProjectName>\\, one subfolder per project"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: f9b11d3f-83c3-4dd6-a538-eb9fdd03e1fc
---

Any standalone deliverable Claude builds (a script, a small app, a tool — anything meant to persist and be reused, not throwaway scratchpad debugging) lives at `<WORK-SCRIPT>\<ProjectName>\` on this machine, with each project in its own subfolder to keep multiple projects' outputs from mixing together.

**Why:** User requested this (2026-07-18) after the commute weather app was first built directly under `<USER-HOME>\CommuteWeatherApp\` — wanted a single consistent root with per-project separation instead of scattering standalone deliverables across the user profile.

**How to apply:**
- New standalone project → create `<WORK-SCRIPT>\<ProjectName>\` and put everything there (its own config, scripts, icons, shortcuts point here)
- Existing project found elsewhere → move it under `work-script\<ProjectName>\` when asked, and update every reference to the old path: desktop shortcuts (TargetPath/Arguments/WorkingDirectory/IconLocation), any settings.local.json permission rules, and the project's own memory file's location note
- Don't put ephemeral scratchpad/debug scripts here — those stay in the session scratchpad. This directory is for things meant to keep existing after the session ends.
- Pairs with [[feedback_auto_allow_own_creations]]: when creating a new project subfolder here, add its Edit/Write/Bash permission rules to `settings.local.json` right away (a broad `work-script` wildcard already covers this root, so per-project rules usually aren't needed unless something falls outside typical Edit/Write/Bash patterns).

**2026-07-21 補充 — `scripts/` / `hooks/` 子分類**：`work-script/` 底下有一個特定子集——「解決 auto-allow 摩擦」這類固化工具（memory-manager、skill-manager、workflow-backup-git 等 script，跟 permission-lifecycle-hook、workflow-backup-sync-hook 等 SessionStart/Stop hook）——額外分成 `work-script\scripts\<name>\`（Claude 主動呼叫）跟 `work-script\hooks\<name>\`（harness 被動觸發）兩層子目錄，本機執行路徑跟 workflow-backup 備份副本結構一致。**這個二層分類只適用這個特定工具集**，不是這條 convention 本身的通則——一般標準獨立專案（例如 CommuteWeatherApp、stock-query）仍然直接放 `work-script\<ProjectName>\`，不用比照塞進 scripts/hooks。完整清單見 `workflow-backup/skills/meta-crystallize-workflow/SKILL.md` § 應用清單，或 `work-script/README.md`。
