---
name: workflow-skill-execution-discipline
description: "When executing under an existing SKILL, follow its SOP directly instead of re-deriving the approach; only deviate when the SOP doesn't cover the case, and always flag deviations visibly"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: b60f06a8-0648-4699-892e-76dc73a0569e
---

When a task falls within an existing SKILL's scope, follow that SKILL's SOP as the authoritative procedure. Do not silently re-derive or "think from scratch" a different approach — that causes drift outside the SKILL's boundary, wastes tokens, and risks reintroducing mistakes the SKILL was written to prevent.

Exception: if the SOP genuinely doesn't cover the specific situation encountered, it's fine to use judgment — but the deviation must be surfaced explicitly to the user ("this goes beyond what the SKILL covers, here's what I did and why"), never silent. A recurring deviation is a signal the SKILL itself needs updating (new SOP step + CHANGELOG entry, see [[workflow_skill_creation]]).

**Why:** User flagged on 2026-07-17 that past experience (via their company account) showed the assistant tends to "keep thinking" after reading SKILL content and drift outside the SKILL's defined process. The explicit goal of SKILLs is to cut token consumption and speed up execution — that only works if the SOP is actually followed rather than re-derived each time.

**How to apply:** Before improvising on a task that has a matching SKILL, check the SKILL's SOP first and follow it literally. Reserve open-ended reasoning for: (a) situations the SOP doesn't address, or (b) the periodic retrospective review in [[workflow_retrospective_review]], which is the sanctioned place for "step outside and reconsider" — not mid-execution of a defined SOP.

**Scope confirmed (2026-07-17):** this constraint only applies when an applicable SKILL exists and covers the task. For tasks with no matching SKILL, normal open-ended reasoning is expected and fine — there's nothing to drift away from.
