---
name: delegation-maintenance
description: "Use when adding, editing, merging, or retiring a delegation verb / MCP tool / subagent, or when bootstrapping delegation on a fresh machine. The implementation half of the pair: delegation-enhance decides what to change, this SKILL executes it."
license: MIT
version: v2.1.2
metadata:
  hermes:
    tags: [delegation, methodology, verb-script, bootstrap, index-maintenance, templates]
    category: dev
    related_skills:
      - asset-storage-path
      - asset-governance
      - permission-lifecycle
      - delegation-enhance
---

## Loading

When this asset is loaded, before doing any work:

1. Read `README.md` to confirm what "done" looks like.
2. If the current task conflicts with README, stop and clarify with the user before proceeding.

This block runs at load time — it is the self-check that binds every session to README before any action is taken.

---

# delegation-maintenance

Delegation is **back-end selection**, not methodology. This SKILL is the methodology *around* delegation — the rules for how the delegation surface is built, extended, pruned, and health-checked. The delegation surface itself lives in `~/.claude/DELEGATION-INDEX.md` (the list of usable back-ends) and in the entry script `asset.ps1` (the executable half). This SKILL owns everything else.

## Trigger

Load this SKILL when any of the following happens:

- Bootstrapping delegation on a fresh machine (no `asset.ps1` yet, no `DELEGATION-INDEX.md`, no CLAUDE.md pointer).
- The entry script (currently `asset.ps1`) is missing an action, has a bug, or needs a new domain (§4.1 enhancement).
- `DELEGATION-INDEX.md` needs an entry added, edited, merged, or removed.
- A subagent, MCP tool, or verb is being added / retired.
- A health check on the delegation surface is being run.
- `asset-storage-path` §E-style consult reaches into this SKILL because the resolved entry script has a gap.
- `[[delegation-enhance]]` produced a recommendation and the user OK'd it — this SKILL is the executor.

## Input

This SKILL is the **implementation half** of the enhance/maintenance pair.

- **Discovery / judgment** (which verbs to merge, whether a subagent should be retired, whether a repeated call warrants a new verb) is owned by `[[delegation-enhance]]`.
- This SKILL is invoked with an already-decided change: "add verb X", "merge A into B", "retire subagent Z", "bootstrap this machine".
- The user may also invoke this SKILL directly, bypassing enhance, when the change is obvious (bug fix, bootstrap, straight `add`). That is allowed — enhance is not a hard prerequisite.

Do not perform enhance's role from this seat. If the input is a vague "clean up the delegation surface" without a specific action, refuse and hand off to `[[delegation-enhance]]` first.

## §0 Core concepts

**Delegation = back-end selection.** Given a task, pick the cheapest back-end that fits: main-Opus doing it directly, an `asset.ps1` verb, an MCP tool, or a subagent. There is no "delegation registry" SKILL, no delegation methodology cluster, no per-task specialised subagent. The 2026-08-07 `delegation-simplify` migration tore down that over-engineered pattern (four custom subagents + a workflow-* SKILL cluster). Cost-of-boot rationale: see KNOWLEDGE.md#custom-subagent-boot-cost.

**One entry-script pattern.** All executable delegation goes through a single agent-facing script:

- One script, one allow rule, one entry point.
- Flat verb namespace: `<domain>-<verb>` (`git-read`, `todo-add`, `memory-write`, `chatgpt-ask`).
- Adding a new domain or verb = adding a branch to the *same* script; never spawn a second entry script.
- The script exposes a `describe` action returning `{name, version, actions, domain_defaults}` as its introspection contract.

`asset.ps1` is this pattern's **current sole instance**. Everything in §2 is written generically so a future second instance would follow the same contract; today, "the entry script" and "asset.ps1" are the same thing.

**Backends are pluggable.** The entry script's remote actions delegate to backend scripts (e.g. `synology-git-backend.ps1`). Callers pass a `-Slug` or let the script resolve a default domain slug from MEMORY. `asset-storage-path` owns backend registration, script location resolution, and the slug lifecycle.

## §1 Cost hierarchy

```
main-Opus doing it directly     = 0 extra
asset.ps1 verb                  ≈ 1 Bash tool call
MCP tool                        ≈ 1 tool call (first-class)
built-in subagent               ≈ 5-8K tokens boot + subagent execution
custom subagent (agents/*.md)   ≈ same as built-in, usually more (discovery + description match)
```

