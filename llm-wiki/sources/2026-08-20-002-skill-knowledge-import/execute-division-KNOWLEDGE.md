# KNOWLEDGE — execute-division

Accumulated caveats surfaced while building or operating this skill. Newest entries at the top.

## execute-item-single-context

[[execute-item]] permits at most one active Execution Context at a time (statuses DESIGNING / DESIGNED / IN_PROGRESS / REDESIGNING). Consequences for this skill:

- Phase A (Divide, driven by execute-item) and Phase B (Dispatch, which itself opens execute-item contexts per branch) must serialize. Divide runs to COMPLETE first, its context is deleted, only then may Dispatch open the first per-branch execute-item context.
- Branches within Dispatch also serialize: branch N's execute-item context must reach COMPLETE (or ABORTED) before branch N+1 opens.
- Never nest execute-item invocations. The single-context invariant is enforced at load time; attempting to open a second concurrent context is refused.

## ps1-cjk-anchor-mojibake

PowerShell 5.1 on a Chinese-locale Windows reads a BOM-less UTF-8 `.ps1` file using the ANSI codepage (Big5). A CJK string literal inside the script therefore mojibakes to nonsense bytes at runtime, so `$content.Contains('廢除')` against a UTF-8 file body reliably fails.

- **What**: Check-script anchors that use CJK substrings fail to match even when both the script and the target file are logically UTF-8. The mojibake surfaces in error text such as `Missing anchors: 撱ａ` when the anchor was `廢除`.
- **Why**: The .ps1 file lacks a UTF-8 BOM; Windows PowerShell 5.1 reads scripts using the OEM/ANSI codepage of the host locale. `Get-Content -Raw -Encoding UTF8` handles the *target* file correctly, but the string literal was already reinterpreted at parse time.
- **Workaround**: Match asset-set's own rule for attached `.ps1` — English identifiers, strings, and comments only. Pick anchor tokens that are English by construction (e.g., `migration` instead of `廢除`). If a run needs CJK matching, save the script UTF-8 with BOM or migrate the anchor list into an external UTF-8 data file that the script reads with `-Encoding UTF8`.

## avoid-premature-sub-architecture

Prefer inlining a large section into this SKILL over splitting into sub-SKILLs. Migrated from [[delegation-planning]] KNOWLEDGE with the same slug — it applies here for the same reason.

- **What**: When a section grows, the temptation is to split it into a downstream SKILL (e.g., a hypothetical `execute-dispatch` sibling). A prior attempt in [[delegation-planning]]'s ancestor (workflow-orchestrator v1.1.0) split delegation into three layered SKILLs and had to retire two of them within one patch cycle.
- **Why**: Layered architectures multiply maintenance cost, cross-file consistency-check burden, and cognitive load. Most "sub-methodology" sections are actually optional branches of a single skill, not independent capability domains.
- **Workaround**: Before splitting, ask whether the section can live inside this SKILL as a chapter. Rough test — chapter ≤ 40 lines with no independent lifecycle → keep inline. Only split when the section exceeds that AND has its own version cadence.
