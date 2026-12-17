---
name: claude-backup
description: Backup mechanism for the workflow-backup repo on this home machine (<CLAUDECODE-ROOT>) — daily push/pull to GitHub and NAS dual remotes, initial setup, the NAS locking mechanism, the backup repo's folder classification convention, and the standard SKILL archival procedure. Use when adding/maintaining/rebuilding this machine's backup setup, when a day-to-day change needs push/pull, or when retiring/archiving an old SKILL.
version: v1.2.1
metadata:
  owner: <HOME-MACHINE>
  status: active
  related: [meta-create-skill]
---

# claude-backup: this machine's backup mechanism (GitHub + NAS)

This SKILL describes only **this home machine's actual current setup** — it carries no modes or conditional branches for other machines. Its content replaces and deletes the original three skills: `ops-dual-remote-git-backup`, `ops-add-secondary-machine`, `ops-restore-on-new-machine`.

## Loading

After loading this SKILL, before doing anything:

1. **Completion criteria are not defined here.** See `CONTRACT.md` at the repo root for the three completion rules. This SKILL's former `PURPOSE.md` acceptance criteria were removed in P3 and are preserved verbatim in `skills/_registry/extracted-obligations.md`.
2. If the current task falls outside this SKILL's stated scope below, stop and confirm with the user before acting.

## Scope / trigger conditions

- The `workflow-backup` repo on this machine has changes (skill/knowledge/process-log, etc.) that need push/pull
- This machine's backup setup (Junction, SSH key, NAS remote) is broken and needs rebuilding
- You want to know "which folder in the backup repo does this file belong in"
- Retiring a SKILL, or compressing a SKILL's `archive/` subfolder

## Current state of this machine

- **Repo itself**: `<LEGACY-BACKUP-REPO>` (a standalone git repo, not a `git init` over the whole `~/.claude`)
- **How it works: NTFS Junction resident clone** — these directories under `~/.claude` are Junctions pointing directly at the corresponding folder inside the repo; a `git pull` takes effect immediately, no manual copying needed:
  | Local path | Junction points to |
  |---|---|
  | `~/.claude/skills` | `<LEGACY-BACKUP-REPO>\skills` |
  | `~/.claude/process-logs` | `<LEGACY-BACKUP-REPO>\process-logs` |
  | `~/.claude/knowledge` | `<LEGACY-BACKUP-REPO>\knowledge` |
  | `~/.claude/agents` | `<LEGACY-BACKUP-REPO>\agents` |

  **Note**: `~/.claude/commands` is **not** a Junction — it is its own standalone real folder and does not auto-sync with the `commands/` content inside the repo. Its current contents (`force-workflow-build.md`, `stock.md`, `close.md`, `permissions-*.md`, `asset-governance.md`, `update-from-NAS.md`) are not mirrored into the repo backup — still a known, accepted state.

  **`~/.claude/agents` became a Junction on 2026-08-13** (previously a standalone unbacked folder). Trigger: `stock-query-runner.md` had just been given the dual-AI (ChatGPT + Gemini) outlook workflow and existed only on this machine. Junction was chosen over copying a single file into the repo because the copy-based approach demonstrably drifts — `settings/DELEGATION-INDEX.md` is copy-based and was found that same day to be missing an entire batch of `memory-*` verb rows. The pre-Junction original was moved to `~/.claude/agents_pre_junction_20260813` as a rollback point rather than deleted; it can be removed once the Junction has proven stable.
- **Git remotes** (check with `git -C <LEGACY-BACKUP-REPO> remote -v`):
  | remote | purpose | location |
  |---|---|---|
  | `origin` | GitHub | `git@github.com:<GITHUB-ACCOUNT>/claude-code-work.git` |
  | `nas` | internal NAS bare repo | `<NAS-WORK-SHARE>/claude-workflow-backup.git` |
- **SSH key**: `~/.ssh/id_ed25519_claude_backup` (no passphrase, so push can be fully automatic); `~/.ssh/config` already points it at `github.com`.

## Repo folder classification convention