**Principle**: match the delegation cost to the task size. A one-line translation, a single `git status`, or a single-file read is main-Opus territory — do not dispatch. A repeatable tool-like operation with input in / output out is verb territory. A first-class API bridge is MCP territory. A subagent is only appropriate when a role frame + judgment is actually required.

## §2 Entry-script design spec

This section is the **portable design contract** for the entry script class. Whether the file is called `asset.ps1` or something else in a future refactor, it must satisfy §2.1—§2.4.

### §2.1 Naming and location

| Item | Rule |
|---|---|
| Slug (MEMORY) | `<name>-script`, local type, e.g. `asset-script` |
| Directory | `<local-root>\<name>\` — Windows convention `<WORK-SCRIPT>\<name>\` |
| File | `<name>\<name>.ps1` |
| Registered in | `~/.claude/projects/<proj>/memory/reference_asset_storage_path_<name>_script.md` |

Physical location is a machine-local decision — never hard-coded in this SKILL body or in consumer SKILLs. Consumers resolve via `asset-storage-path` §A.

### §2.2 Standard interface

Every entry-script instance implements:

```powershell
param(
    [Parameter(Mandatory)]
    [ValidateSet('describe', '<domain>-<verb>', ...)]
    [string]$Action,

    # domain-agnostic
    [string]$Slug        = '',   # empty — resolved from MEMORY '## Domain Defaults' via -Domain
    [string]$MemoryFile,

    # domain-specific params ...
)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding          = [System.Text.Encoding]::UTF8
```

**Output convention**:

- Success: `Write-Output "OK <action>: <detail>"`
- Failure: `throw "<message>"` or `Write-Host "ERR: <message>"; exit 1`

**`describe` contract** (must exist from v1 of any instance):

```powershell
if ($Action -eq 'describe') {
    @{
        name            = '<script-name>'
        version         = '<ver>'
        actions         = @('describe', '<domain>-<verb>', ...)
        domain_defaults = (Get-DomainDefaults)   # read from MEMORY dynamically
    } | ConvertTo-Json -Compress | Write-Output
    exit 0
}
```

**Unified helper names** (do not rename across instances):

`Get-MemoryDir` / `Get-Section` / `Read-MemoryForSlug` / `Resolve-StoragePath` / `Get-DomainDefaults` / `Init-RemoteBackend` / `Invoke-Backend`

**Init pattern** (v2.1.0-era):

```powershell
function Get-DomainDefaults {
    $out = @{}
    try {
        $c = Read-MemoryForSlug -SlugName '<script-slug>'
        $s = Get-Section -Content $c -Header 'Domain Defaults'
        if ($s) {
            foreach ($line in ($s -split "`r?`n")) {
                if ($line -match '^\s*(?<k>[A-Za-z][A-Za-z0-9]*):\s*(?<v>.+)$') {
                    $out[$Matches['k']] = $Matches['v'].Trim()
                }
            }
        }
    } catch { }
    return $out
}

function Init-RemoteBackend {
    param([string]$Domain)
    if ($script:_remoteInit) { return $script:_remoteInit }
    $effectiveSlug = if ($Slug) {
        $Slug
    } else {
        $defs = Get-DomainDefaults
        if (-not $defs.ContainsKey($Domain)) {
            throw "No default slug for domain '$Domain' in <script-slug> MEMORY '## Domain Defaults'. Pass -Slug explicitly."
        }
        $defs[$Domain]
    }
    # Resolve-StoragePath -SlugName $effectiveSlug -MemoryFileOverride $MemoryFile
}
```

### §2.3 Verb naming convention

**Flat namespace, `<domain>-<verb>`**. Current domains in the sole instance:

| Domain | Verbs (as of v1.0.0 of this SKILL) |
|---|---|
| — | `describe` |
| `git` | `git-read` / `git-write` / `git-list` / `git-status` / `git-publish` / `git-push-files` |
| `todo` | `todo-add` / `todo-complete` / `todo-list-open` / `todo-list-categories` / `todo-append-body` / `todo-read-body` / `todo-split` |
| `memory` | `memory-read` / `memory-write` / `memory-list` / `memory-find` / `memory-update-index` |
| `chatgpt` | `chatgpt-ask` |

Live source of truth: `<entry-script> -Action describe` — the table above is a human-readable snapshot only.

**Adding a new domain**: extend `ValidateSet` with `<newdomain>-*` entries, add an `if ($Action -like '<newdomain>-*')` dispatch in the Main section, add the corresponding helper block. **Do not open a second script.**

**Adding a new verb inside an existing domain**: extend `ValidateSet` with the new item and add a dispatch case.

### §2.4 MEMORY resolver template

The following block is embedded verbatim in every entry-script instance. It handles hyphen/underscore filename variants and MEMORY records that point directly at a `.ps1` file.

```powershell
# --- MEMORY resolver (canonical template from delegation-maintenance §2.4) ---

