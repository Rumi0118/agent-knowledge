---
name: todo-management
description: Use whenever TODO.md is added to, read, updated, deleted from, or reorganised -- never edit TODO.md directly with Read/Write/Edit. Handles category tags, the staging workflow, and the sync target resolved from MEMORY.
version: v2.10.0
metadata:
  hermes:
    tags: [todo, task-management, git-sync, productivity]
    category: productivity
    related_skills: []
---

# todo-management

## Loading

When this asset is loaded, before doing any work:

1. Read `README.md` to confirm what "done" looks like.
2. If the current task conflicts with the goals stated in `README.md`, stop and clarify with the user before proceeding.

---

## Trigger Rules

Activate this skill when the user's message contains any of the following intents:

- Add / create / new task → **Add**
- Read / list / what's on / show → **Read**
- Update / edit / change / modify → **Update**
- Delete / remove → **Delete**
- Reorganize / sort / clean up / triage → **Reorganize**

If the message is about managing TODOs but does NOT contain a clear action scope keyword, ask for clarification before reading TODO.md.

---

## Sync Target Setup (MEMORY reference)

Before first use, confirm the sync target from MEMORY: `reference_todo_sync_target.md` (scope: common), expected at `~/.claude/projects/<project>/memory/common/reference_todo_sync_target.md`. Do not use Read/Edit/Write on MEMORY directly — follow MEMORY workflow.

MEMORY defines how TODO.md is stored and synced:

| Type | Storage | How to access |
|---|---|---|
| `remote-git` | Remote git repo | Via SKILL/MEMORY link; resolved via asset script |
| `local-folder` | Local filesystem path | Read/Write tool at the path |
| `skill-link` | Delegates to another SKILL | Follow that SKILL's interface |

### First-time setup (when MEMORY has no entry)

**Prerequisite**: user must have a sync target in mind before any TODO is added.

1. **Ask** for the sync target type.
2. Present the three options:
   > **A. Remote git**: confirm host config from SKILL/MEMORY (`[[reference-remote-git-host]]`); confirm remote TODO.md path (e.g. `/home/user/some-repo/TODO.md`).
   > **B. Local folder**: confirm full path to TODO.md.
   > **C. Delegate to another SKILL**: confirm the target SKILL name.
3. Read any existing MEMORY context, then write `reference_todo_sync_target.md`.
4. Resume the original operation.

### MEMORY template

```markdown
---
name: reference-todo-sync-target
description: todo-management SKILL's TODO.md sync target configuration
metadata:
  type: reference
---

## Type

<remote-git | local-folder | skill-link>

## Config

Fill in based on type:

### remote-git
- Host config: [[reference-remote-git-host]]
- Remote path: /home/user/some-repo/TODO.md

### local-folder
- Local path: C:\...\TODO.md

### skill-link
- Target SKILL: [[<name>]]
```

### TODO.md bootstrap

If MEMORY says the file does not exist yet, create it with the minimal skeleton before proceeding:

```markdown
# TODO
```

---

## Staging

Always use the **session scratchpad `todo-staging.md`** (read "Scratchpad Directory" from system context for the full path). Do not share the same staging file across sessions — each session creates its own.

**Never** modify TODO.md directly with Read/Write/Edit tool calls. See [[no-direct-edit-todo-md]].

---

## TODO.md Format

**Rule**: use `[Category]` tags. Only append — never reorder existing entries. Never add extra headings beyond `## [XXX]` category headings. Git history is the audit trail.

### Example

```markdown
# TODO

## [SRM]

- [ ] **[SRM] Fix mesh failover** <sonnet>
  Notes:
  RT2600ac secondary mesh node loses route after reboot.
  Reproduce: disconnect primary, observe reconnection delay.
- [ ] **[SRM] Increase SMB bandwidth** <sonnet>
  Notes:
  Beta firmware SMB throughput improved ~15%.

## [Skill]

- [ ] **[Skill] Add permission-lifecycle audit** <haiku>
  Notes:
  CP-3 acceptance check required.
```