| Folder | What goes here |
|---|---|
| `skills/` | Skill format (flat naming `<category>-<name>/SKILL.md`, see `meta-create-skill`) |
| ~~`memory/`~~ | **Retired 2026-08-27.** The memory folder was decommissioned; content lives in `llm-wiki/` (knowledge) and `archive/memory/memory-20260827.zip` (verbatim originals). Behavioral rules that used to auto-load from here have no replacement enforcement mechanism yet. |
| `knowledge/` | Knowledge-kind assets (since `asset-set` v0.4.0) — declared via PURPOSE frontmatter `kind: knowledge`, containing the CONTENT.md body. Asset directories are flat by asset name, e.g. `knowledge/reference-cwa-opendata-api/` |
| `process-logs/` | Work logs for personal projects |
| `settings/` | `global-permissions-allowlist.json` (a standalone backup of the `permissions.allow` list; the full `settings.json` is not stored here because it contains machine-specific paths) |
| `plugins/` | Plugin packages for Cowork/Claude app (`.claude-plugin/plugin.json` + `SKILL.md` source + the packaged `.zip`) |
| `commands/` | Slash command definitions (`.md`); **not Junctioned on this machine yet — needs manual sync to reach `~/.claude/commands`** |
| `agents/` | Custom subagent definitions (`.md` with `name`/`description`/`tools` frontmatter); Junctioned since 2026-08-13, so edits here take effect immediately and are backed up automatically — no manual sync step |
| `work-script/` | Backups of crystallized tool scripts; this SKILL's auto-backup trigger scope now includes edits under this folder — see Chapter 1's trigger-timing note; the folder-placement convention itself is in `feedback_work_script_convention` |

---

## Chapter 1: Backing up to GitHub

### Day-to-day push/pull flow

Use the crystallized script `workflow-backup-git.ps1` (do not type raw git commands by hand anymore):
```bash
powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\scripts\workflow-backup-git\workflow-backup-git.ps1" -Action commit-push -Files "TODO.md,skills\claude-backup\SKILL.md" -MessageFile "<path to staging message file>"
```
Built into the flow: `status → add (either -Files for a precise list or -AllFiles as an explicit opt-in — exactly one is required) → commit -F → pull --rebase → push origin → push nas (if the lock is free)`. Always pass the commit message via `-MessageFile` through a temp file (safe for CJK/multi-line text); prefer `-Files` (only add files actually touched this round); reserve `-AllFiles` for large-scale restructuring only. **`-SessionId` does not need to be passed manually** — since v2.0.3 the script auto-reads `$env:CLAUDE_CODE_SESSION_ID` (an environment variable the Claude Code harness itself sets); you only need to supply it yourself when running the script manually outside Claude Code. Full parameters and examples are in `work-script/scripts/workflow-backup-git/README.md`.

**When to trigger (do it directly, no need to ask)**: after finishing a meaningful change — adding/editing a SKILL, knowledge asset, TODO.md, process log, or a crystallized script asset under `work-script/` — call this script to commit+push directly. Do not ask "should I push this for you?" first — this is a background backup action to your own GitHub/NAS, not an external publish that needs user approval. Just tell the user afterward what got synced (transparent, not silent). Still never done automatically: destructive operations like `push --force`, `reset --hard`, `clean -f`, `branch -D` — these have never been in scope for this SKILL and must never be run, at any time. The script prints post-commit judgment reminders every run (about knowledge/process logs/TODO) — Claude still has to make that judgment call itself; "it's automated now" is not a reason to skip it.

### Initial setup SOP (only needed when Junction + SSH key are broken and need rebuilding)

