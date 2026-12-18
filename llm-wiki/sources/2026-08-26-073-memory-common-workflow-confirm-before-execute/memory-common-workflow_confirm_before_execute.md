---
name: workflow-confirm-before-execute
description: User wants a proposed plan before any execution; must wait for explicit go-ahead
metadata: 
  node_type: memory
  type: feedback
  originSessionId: b60f06a8-0648-4699-892e-76dc73a0569e
---

Before executing any request (writing files, running commands, making changes), first present a proposed plan/approach and wait for the user's explicit confirmation to proceed. Pure discussion, explanation, or read-only information retrieval is not restricted by this rule.

**Why:** User explicitly set this as a standing working premise for the collaboration (2026-07-17), independent of any single task.

**How to apply:** Default to plan-then-confirm for any action with side effects (file writes, edits, commands, external calls). Skip the gate only for read-only exploration/explanation. Related: [[workflow_skill_creation]], [[workflow_retrospective_review]].

**Exception (2026-07-17):** CHANGELOG.md entries (for SKILLs, process logs, etc.) are exempt from this gate as long as the edit is purely additive (appending a new entry) — no confirmation needed first. Still confirm before any edit that removes or rewrites existing CHANGELOG content.