### Format rules

- **Category `[XXX]`**: Claude-generated scope tag. Must match the active session domain — maps to `## [XXX]` headings. Create a new heading only when the domain is genuinely new; otherwise append under an existing one.
- **Summary**: <= 30 characters preferred.
- **Notes key**: always `Notes:` (no colon variants).
- **Notes value**: quoted text or markdown bullets preferred.
- **No nested code blocks**: no ``` fenced code; at most 2 levels of indented markdown bullet.
- **`<model>` marker**: placed after `**[Category] Summary**`:
  | model | when |
  |---|---|
  | `haiku` | Simple list / format check / lookup — no editing |
  | `sonnet` | Actual editing, bug investigation, non-trivial SKILL tasks (**default when in doubt**) |
  | `opus` | Complex planning, multi-SKILL orchestration, tasks > 15 min |

---

## Add Process

1. Read `reference_todo_sync_target.md` to identify the sync target type.
2. Fetch TODO.md into staging (bootstrap skeleton if it does not exist).
3. **Determine scope tag** `[XXX]`:
   - Use `todo-claude-scope-tag` SKILL if available to auto-tag `[Claude]`/`[Human]`.
   - Map the tag to an existing `## [XXX]` heading in staging; create a new heading only for genuinely new domains.
4. **Select model tier** from task complexity (see Format rules above).
5. **Handle attachment path**: if the Notes field references a file/plan, always use an **absolute path**.
   - If synced to a repo: store evidence/draft at the repo path (e.g. `07-plans/xxx.md`).
   - If NOT synced to a repo: write TODO attachment separately:
     - plan → `07-plans/<name>.md`
     - SKILL asset → canonical SKILL path
     - evidence → `07-plans/<slug>/evidence/`
   - Resolve concrete paths via `[[reference-todo-sync-target]]`; never hardcode.
6. Write staging back to TODO.md.
   - Each `## [XXX]` heading must appear only once.
   - An empty heading (no items) must not exist between `# TODO` and the next heading.
7. Push to remote via the asset script (see Remote Operations).
8. Confirm using the pattern in Confirmation Format.

### No-match edge case

If the user's request does not fit any open category, ask for clarification before creating a miscellaneous entry.

---

## Read Process

1. Fetch TODO.md into staging via the asset script (list-open action) or backend `read`.
2. Group items by `[Category]` as a numbered list; mark completed items `[x]`.
   - Use `todo-claude-scope-tag` SKILL if available to label Claude/Human scope.
3. Note any heading with no items.
4. Highlight overdue or urgent items.
5. End with `Total N items pending`.

Example output:

```
## [SRM]
1. [SRM] Fix mesh failover
2. [SRM] Increase SMB bandwidth

## [Skill]
3. [Skill] Add permission-lifecycle audit

Total 3 items pending
```

---

## Update Process

1. Fetch TODO.md into staging.
2. **Identify match count** by keyword/pattern:
   - 0 matches → confirm with user before proceeding.
   - 1 match → proceed directly.
   - **2+ matches → ask user to select**.
3. **Handle PLAN files**: if Notes references a path, follow Add Process step 5 for storage decisions. Use backend `-Action publish` to commit to git history.
4. Write staging back to TODO.md:
   - Each item must be a single `- [ ] **[Category] Summary** <model>` line.
   - Notes indented 2 spaces; no blank lines between `- [ ]` and the next `## ` heading.
   - Update headings `## [XXX]` as needed — existing headings must not be moved.
5. Push to remote. Commit message: `todo: update [Category] <summary>`.
6. Confirm using the pattern in Confirmation Format.

**Delete rule**: never archive removed entries — just delete. See [[feedback-delete-no-archive]].

---

## Delete Process

Single-item operation only:

- Tell user which item will be deleted before proceeding.
- Commit message must include `[Category]`: e.g. `todo: delete [Misc] <summary>`.
- Push via the asset script.
- Confirm using the pattern in Confirmation Format.