1. Create the standalone git repo folder `<LEGACY-BACKUP-REPO>\`, with `skills/`, `process-logs/`, `knowledge/`, etc. as subfolders underneath. **Do not** `git init` the whole `~/.claude` folder.
2. Use an NTFS Junction to link `~/.claude/skills`, `~/.claude/process-logs`, `~/.claude/knowledge` to their corresponding subfolders inside the repo:
   ```powershell
   New-Item -ItemType Junction -Path "<real local path>" -Target "<path inside repo>"
   ```
3. **SSH key**:
   ```bash
   ssh-keygen -t ed25519 -C "home-claude-workflow-backup" -f ~/.ssh/id_ed25519_claude_backup -N ""
   ```
   Paste the public key into GitHub → Settings → SSH and GPG keys (the user does this step themselves; Claude never handles the private key).
4. Add to `~/.ssh/config`:
   ```
   Host github.com
       HostName github.com
       User git
       IdentityFile ~/.ssh/id_ed25519_claude_backup
       IdentitiesOnly yes
   ```
5. Add the remote: `git -C "<LEGACY-BACKUP-REPO>" remote add origin git@github.com:<GITHUB-ACCOUNT>/claude-code-work.git`
6. **Set the repo-local git identity** (no `--global` — this only affects this backup repo):
   ```bash
   git -C "<LEGACY-BACKUP-REPO>" config user.name "<HOME-MACHINE>"
   git -C "<LEGACY-BACKUP-REPO>" config user.email "<user's email>"
   ```
   Skipping this makes the first commit fail outright with `Author identity unknown`.
7. Verify: `ssh -T git@github.com` (seeing "Hi `<account>`!" means success; exit code 1 is normal) + `git push origin main`.
8. Add the common commands to `permissions.allow` in `~/.claude/settings.json` (`status`, `add -A`, `commit -m *`, `push origin main`, `log*`, `diff*`, `fetch*`, `pull*`; **do not** add `push --force`, `reset --hard`, `clean -f`, `branch -D`), and keep a copy in sync at `settings/global-permissions-allowlist.json`.

### Sync mechanism (Claude decides actively; no reminder hook)

As of 2026-07-29, `workflow-backup-sync-hook` (the two reminder hooks on SessionStart + Stop that checked for uncommitted/unpushed changes) has been fully removed at the user's request (the settings.json registration, the local script, and the repo backup copy have all been deleted). The **only** mechanism now is Claude judging on its own after a meaningful change and actively calling `workflow-backup-git.ps1 commit-push` — there is no longer a hook nudging from the side:

- **What's still forbidden is a mechanical hook committing+pushing without Claude's judgment** (the 2026-07-18 style PostToolUse automation: `git add -A` accidentally bundled in another concurrent session's half-finished work on the same machine, and it completely bypassed the NAS `.push-owner` lock — these two problems are why it was reverted at the time). **This does not forbid "Claude judging first, then actively calling the crystallized script"** — since 2026-07-24, `workflow-backup-git.ps1` has solved both problems (`-Files`/`-AllFiles` let Claude explicitly decide the add scope; the `.push-owner` lock protocol is fully implemented; the `status` action can check lock state ahead of time).
- When running it: personally check what changed, decide the `-Files` list (or `-AllFiles` only for the rare large-scale restructuring case), write a meaningful commit message (not `auto-sync: <filename>`), and just do it without asking first — report the result afterward.
- Consequence of having no reminder hook: it fully depends on Claude remembering to do it when it should; if it's forgotten, there is no systematic fallback — this is a tradeoff the user explicitly accepted on 2026-07-29.

---

## Chapter 2: Backing up to NAS

### Current state

The `nas` remote is set up: `<NAS-WORK-SHARE>/claude-workflow-backup.git` (a bare repo on the NAS, accessed via the SMB-mounted `Z:` drive, **SSH is not enabled**).

### Day-to-day push flow (including cross-session/cross-machine locking)

Day to day, just use Chapter 1's `workflow-backup-git.ps1` (it already has this chapter's locking flow built in, plus `-Action status` to check the lock state ahead of time) — what follows is the protocol detail, useful for understanding it or for manual operation if the script breaks.

The user often has several conversation sessions open at once, all reading/writing the same skills/process-logs/knowledge through the same NAS. To avoid simultaneous-push conflicts, **only one session may own the NAS push at a time**, coordinated via a lock file:

1. **Lock file: `<NAS-WORK-SHARE>\.push-owner`** (lives on the NAS mount path, not a local path, and **never goes into git**). Content: `{"session_id": "<this conversation's session id>", "machine": "<hostname>", "claimed_at": "<ISO timestamp>"}`.
2. Before pushing to nas, read this file first:
   - Missing, or `claimed_at` is more than 10 minutes old (expired) → treat as free, safe to claim
   - Present and within 10 minutes, `session_id` is not yours → treat as held, **skip the nas push this time** (GitHub still gets pushed as normal), and tell the user "another session currently owns the NAS push, skipping this round"
3. When free, write your own `session_id` + `machine` (`$env:COMPUTERNAME`) + the current time to claim the lock, then `git fetch nas` → if the remote is ahead of local, `pull` first → `git push nas main`.
4. After the push completes, clear or delete `<NAS-WORK-SHARE>\.push-owner` to release the lock.
5. **`session_id` needs no manual handling**: since v2.0.3, `workflow-backup-git.ps1`'s `-SessionId` parameter defaults to reading `$env:CLAUDE_CODE_SESSION_ID` (an env var the Claude Code harness sets, matching the scratchpad-path GUID for this conversation) — just omit the parameter when calling it; Claude no longer needs to work it out from the scratchpad path and pass it manually. It's only needed when running the script manually outside Claude Code. The older same-machine multi-conversation coordination protocol (`feedback_here_local_protocol` / `HERE_LOCAL.md`) was retired on 2026-07-24.

> **⚠ The block below is an ILLUSTRATION of what the script does internally — do NOT run these commands yourself.**
> Running them by hand skips the `.push-owner` lock (steps 1–2 and 5 above), which is the entire point of this protocol.
> Always go through `workflow-backup-git.ps1` (`-Action commit-push`, or `-Action push` when the commit already exists).
> This actually happened on 2026-08-30: a session hand-rolled `git push nas main` and bypassed the lock. No damage that time (fast-forward, no concurrent push), but the protocol was silently void.

```powershell
# Full flow, ILLUSTRATION ONLY -- the script does this for you, do not run by hand
git -C "<LEGACY-BACKUP-REPO>" fetch nas
git -C "<LEGACY-BACKUP-REPO>" pull nas main --rebase --autostash   # if nas is ahead
git -C "<LEGACY-BACKUP-REPO>" push nas main
```

**When the `nas` remote is unreachable** (NAS is off, or the network can't reach it): a failed `push nas` is expected — **do not let the whole flow get stuck**. GitHub has already been pushed, so treat this sync as complete; tell the user "couldn't reach NAS this time, skipped it, GitHub is synced" and don't keep retrying until it hangs.

### Initial setup SOP (only needed when the NAS remote is broken and needs rebuilding)

1. Mount the NAS shared folder to a drive letter, set to persistent:
   ```powershell
   New-SmbMapping -LocalPath "Z:" -RemotePath "\\<NAS-IP>\<share>" -Persistent $true
   ```
   (Credentials are entered by the user themselves, or via an existing authenticated session — Claude never handles the password.)
2. At that path, create the repo with `git init --bare "<NAS-WORK-SHARE>/claude-workflow-backup.git"`.
3. A network drive needs extra trust configuration or git will block it:
   ```bash
   git config --global --add safe.directory "<NAS-WORK-SHARE>/claude-workflow-backup.git"
   ```
4. Add the remote: `git -C "<LEGACY-BACKUP-REPO>" remote add nas "<NAS-WORK-SHARE>/claude-workflow-backup.git"`
5. Verify: `git push nas main`.

---

## Chapter 3: SKILL archival flow (archive/ → zip → git history)

The standard procedure for retiring an entire SKILL, or compressing a SKILL's `archive/` subfolder — preserve the content in git history, and clear it off local disk.

### When to trigger

- Retiring an entire SKILL (the whole folder is no longer used)
- A SKILL's `archive/` subfolder has accumulated too many versions, creating scan noise for Claude

### Steps

**Step 1 — package into a zip**

```powershell
# Retiring an entire SKILL
$src = "<LEGACY-BACKUP-REPO>\skills\<name>"
$dst = "<LEGACY-BACKUP-REPO>\archive\skills\<name>-<YYYY-MM-DD>.zip"

