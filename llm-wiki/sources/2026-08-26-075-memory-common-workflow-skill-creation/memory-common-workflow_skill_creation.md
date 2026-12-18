---
name: workflow-skill-creation
description: Pointer — SKILL creation procedure now lives as an actual SKILL, not here
metadata:
  type: feedback
---

The full procedure for creating a SKILL (storage location, flat-naming convention, SKILL.md/CHANGELOG.md template) has been moved to the SKILL system itself: skill `meta-create-skill` (flat name, not a nested path — Claude Code's SKILL scanner only sees `~/.claude/skills/<name>/SKILL.md`, one level deep). See that SKILL for the SOP.

**Why:** On 2026-07-17, reviewed existing memory and determined this content is a triggered, repeatable task procedure — a better fit for SKILL than for memory (which is reserved for always-on behavioral rules). Kept this pointer so future sessions know where to look.
