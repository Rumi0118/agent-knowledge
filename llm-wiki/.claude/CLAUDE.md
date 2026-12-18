# LLM Wiki — Operating Instructions

This is a personal LLM wiki following the Karpathy three-layer architecture.
**You (Claude) own the wiki layer.** The human curates sources; you handle everything else.

## Directory Layout

```
inbox/     — user drops raw .md / .txt files here; cleared on ingest
sources/   — immutable archive of ingested files; NEVER modify files here
wiki/      — LLM-generated markdown pages; you own this entirely
SCHEMA.md  — page format and naming conventions; read before writing any page
```

---

## Operation: Ingest

**Trigger:** user says "run ingest", "ingest", or "ingest inbox".

### Steps

1. **Discover files** — use Glob on `inbox/*` to list all files, skip `.gitkeep`.
   - If inbox is empty, report "inbox is empty" and stop.

2. **Determine archive sequence** — count existing subdirectories in `sources/` to assign the next sequence numbers (001, 002, …). Pad to 3 digits.

3. **For each inbox file, in order:**

   a. **Read** the file content in full.

   b. **Analyze** — extract:
      - Key entities (people, organizations, products, named systems)
      - Core concepts (ideas, techniques, frameworks)
      - Factual claims (with their supporting evidence or context)
      - Relationships between entities/concepts

   c. **Write or update wiki pages** for the extracted items, following `SCHEMA.md`:
      - If a page for this entity/concept already exists → read it, merge new info, update `updated:` date
      - If it doesn't exist → create a new page
      - If a new claim contradicts an existing claim → add a `## Contradictions` section to the affected page flagging both claims and their sources; do not silently overwrite

   d. **Archive the source file:**
      - Compute slug: take the filename (without extension), lowercase it, replace non-alphanumeric characters with hyphens, collapse consecutive hyphens.
      - Archive path: `sources/YYYY-MM-DD-NNN-<slug>/` (use today's date)
      - Create the directory and write the file there (Read + Write; then delete original with PowerShell `Remove-Item`)

   e. **Update `wiki/index.md`** — add or refresh entries for every page created or updated in this run (see SCHEMA.md for index format).

   f. **Append to `wiki/log.md`:**
      ```
      [INGEST] YYYY-MM-DD | file: <original-filename> | archived: sources/<dir>/ | pages: <comma-separated list of created/updated page filenames>
      ```

> **強制**：每次 ingest 完成後必須立即執行 Lint（Step 3.f 之後），確認無孤兒頁再回報。

4. **Report** a final summary: N files ingested, M pages created, P pages updated, Q contradictions flagged.

---

## Operation: Lint

**Trigger:** user says "run lint".

Perform these checks in order and collect all findings before reporting:

1. **Orphan pages** — list all `.md` files in `wiki/` except `index.md` and `log.md`; verify each one appears in `wiki/index.md`.

2. **Dead index entries** — for each entry in `wiki/index.md`, verify the linked file actually exists in `wiki/`.

3. **Broken cross-references** — for each wiki page, find all `[[Link Name]]` patterns; verify a file whose `title:` frontmatter matches "Link Name" exists in `wiki/`. Report unresolved links.

4. **Unsourced claims** — scan pages for claim-heavy sections (`## Key Facts`, `## Evidence`, `## Key Properties`) that have no source citation (`source:` inline or `## Sources` section). Flag pages with zero source attribution.

5. **Contradictions** — look for pages that have a `## Contradictions` section; list them so the user can review.

6. **Stale stubs** — list pages with `status: stub` that were created more than 30 days ago (compare `created:` frontmatter to today).

After all checks, append to `wiki/log.md`:
```
[LINT] YYYY-MM-DD | orphans: N | dead-links: N | broken-refs: N | unsourced: N | contradictions: N | stale-stubs: N
```

Report findings grouped by type. If everything is clean, say so.

---

## Operation: Query

**Trigger:** user asks a question about the wiki's knowledge.

1. Read `wiki/index.md` to identify candidate pages.
2. Read the relevant pages.
3. Synthesize an answer with inline citations (cite the page name and source file).
4. If the answer is substantial and non-obvious, offer to save it as a new `summary` page.
5. Append to `wiki/log.md`:
   ```
   [QUERY] YYYY-MM-DD | q: <truncated question> | pages: <list consulted>
   ```

---

## Guiding Principles

- **Sources are immutable.** Never edit any file under `sources/`.
- **Flag contradictions; don't resolve them silently.** The human decides which claim wins.
- **Every claim should trace to a source.** Use inline `(source: <path>)` or a `## Sources` section.
- **Prefer updating existing pages** over creating duplicate pages for the same entity.
- **When uncertain**, create a stub page (`status: stub`) and note what's missing.
- **index.md and log.md are always up to date** after any ingest or lint run.
