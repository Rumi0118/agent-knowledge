---
name: delegation-enhance
description: '派工與工作流程的檢討層：完成一段工作後（或使用者明確要求時），對這次的執行做一次 audit——找出重複派工、cost mismatch、可自動化的動作、值得沉澱的知識、既有資產可以改善的地方、以及結果與預期的落差。只做「問題 → 原因 → 建議怎麼改」三段輸出，不動手改。實作動作交棒給 delegation-maintenance。僅在使用者明確要求開啟（例如說「檢討這次派工」「delegation review」「跑 enhance」「有沒有可以改善的」）時載入，不自動觸發。'
license: MIT
version: v1.0.1
metadata:
  hermes:
    tags:
      - Delegation
      - Review
      - Audit
      - Continuous Improvement
      - Recommendation
    category: productivity
    related_skills: [workflow-orchestrator, delegation-maintenance, asset-set]
---

# delegation-enhance

The review pass. Not a workflow, not an implementation SKILL — an audit lens.

Given a segment of work that just finished (a single task, a session, a series of dispatches), look at *how it went* and surface what should change to make the next round cheaper or better. Produce recommendations. **Do not implement them.**

---

## Loading

When this asset is loaded, before doing any work:

1. Skim the KNOWLEDGE INDEX above; open `KNOWLEDGE.md` for any item that matches
   the current task.
2. Use the capabilities listed in this SKILL to reach the outcome.
3. If a new error or caveat surfaces that future runs should avoid, append it
   to `KNOWLEDGE.md` and update the INDEX.
4. **Completion criteria are not defined here.** See `CONTRACT.md` at the repo
   root for the three completion rules. This SKILL's former `PURPOSE.md` /
   `CHECKLIST.md` acceptance criteria were removed in P3 and are preserved
   verbatim in `skills/_registry/extracted-obligations.md`.

---

## Trigger

Load this SKILL only when one of these holds:

- The user explicitly says: 「檢討這次派工」 / 「delegation review」 / 「跑 enhance」 / 「有沒有可以改善的」 / 「retrospective」 / 「事後檢討」
- The user, via work-mode or manually, sequences this SKILL after a segment of executed work
- A downstream SKILL (`delegation-maintenance`, `workflow-orchestrator`, work-mode) explicitly hands off "please audit and recommend"

**Do NOT auto-load** after every task. This is an on-demand review lens, not a lifecycle step. The user controls when it runs.

---

## Scope

**In scope**

- Look at what was done in the target segment
- Compare against the delegation surface (`asset.ps1` verbs, MCP tools, subagents in `~/.claude/DELEGATION-INDEX.md`) and existing assets (SKILLs, scripts, SOPs)
- Produce recommendations in the fixed output format below

**Out of scope**

- Modifying `asset.ps1` — that's `[[delegation-maintenance]]` §4.1
- Modifying `DELEGATION-INDEX.md` — that's `[[delegation-maintenance]]` §4.2
- Creating / editing / merging / retiring SKILLs — that's `[[asset-set]]` + `[[delegation-maintenance]]`
- Deciding execution plans / dispatch backends for *new* work — that's `[[workflow-orchestrator]]`
- Executing the recommendations themselves

If a recommendation is trivial and the user asks "just fix it", still route through the implementing SKILL — don't fix in-place from this seat.

---

## Six Review Dimensions

Walk these six lenses over the target segment. Each dimension either yields findings or is skipped explicitly.

### 1. Repeated delegation shape

Did the same delegation shape (same backend, similar prompt, similar output shape) recur ≥ 2 times? If yes: candidate for a new `asset.ps1 <verb>` or a script.

### 2. Cost mismatch

- **Over-delegation**: a subagent was booted for a task main-Opus could have done directly; an MCP tool was called when a one-liner would do.
- **Under-delegation**: main-Opus did work that a verb / MCP / subagent would have done cheaper or safer.

Reference `[[delegation-maintenance]]` §1 for the cost hierarchy.

### 3. Automation opportunity

Repeated manual step, repeated shell command sequence, repeated file-editing pattern that a script / template / hook could absorb. Distinguish from Dimension 1: this covers non-delegation repetition (edits, checks, file movements) too.

### 4. Reusable knowledge

Did this task surface a **non-obvious** insight, a specific error mode, a workaround, or a decision rationale that future runs would benefit from? Candidate targets: a MEMORY note, a SKILL's `KNOWLEDGE.md` entry, or a small SOP.

Filter: if a future reader could derive it from the code / git history, do NOT recommend saving.

### 5. Existing asset improvement

Was an existing verb / SKILL / SOP *almost* the right tool but missing a corner? Recommend an extension / merge / retire. Distinguish from Dimension 3: this dimension is about existing assets; Dimension 3 is about brand-new automation.

### 6. Result vs expectation gap

Was there a mismatch between what was expected from a dispatch and what came back? Possible causes: wrong backend, prompt shape, task not delegation-shaped, missing context. Feeds future backend-picking.

---

## Output Format

Every finding produced by this SKILL follows exactly this shape:

```
### <one-line finding title>

**Dimension**: <1-6 above>

**問題**：
<what happened, concrete evidence — quote the shape or list the occurrences>

**原因**：
<why it happened — root cause, not symptom>

**建議怎麼改**：
<the concrete change, pointing at the responsible SKILL / verb / script>
→ Implement via: `[[delegation-maintenance]]` §4.x  |  `[[asset-set]]`  |  `[[<other>]]`
```

If nothing surfaces in a dimension, say so in one line ("Dimension 3: no repeated manual patterns detected this segment") rather than skipping silently — the reader should see all six lenses were tried.

Order findings by (cost-of-fix ascending, value-of-fix descending). Merge duplicate findings that span dimensions into a single entry that names all relevant dimensions.

---

## What This SKILL Does NOT Do

- **Does not modify** `asset.ps1`, `DELEGATION-INDEX.md`, any SKILL body, or any script. Every "how to change" points at the implementing SKILL.
- **Does not decide** execution plans for new work — that stays in `[[workflow-orchestrator]]`.
- **Does not auto-trigger** — the user or work-mode invokes it. No lifecycle hook, no wrap-up auto-call.
- **Does not enforce** its recommendations — the user chooses which to implement.

---

## KNOWLEDGE INDEX

- (none yet — this is v1.0.0; entries will accrue as caveats surface in real use)

Full entries live in `KNOWLEDGE.md`.

---

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `README.md` — understand the intended outcome.
2. Check the personal LLM wiki for any prior caveat matching the current task.
3. Use the capabilities listed in this SKILL to reach the outcome.
4. Self-review against `README.md`'s goal-form bullets before declaring done.
5. If a new error or caveat surfaces that future runs should avoid, record it via `/wiki-save` to the personal LLM wiki instead of an asset-local file.
6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
7. Deliver only when the goal bullets are satisfied.