# Compressing only the archive/ subfolder (keep the SKILL body)
$src = "<LEGACY-BACKUP-REPO>\skills\<name>\archive"
$dst = "<LEGACY-BACKUP-REPO>\archive\skills\<name>-archive-<YYYY-MM-DD>.zip"

Compress-Archive -Path $src -DestinationPath $dst -Force
```

If retiring the whole SKILL, delete the local SKILL folder once the zip is done:
```powershell
Remove-Item -Recurse -Force "<LEGACY-BACKUP-REPO>\skills\<name>"
```

**Step 2 — commit + push (the zip goes into git)**

```bash
powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\scripts\workflow-backup-git\workflow-backup-git.ps1" \
  -Action commit-push -AllFiles -MessageFile <path to commit-msg temp file>
```

`-AllFiles` is required here, because adding the zip + deleting the SKILL folder is one batch change. Note the **commit hash** from this step (printed on the last line of the script output) — that is the entry point for restoring it later.

**Step 3 — remove the zip from local git, push again**

```bash
git -C "<LEGACY-BACKUP-REPO>" rm -r archive/skills/
git -C "<LEGACY-BACKUP-REPO>" commit -m "archive: remove local zip (already backed up at <Step2-hash>, retrievable from git history)"
git -C "<LEGACY-BACKUP-REPO>" push origin main
git -C "<LEGACY-BACKUP-REPO>" push nas main
```

### Final state

- **Step 2's commit hash** contains the full zip (both GitHub and NAS)
- **Local disk**: the `archive/` folder is emptied, taking up no space
- **To restore**: `git -C "<LEGACY-BACKUP-REPO>" checkout <Step2-hash> -- archive/skills/`

### Design rationale

git history was chosen over GitHub Releases — no extra API or token needed, pure git operations, verifiable offline. The SKILL is preserved permanently in git history, unaffected by GitHub Release retention policy.

---

## Boundaries and prohibitions

- Never enter the user's GitHub or NAS password, and never paste a token into the conversation.
- SSH private key content must never be displayed or read out — only the public key may be shown.
- Never enable SSH on the NAS side — always use SMB.
- Never `git init` the entire `~/.claude` folder.
- Never Junction or copy the entire `~/.claude/settings.json` into the backup repo, and never commit files containing credentials/internal IPs — only extract the backup-related rules from `permissions.allow` into the standalone `settings/global-permissions-allowlist.json`.
- Never add `push --force`, `reset --hard`, `clean -f`, `branch -D` to `permissions.allow`.
- **Never skip the `.push-owner` lock check to push nas directly**, even if it seems unlikely to collide. If the lock is found held by someone else, skip the nas push this round rather than force it.
- `.push-owner` always lives on the NAS mount path — never move it back into the local repo folder, and it must never go into git.
- When the `nas` remote is unreachable, never let the whole flow get stuck — treat it as done once GitHub is pushed, and just tell the user.
- Never use a mechanical hook (PostToolUse, without Claude's judgment) to commit+push directly — the 2026-07-18 lesson still stands: a script/hook should not decide for itself "whether to act this time, or what scope to add." But Claude judging first and then actively calling `workflow-backup-git.ps1 commit-push` (with an explicit `-Files` list) does not violate this — that has been the default behavior since 2026-07-24; there is no need to ask "should I push this for you?" first — just do it and report the result afterward, see Chapter 1's "day-to-day push/pull flow" trigger-timing note for details.
- Account creation, NAS shared-folder setup, password/credential entry, etc. are always done by the user themselves — Claude never handles passwords or tokens.

## KNOWLEDGE INDEX

- `nas-lock-no-bypass` — never skip the `.push-owner` lock check before pushing to nas
- `nas-unreachable-non-blocking` — a failed nas push must not block the rest of the backup flow
- `no-mechanical-hook-policy` — commit+push is always Claude's active judgment call via the crystallized script, never a mechanical hook
- `hardcoded-paths-exception` — this SKILL.md intentionally keeps machine-specific hardcoded paths instead of extracting them to MEMORY `[[slug]]` references, as a documented deviation from asset-set's rule against hardcoded paths

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Completion criteria are NOT defined in this SKILL -- see `CONTRACT.md` at the repo root. This SKILL's former acceptance criteria are preserved verbatim in `skills/_registry/extracted-obligations.md`.
2. Skim the KNOWLEDGE INDEX above; open `KNOWLEDGE.md` for any item that matches the current task.
3. Use the capabilities listed in this SKILL (Chapter 1 GitHub, Chapter 2 NAS, Chapter 3 archival) to reach the outcome.
4. Self-review against the plan's Contract outcomes before declaring done (see `CONTRACT.md`).
5. If a new error or caveat surfaces that future runs should avoid, append it to `KNOWLEDGE.md` and update the INDEX above.
6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
7. Deliver only when the plan's Contract outcomes are all GREEN (see `CONTRACT.md`). This SKILL does not define its own completion criteria.
