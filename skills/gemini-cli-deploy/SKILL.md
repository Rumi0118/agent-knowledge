---
name: gemini-cli-deploy
description: Deployment reference for @google/gemini-cli — workspace boundary mechanics, tool capabilities, quota limits, and WorkDir usage. Load when configuring, troubleshooting, or evaluating what the Gemini CLI can do on this machine.
version: v1.0.2
---

# gemini-cli-deploy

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

## What this skill covers

Reference for deploying and operating `@google/gemini-cli` as a local tool backend:

- Environment variables that control non-interactive behaviour
- Workspace boundary — what paths Gemini's file tools can and cannot reach
- Tool capability list — which tools execute for real
- Quota and rate-limit parameters for the free tier
- WorkDir pattern — how to shift the workspace root for cross-directory access
- Troubleshooting index when the CLI fails to start or access files

This skill does **NOT** cover installation or API key setup — those are handled by [[install-gemini-cli-with-api-key]].

---

## Environment variables

### GEMINI_CLI_TRUST_WORKSPACE

Must be set to `true` before invoking `gemini` in any non-TTY (automated / piped) context.

```powershell
$env:GEMINI_CLI_TRUST_WORKSPACE = 'true'
```

**Effect**: suppresses the interactive workspace-trust confirmation prompt that the CLI shows on first run in a new directory. Without this, a headless invocation blocks indefinitely waiting for user input.

**Scope**: process-level only. Set it in the wrapper's own process env; it does not persist to the parent shell.

**Where it is set automatically**: `ask-gemini.ps1` sets this before every `gemini -p` call. Callers going through the wrapper do not need to set it themselves.

---

## Workspace boundary

Gemini CLI file tools (`read_file`, `glob`, `grep_search`, `run_shell_command`) are restricted to the **workspace root**, which equals the working directory at the time `gemini` is launched.

**Default workspace root (via `ask-gemini.ps1`)**: the current working directory of the Claude Code session (typically `<COWORK-DIR>` on this machine).

**Allowed paths**:
- Everything under the workspace root (`<root>\**`)
- Gemini's own temp directory (`C:\Users\<user>\.gemini\tmp\<project-name>\`)

**Rejected paths**: any path outside the two trees above. The CLI returns a real `Error executing tool read_file: Path not in workspace` error — it does NOT fabricate a result.

### WorkDir pattern

To shift the workspace root, pass `-WorkDir "<target-parent-dir>"` to `ask-gemini.ps1`. The wrapper calls `Set-Location` to that directory before invoking `gemini`, making it the new workspace root.

```powershell
ask-gemini.ps1 -Prompt "read and summarize requirements.txt" -WorkDir "<project-dir>"
```

**When to use**:
- Target files are outside the default workspace (e.g., outside `<COWORK-DIR>`)
- You need Gemini to search a different repo or directory tree

**Fallback when WorkDir cannot help** (target spans multiple disks, or files are scattered): read the files with Claude's own Read tool and pass the relevant content in the `-Prompt` string.

---

## Tool capabilities

Verified 2026-08-09 — gemini-cli v0.54.4, free-tier API key, `GEMINI_CLI_TRUST_WORKSPACE=true`:

| Tool | Real execution? | Notes |
|---|---|---|
| `read_file` | **Yes** | Restricted to workspace root; real path-validation error when outside |
| `glob` | **Yes** | File-pattern search within workspace |
| `grep_search` | **Yes** | Content search within workspace; falls back to GrepTool when ripgrep unavailable |
| `run_shell_command` | **Yes** | Spawns `powershell.exe -NoProfile -Command`; accepts `.ps1` paths |
| `google_web_search` | **Yes** | Native web search; no extra flag needed |

**Key finding**: none of these tools are silently fabricated. If the CLI cannot access a path, it returns a real error with a specific message — never a hallucinated result.

---

## Quota and rate limits (free tier)

| Limit | Observed value | Unit |
|---|---|---|
| Requests per minute (RPM) | ~5–20 | per model, varies |
| Daily request quota | ~1 000 | per API key |
| Input token quota | 250 000 | per minute |

Values observed 2026-08-09 with `gemini-3.5-flash`; Google may change them without notice. When quota is exceeded the CLI returns HTTP 429 with `TerminalQuotaError` after exhausting retries. `ask-gemini.ps1` does not throttle or retry — callers receive the upstream exit code and stderr as-is.

---

## KNOWLEDGE INDEX

- `gemini-not-on-path` — gemini command not found; steps to recover
- `workspace-access-denied` — Path not in workspace error; WorkDir pattern
- `quota-exceeded` — 429 from free tier; what to check
- `trust-prompt-blocks` — non-TTY invocation stalls on workspace-trust prompt

---

## Related assets

- [[install-gemini-cli-with-api-key]] — installation and API key setup (authoritative)
- [[ask-gemini]] — `gemini -p` wrapper; reads this skill for deployment context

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
