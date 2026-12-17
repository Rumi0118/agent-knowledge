---
name: start-mission
description: 'Session 起點：`/start-mission` 命令或啟動語 `start mission` / `開始任務` 觸發時載入。只做「開頭初始化」——載入 `delegation-planning`、探查 permission-lifecycle 稽核狀態、輸出入口回報。開完即退場，中段執行走 `delegation-planning`，收尾走 `/close`。'
license: MIT
version: v1.0.1
metadata:
  hermes:
    tags:
      - Workflow
      - Mode
      - Bootstrap
    category: productivity
    related_skills: [delegation-planning, qa-execution-mode, permission-lifecycle]
---

# start-mission

This SKILL is the **opening kick-off**, not a persistent orchestrator.

It answers exactly two questions:
1. What loads at task start?
2. What entry report gets shown so the user knows the mission is armed?

Once the entry report is emitted, this SKILL is done. Mid-session behavior is owned by `[[delegation-planning]]`; wrap-up by the `/close` command.

**No downstream skill's details live here.** To learn how `delegation-planning` structures work, read that SKILL. Duplicating any rule here creates a second source of truth that goes silently stale.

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

This block runs at load time — it is the self-check that binds every session to Purpose and Checklist before any action is taken.

---

## 1. Activation triggers

The following, and only the following, trigger this SKILL:

| Trigger | Form | Auto-injected by hook? |
|---|---|---|
| Slash command | `/start-mission` | ✓ |
| Natural phrase (en) | `start mission` | ✓ |
| Natural phrase (zh) | `開始任務` | ✗ (SKILL auto-loads via description match; hook detection is English-only per [[english-only-hook-scripts]]) |

Legacy phrases (`啟用工作模式` / `work mode` / `開工` / `/start`) are **no longer supported**. They are neither routed to this SKILL nor to any successor.

There is no off toggle. Once the mission opens, `[[delegation-planning]]` is the middle-of-session persistent rule set; the session ends → both SKILLs unload naturally. Use `/close` at wrap-up.

---

## 2. Activation procedure

When a trigger fires, do these three things **in order** before responding to the user's actual request this turn.

**① Load the middle-of-session skill**

```
Skill(skill="delegation-planning")
```

If not in the available skill list, mark it `✗ not installed` in the entry report and continue — do not abort.

**② Read permission-lifecycle audit state**

Consult the local MEMORY reference `[[reference-permission-lifecycle-install]]` to obtain the local install path for the permission-lifecycle hook, then read `pending-audit.json` at that path. If `delta >= threshold`, the state is "pending audits present"; otherwise "none". If the file or the MEMORY reference cannot be resolved, the state is "unreadable" — continue, do not abort.

If the SessionStart / UserPromptSubmit hook already injected the audit status into the entry text, use that value directly — do not re-Read.

**③ Emit the entry report (four lines, zh-TW)**

Use the template in KNOWLEDGE [[entry-report-format-zh]] verbatim, filling the three variable slots (delegation-planning status, audit state, closing hint). After the report, proceed directly to handle the user's actual request this turn — do not stop to await confirmation.

---

## 3. Boundary

This SKILL does:
- Detect activation triggers
- Load `[[delegation-planning]]`
- Probe / report permission-lifecycle audit state
- Emit the entry report

This SKILL does not:
- Persist a mid-session routing table (no `hooks.UserPromptSubmit` per-turn injection)
- Route domain questions to `[[delegation-enhance]]` / `[[delegation-maintenance]]` (that is the `/close` command's job at wrap-up)
- Toggle off mid-session (session lifetime is the SKILL's lifetime)
- Duplicate any downstream SKILL's rules
- Perform Stop-hook violation checks
- Support the Cowork surface (hook / settings.json / PowerShell do not exist in Claude Desktop) — see [[cli-only-no-cowork]]

---

## KNOWLEDGE INDEX

- [[renamed-from-work-mode]] — provenance: shrunk-down successor to work-mode v2.4.0, opening phase only
- [[legacy-phrases-retired]] — old activation phrases are permanently deprecated
- [[no-persistent-injection]] — the per-turn UserPromptSubmit routing-table injection is deliberately removed
- [[english-only-hook-scripts]] — hook `.ps1` files contain no CJK; zh activation phrase relies on SKILL description matching
- [[entry-report-format-zh]] — zh-TW template for the four-line entry report emitted by §2③
- [[cli-only-no-cowork]] — only works on the Claude Code CLI surface
- [[hook-optional-for-opening]] — hook accelerates opening but SKILL still works without it
- [[cjk-stdin-encoding-gotcha]] — testing hooks with CJK on stdin hits PowerShell 5.1 CP950 encoding traps
- [[per-machine-adaptation]] — paths and downstream SKILL presence to reconcile when porting to a new machine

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