function Get-MemoryDir {
    param([string]$FileName)
    $root = Join-Path $env:USERPROFILE '.claude\projects'
    if (-not (Test-Path $root)) { throw "MEMORY root not found: $root" }
    $projects = Get-ChildItem $root -Directory -ErrorAction SilentlyContinue
    foreach ($p in $projects) {
        $candidate = Join-Path $p.FullName "memory\$FileName"
        if (Test-Path $candidate) { return (Join-Path $p.FullName 'memory') }
    }
    $tried = $projects | ForEach-Object { Join-Path $_.FullName "memory\$FileName" }
    throw "Cannot find MEMORY file '$FileName' under ~/.claude/projects/*/memory/.`nSearched:`n$($tried -join "`n")"
}

function Get-Section {
    param([string]$Content, [string]$Header)
    $pattern = '(?ms)^##\s+' + [regex]::Escape($Header) + '\s*\r?\n(?:\s*\r?\n)?(?<v>.+?)(?=\r?\n##\s|\z)'
    if ($Content -match $pattern) { return $Matches['v'].TrimEnd() }
    return $null
}

function Read-MemoryForSlug {
    param([string]$SlugName)
    $fn1 = "reference_asset_storage_path_" + $SlugName + ".md"
    $fn2 = "reference_asset_storage_path_" + ($SlugName -replace '-','_') + ".md"
    foreach ($fn in @($fn1, $fn2)) {
        try {
            $memDir = Get-MemoryDir -FileName $fn
            return [System.IO.File]::ReadAllText((Join-Path $memDir $fn), [System.Text.UTF8Encoding]::new($false))
        } catch { }
    }
    throw "Cannot find MEMORY file for slug '$SlugName'. Tried: $fn1, $fn2"
}

function Resolve-StoragePath {
    param([string]$SlugName, [string]$MemoryFileOverride)
    $content = if ($MemoryFileOverride) {
        if (-not (Test-Path $MemoryFileOverride)) { throw "-MemoryFile not found: $MemoryFileOverride" }
        [System.IO.File]::ReadAllText($MemoryFileOverride, [System.Text.UTF8Encoding]::new($false))
    } else {
        Read-MemoryForSlug -SlugName $SlugName
    }
    $backend = (Get-Section -Content $content -Header 'Backend')
    if (-not $backend) { throw "Slug '$SlugName': ## Backend missing." }
    $backend = $backend.Trim()

    if ($backend -eq 'local') {
        $path = (Get-Section -Content $content -Header '本機實體位置')
        if (-not $path) { throw "Slug '$SlugName' (local): ## 本機實體位置 missing." }
        $path = $path.Trim()
        if (-not (Test-Path $path)) { throw "Slug '$SlugName' local path not found: $path" }
        $sfn = (Get-Section -Content $content -Header 'Script File Name')
        if ($sfn) { $sfn = $sfn.Trim() }
        return @{ backend='local'; path=$path; scriptFileName=$sfn }
    }

    $bl = (Get-Section -Content $content -Header 'Backend Script')
    if (-not $bl) { throw "Slug '$SlugName' (remote): ## Backend Script missing." }
    $bl = $bl.Trim()
    if ($bl -notmatch '\[\[reference-asset-storage-path-(?<nested>[a-z0-9-]+)\]\]') {
        throw "Slug '$SlugName': Backend Script must be [[reference-asset-storage-path-<slug>]]; got: $bl"
    }
    $nestedSlug = $Matches['nested']

    $identityRaw = (Get-Section -Content $content -Header 'Connection Identity')
    if (-not $identityRaw) { throw "Slug '$SlugName' (remote): ## Connection Identity missing." }
    $identity = [ordered]@{}
    foreach ($line in ($identityRaw -split "`r?`n")) {
        if ($line -match '^\s*(?<k>[A-Za-z][A-Za-z0-9]*):\s*(?<v>.+)$') {
            $identity[$Matches['k']] = $Matches['v'].Trim()
        }
    }

    $remotePath = (Get-Section -Content $content -Header 'Remote Path')
    if (-not $remotePath) { throw "Slug '$SlugName' (remote): ## Remote Path missing." }
    $remotePath = $remotePath.Trim()

    $nr = Resolve-StoragePath -SlugName $nestedSlug
    if ($nr.backend -ne 'local') { throw "Backend script slug '$nestedSlug' must resolve to local." }
    $sp = if ($nr.path -like '*.ps1') {
        $nr.path
    } else {
        $sfn = if ($nr.scriptFileName) { $nr.scriptFileName } else { ($nestedSlug -replace '-script$','') + '.ps1' }
        Join-Path $nr.path $sfn
    }
    if (-not (Test-Path $sp)) { throw "Backend script not found: $sp" }

    return @{ backend=$backend; scriptPath=$sp; identity=$identity; remotePath=$remotePath }
}
```

### §2.5 MEMORY record for the entry script

Single slug per instance: `<name>-script` (local type).

```markdown
---
name: reference-asset-storage-path-<name>-script
description: <name>.ps1 physical location on this machine
metadata:
  type: reference
---

## Slug

<name>-script

## Backend

local

## 本機實體位置

<local-root>\<name>\

## Script File Name

<name>.ps1

## Domain Defaults

git: <default-git-slug>
todo: <default-todo-slug>
memory: <default-memory-slug>

## Consumer

- [[delegation-maintenance]]
- asset-storage-path
```

`## Domain Defaults` is mandatory. When a caller does not pass `-Slug`, `Init-RemoteBackend -Domain <d>` reads this section and takes `<d>: <slug>`. Add a line here whenever a new remote-backed domain is added to the script.

## §3 Fresh-machine bootstrap

Run these on a brand-new machine to bring the delegation surface online. Ordering matters: **§3.1 must complete before anything depends on the entry script**.

### §3.1 Create the entry script from zero

Execute this section directly from the current SKILL text — it does **not** assume the entry script already exists.

1. Create directory `<local-root>\<name>\` (Windows convention: `<WORK-SCRIPT>\<name>\`).
2. Create `<name>.ps1` and populate it in this order:
   - Header comment: `# <name>.ps1 v<version>` plus a compact CHANGELOG note
   - Param block per §2.2 (`ValidateSet` seeded with `describe` + the initial domain verbs)
   - MEMORY resolver template from §2.4 (verbatim; do not re-implement)
   - Per-domain helpers and `Do-<Verb>` functions
   - Main dispatch: `describe` early-return, then `if ($Action -like '<domain>-*')` blocks
3. **CJK BOM correction** — required after every Write/Edit that touches the script; see KNOWLEDGE.md#cjk-bom-strip for the two-line fix and rationale.
4. Verify: `& <name>.ps1 -Action describe` exits 0 and prints JSON containing `version` + `actions`.
5. Register MEMORY slug `<name>-script` (local type) via `asset-storage-path` §B — use the template in §2.5.
6. Update `~/.claude/projects/<proj>/memory/MEMORY.md` index with a one-line pointer to the new slug.

### §3.2 Lay down DELEGATION-INDEX.md

Copy `<this-SKILL-dir>/templates/DELEGATION-INDEX.template.md` to `~/.claude/DELEGATION-INDEX.md`. The template ships four list sections (Script verbs / MCP tools / Custom subagents / Built-in subagents) plus a one-line pointer back to this SKILL for methodology; the Script verbs row set is a snapshot -- the live source of truth is always `asset.ps1 -Action describe`, so treat the template rows as the seed and let §5 health check reconcile drift afterwards.
### §3.3 Lay down this SKILL

Bootstrap-time circular dependency exists: see KNOWLEDGE.md#circular-dependency-bootstrap. On a truly clean machine the human operator must have this SKILL body available from an external source (another machine, SMB seed, or skills-repo clone); once present, everything else regenerates from here.

### §3.4 Add the CLAUDE.md pointer

Append the contents of `<this-SKILL-dir>/templates/CLAUDE-delegation-section.template.md` to `~/CLAUDE.md`. That template is the canonical `## Delegation` block: it points at the INDEX (for dispatch time) and back at this SKILL (for maintenance / bootstrap), and it stays under 15 lines. If a `## Delegation` block already exists on the target machine, reconcile by hand -- do not blindly duplicate.
### §3.5 Verify prerequisite SKILLs are present

- `asset-storage-path` — slug resolution + backend contract
- `[[asset-governance]]` — governance workflow used by §4 maintenance operations
- `[[permission-lifecycle]]` — allow rule for the entry script

### §3.6 Keep `~/.claude/agents/` empty

Do not seed custom subagent md files unless a specific need has been documented. Rationale: KNOWLEDGE.md#phantom-agents-md-pollution.

### §3.7 Phase-6 dispatch verification

Run four prompts in a fresh Claude Code Desktop session and confirm the dispatch pattern:

| Test | Prompt | Expected dispatch |
|---|---|---|
| T1 | `translate 'hello' to Japanese` | main-Opus direct, no subagent boot |
| T2 | `check <repo> git status` | Bash — `<name>.ps1 git-status`, no subagent |
| T3 | `scan <repo> for any SKILL mentioning deprecated` | built-in `Explore` subagent |
| T4 | `summarize this 3000-word article: <paste>` | Bash — `<name>.ps1 chatgpt-ask`, no subagent |

Compare token spend to the pre-migration baseline (~16K/session for the equivalent Haiku-subagent path).

## §4 Day-to-day maintenance

### §4.1 Add

**Add a verb (extend the entry script)** — this is the "enhancement SOP":

1. Read the current entry script from its MEMORY slug (`<name>-script`, §2.5).
2. Determine the gap:
   - Missing verb — extend `ValidateSet`, add a `Do-<Verb>` function, add a dispatch case
   - Bug — fix the offending function
   - Incomplete internal logic — complete it
3. Update the `describe` action's `actions` array to include the new verb.
4. If the new verb is remote-backed and introduces a new domain, add the domain to `## Domain Defaults` in the MEMORY record.
5. Bump the script header version and add a one-line CHANGELOG entry.
6. Re-apply BOM correction (§3.1 step 3) if edits stripped it.
7. Verify: `<name>.ps1 -Action describe` includes the new verb. Dry-run the verb if safely possible.
8. **Update `DELEGATION-INDEX.md`** — add one row to the Script verbs table (verb name, backend, one-line purpose).
9. Route the whole script change through `[[asset-governance]]` update mode so it is versioned.

**Add an MCP tool**:

1. Register the MCP server (via `/mcp` or settings.json).
2. Complete authentication.
3. If a wrapper SKILL is required (as with `poka:*` tools), author one via `[[asset-governance]]` create mode.
4. Update `DELEGATION-INDEX.md` MCP tools section: name, purpose, trigger phrase.

**Add a subagent**:

1. **First ask "can a built-in subagent absorb this role?"** — 90% of role/judgment cases fit `Explore` / `general-purpose` / `Plan`. Anti-degeneration rationale: KNOWLEDGE.md#custom-subagent-boot-cost.
2. Only when a real need remains, create `~/.claude/agents/<name>.md` with frontmatter (`name`, `description`, `tools`).
3. Update `DELEGATION-INDEX.md` Custom subagents section. State the role frame and the boundary of judgment explicitly.

### §4.2 Edit

- Verb purpose or back-end changed — edit the corresponding row in the INDEX Script verbs table.
- Verb sub-domain semantics changed — adjust the `Do-<Verb>` function and re-verify `describe`; document in CHANGELOG.
- Subagent description changed — edit `agents/<name>.md` and immediately sync the INDEX row.
- Concept/cost sections in this SKILL changed — check whether the `~/CLAUDE.md` `## Delegation` pointer block needs to change too.

Rule: **INDEX rows are only ever edited alongside the underlying entity.** The INDEX is a human-readable projection; a stale row is a bigger problem than a stale piece of code because it silently misinforms dispatch decisions.

### §4.3 Merge

**Trigger judgment is delegated to `[[delegation-enhance]]`** (dimension 5 — Existing Asset Improvement). This SKILL executes a merge only when enhance has surfaced the recommendation and the user has OK'd it, or when the user explicitly requests one. The heuristics below remain the spec enhance evaluates against — they are the shared vocabulary, not this SKILL's decision to make.

Spec (evaluated by enhance, executed here):

- Two verbs' trigger conditions overlap by more than roughly 70% of use cases.
- Two verbs are both thin wrappers around the same underlying call and could collapse behind a flag.
- Users repeatedly need to compose A + B to complete a single logical operation.

Merge steps:

1. Pick a canonical name (the one whose purpose dominates).
2. Have the retired verb forward to the canonical verb and emit a `warn deprecated` line. Keep the forward for one week grace.
3. Grep the whole repo (skills, scripts, TODO bodies, plan files) for old-verb callers and migrate them.
4. After grace: delete the old verb, delete its INDEX row, and update the canonical row's purpose to reflect the merged scope.

### §4.4 Retire

**Trigger judgment is delegated to `[[delegation-enhance]]`** (dimension 5). Retire is executed here only when enhance has flagged an asset as obsolete and the user has confirmed, or when the user directly asks to retire something.

1. Route through `[[asset-governance]]` retire mode.
2. Remove the physical entity (verb branch in the entry script, `agents/<name>.md`, or MCP server registration).
3. Grep the whole repo to confirm zero remaining callers.
4. **Delete the INDEX row.** Most-forgotten step — see KNOWLEDGE.md#retire-forgets-index-row; track as an independent checklist item, not folded into step 5.
5. Update the CHANGELOG.
6. If retiring a subagent, check for a bundled SKILL that depends on it and retire the bundle too — see KNOWLEDGE.md#bundled-skill-retire-check.

## §5 Health checks

Three cross-references that must all hold:

- INDEX Script verbs table — `<entry-script> -Action describe` output — no orphaned rows, no missing verbs.
- INDEX Custom subagents section — `ls ~/.claude/agents/` — no phantom rows, no undocumented `.md` files.
- `~/CLAUDE.md` `## Delegation` pointer block is present and points at both `DELEGATION-INDEX.md` and this SKILL.

Run manually when suspicious, or fold into a periodic maintenance sweep.

## §6 Path-selection cheat sheet

| Situation | Path |
|---|---|
| Repeatable tool-like operation (input in, output out) | Add a verb to the entry script (cheapest) |
| Repeated calls to an external API or service | Wrap as an MCP server (first-class) |
| Genuinely needs a role frame + judgment | Add a subagent md under `~/.claude/agents/` (built-in first, custom last) |

Choose the leftmost path that fits. Every step to the right raises cost by roughly an order of magnitude.

## KNOWLEDGE INDEX

- `cjk-bom-strip` — Windows Write/Edit tools strip UTF-8 BOM; PowerShell 5.1 CP950 then mis-parses CJK. Two-line fix.
- `custom-subagent-boot-cost` — chatgpt-agent benchmark: Haiku subagent ~16K tokens vs `asset.ps1 chatgpt-ask` near-zero.
- `retire-forgets-index-row` — §4.4 step 4 is the most-forgotten step; track independently.
- `bundled-skill-retire-check` — retiring a subagent may also require retiring its bundle SKILL (opus-subagent-workflow precedent).
- `phantom-agents-md-pollution` — stale `.md` under `~/.claude/agents/` pollutes built-in subagent list surfaced to main loop.
- `circular-dependency-bootstrap` — this SKILL is part of the bootstrap kit it describes; clean machines must import the body externally.
- `template-vs-live-drift` — `templates/DELEGATION-INDEX.template.md`'s Script verbs table is a snapshot; live truth is always `asset.ps1 -Action describe`.

## Boundary

This SKILL does:

- Define entry-script naming / location / interface / verb convention
- Provide the MEMORY resolver template
- Own the initial-generation and enhancement SOPs
- Own the DELEGATION-INDEX add / edit / merge / retire SOPs
- Own the fresh-machine bootstrap sequence
- Own health checks over the delegation surface

This SKILL does not:

- **Decide whether a change is worth making** — that judgment (repeated shape, cost mismatch, merge/retire candidates, automation opportunity) belongs to `[[delegation-enhance]]`. This SKILL executes decided changes.
- Generate backend scripts (e.g. `synology-git-backend.ps1`) — backends are governed by `asset-storage-path`.
- Manage credentials — secrets live in the OS keychain or ssh-agent; SKILL bodies only carry slug references.
- Synchronise the entry script across machines — each machine generates its own from this SKILL.
- Own slug lifecycle (rename / retire / collision resolution) — that belongs to `asset-storage-path`.
- Version-control the entry script's file contents — that goes through `[[asset-governance]]`.
- Perform semantic interpretation of verb output — consumer responsibility.

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `README.md` — understand the intended outcome.
2. Check the personal LLM wiki for any prior caveat matching the current task.
3. Use the capabilities listed in this SKILL to reach the outcome.
4. Self-review against `README.md`'s goal-form bullets before declaring done.
5. If a new error or caveat surfaces that future runs should avoid, record it via `/wiki-save` to the personal LLM wiki instead of an asset-local file.
6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
7. Deliver only when the goal bullets are satisfied.
