---
name: framework-install-v4
description: Find newer agent-framework and agent-space-rumi archives in the NAS claude-skills folder, merge them into the local clones, then install through the framework-install and space-install commands. Load when running /framework-install-v4.
version: v1.1.0
---

# framework-install-v4

## Loading

When this asset is loaded, before doing any work:

1. Read `README.md` to confirm what "done" looks like.
2. If the current task conflicts with README, stop and clarify with the user before proceeding.

This block runs at load time — it is the self-check that binds every session to README before any action is taken.

---

## Capabilities

### Locating the source folder

The source folder is `<NAS-SMB>\download\claude-skills`. `<NAS-SMB>` is the NAS SMB root recorded in the local machine environment note (the git-ignored `ENV.md` of the machine-env project in the personal space repo). Never write the concrete host into this asset, its commands or any file of a public repo. If the note is unreadable or the folder is unreachable, report that and stop.

Archives are named `agent-framework.tar.gz` and `agent-space-rumi.tar.gz`. Each holds one folder named after the repo, containing a full git clone (a `.git` folder included).

### Staging

Extract each archive into a new, empty folder under the session scratchpad. Never extract into, or run anything from, the local clone. Extract with the system `tar` and pass the archive path as an argument.

Windows extraction marks every file as changed by permission bits only. Before reading any state from a staged clone run `git config core.filemode false` in it.

### Reading versions

For a staged clone and the matching local clone read: `git rev-parse HEAD`, the commit date, and the branch name. A staged clone whose HEAD equals the local HEAD is "up to date".

### Classifying

With the staged HEAD as S and the local HEAD as L:

| Relation | Meaning | Action |
|---|---|---|
| S equals L | up to date | skip this repo |
| L is an ancestor of S | archive is newer | fast-forward the local clone from the staged clone |
| S is an ancestor of L | local is newer | report, do not touch |
| neither | diverged | resolve with `[[git-fix]]` (clean merge when the two sides touch different files; otherwise its backup-then-align route), then re-classify |

Use `git merge-base --is-ancestor` after fetching the staged clone into the local clone as a temporary remote-less fetch (`git fetch <staged path> HEAD`). Fast-forward with `git merge --ff-only FETCH_HEAD`. A local clone with uncommitted changes is not fast-forwarded: hand it to `[[git-fix]]` (backup-then-align), then fast-forward.

### Handing over to the install commands

Both installs always run, whether or not a merge happened: `/framework-install` handles the agent-framework clone and `/space-install` the agent-space-rumi clone. `/space-install` is part of this command, not a separate step the user runs. When the upstream is unreachable both commands deploy from the local clone, which is the intended mode here. Report their result lines unchanged.

### Report

One table row per repo: repo, local head before, staged head, relation, action taken, local head after, install result.

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `README.md` — understand the intended outcome.
2. Check the personal LLM wiki for any prior caveat matching the current task.
3. Use the capabilities listed in this SKILL to reach the outcome.
4. Self-review against `README.md`'s goal-form bullets before declaring done.
5. If a new error or caveat surfaces that future runs should avoid, record it via [[wiki-save]] to the personal LLM wiki instead of an asset-local file.
6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
7. Deliver only when the goal bullets are satisfied.