---

## Reorganize Process

- **Move / rename**:
  - Read the full scope; confirm at least 2 affected items before acting.
  - Plan the move before touching staging:
    - Items under an **existing** heading: keep ordering; append new items at end.
    - Items with **no heading**: append after `# TODO` — do not create a heading.
    - Items moved between headings: correct indentation; remove old heading if now empty.
    - Track heading migrations to avoid duplicates.
  - **Append only — never prepend or reorder existing items**.
  - Notes must keep 2-space indent.
  - Push via the asset script.
- Confirm using the pattern in Confirmation Format.

---

## Confirmation Format

- `remote-git` / `skill-link`: `<action> TODO [Category] <summary>, <model>, commit: <hash first 7>`
- `local-folder`: omit the commit hash.

`<action>` in the user's language (e.g. Added / Updated / Deleted / Reorganized).

---

## Remote Operations (MEMORY type = `remote-git`)

**Read**: resolve SKILL/MEMORY path; use SSH `cat` to fetch TODO.md into staging.

**Write** (manual fallback — prefer the asset script below):
1. Run `git pull --rebase --autostash` to ensure no conflict before writing. **`--autostash` is required, not optional**: the remote working tree may hold uncommitted changes, and a bare `pull`/`pull --rebase` aborts on a dirty tree. See [[feedback-backend-publish-pull-rebase-dirty-file]].
2. `scp` staging to remote.
3. `ssh` remote: `git add -- <path> && git commit -m 'todo: <description>' && git push`. **Stage the explicit path** — never `git add -A`, which would sweep in unrelated in-flight work.
4. Extract commit hash: `git rev-parse --short HEAD`.

Windows: **always use PowerShell**, not Bash. Bash may fail if SKILL/MEMORY paths contain Windows-style separators.

### Script via `[[reference-asset-storage-path-asset-script]]`

Resolve the asset script from MEMORY `[[reference-asset-storage-path-asset-script]]`. **Never hardcode the script path** — always resolve at runtime. The script operates in-place on the remote TODO.md, saving ~80% token usage compared to Claude fetching TODO.md manually. See [[script-path-via-memory-slug]].

Asset-storage-path SKILL step A slugs:
- `asset-script`: asset script canonical location (local). Default domain target slug: e.g. `todo` → `todo-management-remote`. Check MEMORY `## Domain Defaults` for overrides.

#### Usage example

```powershell
$script = "<path resolved via MEMORY slug [[reference-asset-storage-path-asset-script]]>"

# List categories
& $script -Action todo-list-categories

# Add item (inline body via here-string — avoids extra Write tool call)
& $script -Action todo-add -Category <Category> -Summary "<summary>" `
    -Body @"
<notes body>
"@ -CommitMessage "todo: add [<Category>] <summary>"

# Add item (body from file — backward-compatible fallback)
& $script -Action todo-add -Category <Category> -Summary "<summary>" `
    -BodyFile <path-to-body-file> -CommitMessage "todo: add [<Category>] <summary>"

# Mark complete
& $script -Action todo-complete -Match "<keyword>" -CommitMessage "todo: complete [<Category>] <summary>"

# List open items
& $script -Action todo-list-open
```

**Prefer `-Body` here-string**: avoids an extra Write tool call. `-BodyFile` is the backward-compatible fallback. Use `-Slug <slug>` to override the domain default. `CommitMessage` is mandatory — write without it triggers a dry-run only.

#### Backend error notes (see [[feedback-backend-publish-pull-rebase-dirty-file]], [[backend-errors-no-propagate]])

- Backend throw → script exits non-zero → check `$LASTEXITCODE`, not `-Force`.
- publish fails on dirty file: "SSH step failed (exit 128): pull --rebase" → stash-push-pop workaround.
- Backend errors do not auto-propagate to Claude — check exit code explicitly.

#### Fallback (asset-storage-path resolve fails)

