---
name: framework-feedback-v4
description: Write one self-contained Markdown feedback file about a problem with agent-framework or agent-space-rumi (install or usage) into the NAS feedback folder, with enough identification and cause-and-effect for the remote side to assign and fix it. Load when running /framework-feedback-v4.
version: v1.1.0
---

# framework-feedback-v4

## Loading

When this asset is loaded, before doing any work:

1. Read `README.md` to confirm what "done" looks like.
2. If the current task conflicts with README, stop and clarify with the user before proceeding.

This block runs at load time — it is the self-check that binds every session to README before any action is taken.

---

## Capabilities

### Destination

The destination is the `feedback` folder inside the NAS claude-skills folder, `<NAS-SMB>\download\claude-skills\feedback`. `<NAS-SMB>` comes from the local machine environment note (git-ignored `ENV.md` of the machine-env project in the personal space repo). Never write the concrete host into this asset or any public repo. If the folder is unreachable, save the file in the session scratchpad and report its full path.

### File name

`<yyyyMMdd-HHmm>-<repo>-<asset>-<slug>.md`, with `<repo>` one of `agent-framework` / `agent-space-rumi`, `<asset>` the asset id (or `general` when no single asset is responsible), `<slug>` three to six lowercase words naming the problem. Never overwrite an existing file; a name collision gets a `-2` suffix.

### Identifying the asset

Find the responsible asset before writing. Use evidence, not guesses:

- the command, skill, hook or script named in the error output or call stack;
- the manifest entry (deploy item id and type) that places it, read from the local clone's install manifest;
- the path inside the repo that the deployed file or junction resolves to.

When several assets are involved, list the first one that failed as primary and the others as related. When no asset can be identified, set the asset to `unknown` and say what was checked.

### File layout

The file starts with a front block of fixed keys, then fixed sections, in this order.

Front block keys: `repo`, `asset`, `asset-type` (skill, command, hook, agent, setting, claude-md-section, project, other), `asset-path` (path inside the repo), `phase` (install or usage), `kind` (bug, conflict, missing-feature, doc, question), `severity` (blocker, major, minor), `reported` (date), `local-head` (short commit and date of the local clone), `source` (archive or remote, with the archive modified time when archive), `environment` (OS, shell, Claude Code version when known), `status` (always `open`).

Sections:

1. Summary — two sentences: what broke and what it blocks.
2. Context — what the user wanted to achieve and which command or step was running.
3. Steps taken — numbered, one action per line, with the exact command text.
4. Expected result.
5. Actual result — error text and output quoted verbatim in code blocks, trimmed to the relevant lines, with the file or line the message points to.
6. Verified cause — only what was checked, each statement followed by how it was checked.
7. Unverified guesses — kept apart from section 6.
8. Tried and result — each attempt and what happened.
9. Local workaround — what the machine does now, and whether it is temporary.
10. Suggested fix — the asset file and the change wanted, so the remote side can assign it.
11. Impact on other assets — what else depends on this asset or was affected.

### Redaction

Before showing the file, scan it and replace passwords, keys, tokens, mail addresses, account names, home-directory user names, IP addresses and host names with placeholders such as `<TOKEN>`, `<ACCOUNT>`, `<USER-HOME>`, `<IP>`. Report how many replacements were made. Technical paths inside the repos stay.

### Writing

Show the full redacted file to the user, then write it to the destination in the same run; running the command is the consent. After writing, read it back and report the full path and size.

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `README.md` — understand the intended outcome.
2. Check the personal LLM wiki for any prior caveat matching the current task.
3. Use the capabilities listed in this SKILL to reach the outcome.
4. Self-review against `README.md`'s goal-form bullets before declaring done.
5. If a new error or caveat surfaces that future runs should avoid, record it via [[wiki-save]] to the personal LLM wiki instead of an asset-local file.
6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
7. Deliver only when the goal bullets are satisfied.
