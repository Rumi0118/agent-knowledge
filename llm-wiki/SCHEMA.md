# Wiki Schema

This document defines the conventions for all pages in `wiki/`. Read it before creating or updating any page.

---

## File Naming

- Location: `wiki/<name>.md`
- `<name>` is lowercase, words separated by hyphens
- Derive from the entity/concept's canonical name
- Examples: `wiki/reinforcement-learning.md`, `wiki/openai.md`, `wiki/attention-mechanism.md`

---

## Frontmatter

Every wiki page **must** begin with YAML frontmatter:

```yaml
---
title: Human-readable title (matches the entity/concept name exactly)
type: entity | concept | summary | stub
tags: [tag1, tag2]
created: YYYY-MM-DD
updated: YYYY-MM-DD
sources:
  - sources/YYYY-MM-DD-001-slug/filename.md
status: active | stub | deprecated
---
```

| Field | Notes |
|-------|-------|
| `title` | Canonical name; used to resolve `[[cross-references]]` |
| `type` | See page types below |
| `tags` | Free-form; use consistently across pages |
| `created` / `updated` | ISO date; update `updated` on every edit |
| `sources` | List of source file paths under `sources/` that contributed to this page |
| `status` | `active` for complete pages; `stub` for incomplete; `deprecated` for superseded |

---

## Page Types

### entity

A specific person, organization, product, tool, or named thing.

```markdown
## Overview
2–4 sentence description.

## Key Facts
- Fact one (source: sources/...)
- Fact two (source: sources/...)

## Relationships
- Related to: [[Concept Name]], [[Entity Name]]

## Timeline
- YYYY-MM-DD: Event

## Notes
Caveats, open questions, nuance.
```

### concept

An idea, technique, framework, or theme.

```markdown
## Definition
What it is, in 1–3 sentences.

## Key Properties
- Property one
- Property two

## Examples
- [[Entity A]] uses this concept by ...
- See also: [[Related Concept]]

## Related Concepts
- [[Concept B]] — how they differ/overlap
- [[Concept C]]

## Sources
- sources/YYYY-MM-DD-001-slug/filename.md
```

### summary

Synthesizes multiple sources on a topic or question.

```markdown
## Thesis
Core finding or synthesis in 1–2 sentences.

## Evidence
- Point one (source: sources/...)
- Point two (source: sources/...)

## Counterarguments
- Opposing view (source: sources/...)

## Open Questions
- What remains unknown or unresolved

## Sources
- sources/YYYY-MM-DD-001-slug/filename.md
- sources/YYYY-MM-DD-002-slug/filename.md
```

### stub

Incomplete page; created as a placeholder. Should include at minimum `title`, `type: stub`, and a brief note on what's missing.

```markdown
## Overview
_Stub. Created from ingest of [source]. Needs: [what's missing]._
```

---

## Cross-References

Use `[[Title]]` syntax to link between wiki pages, where `Title` matches the target page's `title:` frontmatter field exactly.

- ✅ `[[Reinforcement Learning]]`
- ❌ `[[reinforcement-learning]]` (this is the filename, not the title)

---

## Source Citations

**Inline:** `(source: sources/2026-08-20-001-article/article.md)`

**Section:** Add `## Sources` at the bottom listing all source paths.

Cite at least once per page. Claim-heavy sections should cite per claim.

---

## index.md Format

```markdown
# Wiki Index

_Last updated: YYYY-MM-DD — N pages total_

## Entities
- [Title](wiki/filename.md) — one-line summary

## Concepts
- [Title](wiki/filename.md) — one-line summary

## Summaries
- [Title](wiki/filename.md) — one-line summary

## Stubs
- [Title](wiki/filename.md) — what's missing
```

Rules:
- Update on every ingest.
- Use standard markdown links `[Title](path)`, not `[[wikilinks]]`.
- One entry per page; one line per entry.
- Sort entries alphabetically within each section.

---

## log.md Format

Append-only. One entry per line. Never edit existing entries.

```
[INGEST] YYYY-MM-DD | file: <name> | archived: sources/<dir>/ | pages: <list>
[LINT]   YYYY-MM-DD | orphans: N | dead-links: N | broken-refs: N | unsourced: N | contradictions: N | stale-stubs: N
[QUERY]  YYYY-MM-DD | q: <truncated question, max 80 chars> | pages: <list>
```