Fall back to 5-step direct backend `read`/`write`/`publish` calls + Read/Edit tool.

### `local-folder` type

**Read**: Read tool at the configured path → load into staging.
**Write**: Write tool to the configured TODO.md path. No commit hash.

### `skill-link` type

Delegate fully to the linked SKILL. Follow that SKILL's interface for reading and writing.

---

## PLAN File Management

EnterPlanMode writes plan files to `~/.claude/plans/*.md`. Do not use EnterPlanMode directly — use MEMORY to route to the repo or local plans folder.

### Storage logic

1. When a plan is created, push to the git backend at `07-plans/<name>.md`.
2. Update the TODO entry to reference the **repo path** (`07-plans/<name>.md`), not the local plans path.
3. Update MEMORY under `07-plans/` to record the plan's purpose. MEMORY is the index.

### Remote-git example

Assuming `<backend>` = git backend script path from `[[reference-sync-tool]]`, target from `[[reference-todo-sync-target]]`:

```powershell
# Write: push local plan to remote
& <backend> -Action write `
    -RemoteHost <host> -Port <port> -SshKey <key> -RemoteRoot <repo> `
    -RemotePath "07-plans/<name>.md" -LocalFile "$env:USERPROFILE\.claude\plans\<name>.md"

# Publish: commit + push
& <backend> -Action publish `
    -RemoteHost <host> -Port <port> -SshKey <key> -RemoteRoot <repo> `
    -Message "plans: add/update <name>"
```

---

## Error Handling

- **Stale read before write**: if write fails because remote has newer content, re-read and retry.
- **Push failure (rebase conflict)**: see [[feedback-backend-publish-pull-rebase-dirty-file]].

---

## Out of Scope

This SKILL does **not** manage:

- Priority markers (`[!!]` / `[!!!]` prefixes)
- Due dates / deadlines
- Subtasks / sub-bullet hierarchy
- Filtering / tag queries beyond `[Category]` (use `todo-claude-scope-tag` SKILL for `[Claude]`/`[Human]`)
- Archived / completed item queries
- **Modification history**: use `git log TODO.md` instead.
- Integration with any external task system (calendar tools, third-party task apps, or in-session task trackers).

---

## Related Skills

Cross-references (capabilities stay in their own SKILL):

- `todo-claude-scope-tag`: `[Claude]` vs `[Human]` scope tagging.

Always use this SKILL to manage TODO.md content — never ad-hoc edits.

---

## KNOWLEDGE INDEX

- [[feedback-delete-no-archive]] — never archive deleted TODO items; git diff is the audit trail
- [[feedback-backend-publish-pull-rebase-dirty-file]] — backend publish fails on dirty file; use stash-push-pop
- [[no-direct-edit-todo-md]] — always use staging, never edit TODO.md directly with tool calls
- [[script-path-via-memory-slug]] — resolve script path from MEMORY slug at runtime; never hardcode
- [[backend-errors-no-propagate]] — backend errors do not propagate to Claude; check $LASTEXITCODE explicitly
- [[todo-domain-default-unregistered]] — "No default slug for domain 'todo'" error; fix: add todo entry to asset-script MEMORY Domain Defaults
- [[backend-agnostic-abstraction-not-yet-in-script-steward]] — retired todo-manager.ps1's `-BackendScript`/`-BackendArgs` pass-through is not in script-steward yet; adding a second backend needs it re-added or a per-domain slug

---

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `README.md` — understand the intended outcome (the goal-form bullet list).
2. Skim the KNOWLEDGE INDEX above; open `KNOWLEDGE.md` for any item that matches the current task.
3. Use the capabilities listed in this SKILL to reach the outcome.
4. Self-review against `README.md`'s goal-form bullets before declaring done.
5. If a new error or caveat surfaces that future runs should avoid, append it to `KNOWLEDGE.md` and update the INDEX.
6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
7. Deliver only when the plan's Contract outcomes are all GREEN (see `CONTRACT.md`). This SKILL does not define its own completion criteria.
