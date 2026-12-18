---
name: stock-query
version: v1.1.0
description: PowerShell script that fetches Taiwan stock data from TWSE official API, computes standard derived metrics, produces a Markdown report skeleton, optionally invokes ChatGPT web UI for qualitative outlook, and ships a WPF GUI wrapper for direct human use.
license: MIT
metadata:
  class: script
  kind: functional
  tags: [taiwan-stock, twse, powershell, data-fetch, report-generation, wpf-gui]
---

# stock-query

## Loading

When this asset is loaded, before doing any work:

1. Read `PURPOSE.md` to confirm what "done" looks like.
2. Read `CHECKLIST.md` to confirm the acceptance criteria — note each item's `` `[auto:<slug>]` `` / `` `[manual]` `` tag.
3. If the current task conflicts with PURPOSE, or would clearly fail a Required checklist item, stop and clarify with the user before proceeding.

## What it does

A single PowerShell script (`fetch-stock-data.ps1`) that:

1. **Fetches quantitative data** from TWSE official API (`openapi.twse.com.tw` + `www.twse.com.tw/rwd`) — daily OHLC, market index, ex-dividend calendar, institutional trading (T86), optional monthly revenue and quarterly financials.
2. **Computes derived metrics** — weekly return, market-relative strength, volume anomaly detection, institutional trading direction, pre-formatted ex-dividend info.
3. **Maintains persistent metadata** — every fetch cross-checks new values against stored per-trading-day snapshots; discrepancies are flagged and preserved forever.
4. **Generates report skeleton** (`-GenerateReport`) — Markdown with all tables pre-formatted, leaving two placeholder blocks (`## 展望` / `## 資料來源連結`) for qualitative content.
5. **Optionally invokes ChatGPT web UI** (`-AskChatGPT`) — sends the quantitative skeleton to ChatGPT, fills the outlook block with its 3-section reply (近況判讀 / 展望 / 風險).

## When to use

- Agent needs current-week snapshot of a listed Taiwan stock (weekly OHLC, market comparison, institutional flow, ex-dividend awareness)
- Need side-by-side comparison across a stock and its peers
- Need a ready-to-share Markdown report without hand-formatting tables

## Do not use for

- Real-time / intraday / tick data — this asset is day-level only
- Investment advice — the asset produces objective snapshots; the qualitative outlook (from ChatGPT) is annotated as such
- Cross-source chip data (broker-branch, margin/short) — TWSE T86 (三大法人) is the only chip source

## Entry points

- **Human GUI** (WPF form, added v1.1.0):
  Double-click `stock-query.cmd` (or make a desktop shortcut to it). Opens a WPF window with `代號或名稱` + `同業代號` inputs; on Query, runs the same `-AskChatGPT` pipeline internally, shows a brief summary card in-window, and auto-opens the final `.md` report in the OS default editor. Report saved to `reports/<code>_<yyyyMMdd>.md`.
  - Internal call: `gui.ps1` → `powershell.exe -File fetch-stock-data.ps1 -Code <resolved> -OutDir <tmp> -AskChatGPT [-PeerCodes ...]`
  - The GUI never bypasses the script; adding new script capabilities automatically becomes available to GUI callers via the same code path.

- **One-shot with ChatGPT outlook** (recommended for agent / interactive terminal use):
  ```
  fetch-stock-data.ps1 -Code <code> -OutDir <scratchpad> [-PeerCodes <codes>] -AskChatGPT
  ```
  Prints (and saves as `report_skeleton_<code>.md`) a complete Markdown report with quantitative tables + ChatGPT-filled outlook.

- **Skeleton only** (for callers that supply outlook separately):
  ```
  fetch-stock-data.ps1 -Code <code> -OutDir <scratchpad> [-PeerCodes <codes>] -GenerateReport
  ```

- **Raw JSON** (for programmatic consumption):
  ```
  fetch-stock-data.ps1 -Code <code> -OutDir <scratchpad> [-PeerCodes <codes>] [-IncludeRevenue] [-IncludeFinancials]
  ```

- **Name-to-code lookup**:
  ```
  fetch-stock-data.ps1 -Name <name-fragment> -OutDir <scratchpad>
  ```

## Parameters

| Parameter | Type | Purpose |
|---|---|---|
| `-Code` | string | Stock code (e.g. `2330`). Primary target. |
| `-Name` | string | Fuzzy name match against TWSE company list; returns `{found, matches}` JSON when used alone. |
| `-OutDir` | string (mandatory) | Scratchpad directory for raw JSON + summary + skeleton. Never write to project dirs. |
| `-MetaDir` | string | Persistent metadata directory. Default: `<script-dir>\metadata`. Cross-invocation store. |
| `-PeerCodes` | string[] | Peer codes for side-by-side comparison. Shared data (market / all-market close / ex-div / T86) downloaded once. |
| `-IncludeRevenue` | switch | Add monthly revenue (opt-in — extra API call). |
| `-IncludeFinancials` | switch | Add quarterly financials (opt-in — extra API call). |
| `-GenerateReport` | switch | Emit Markdown skeleton instead of JSON. |
| `-AskChatGPT` | switch | Auto-enables `-GenerateReport`; calls ChatGPT for outlook. |
| `-AsOfDate` | string (yyyyMMdd) | Historical week backfill — "this week" window ends at given date instead of today. Ex-dividend info still uses real-today. |

## Outputs

### `-OutDir` (per-invocation)

- `summary_<code>.json` — structured summary (always emitted, even in report mode's underlying computation)
- `report_skeleton_<code>.md` — Markdown report (only when `-GenerateReport` or `-AskChatGPT`)
- Raw per-endpoint JSON caches (stock_day / market_index / exdiv / t86_YYYYMMDD / etc)

### `summary_<code>.json` structure (key fields)

- `weeklyChangePercent` / `marketWeeklyChangePercent` / `relativeToMarket` — pre-computed, use directly
- `volumeAnomaly` (bool) + `volumeRatio` (multiplier vs prior-days mean, ≥2 = anomaly)
- `institutionalSummary` — `dominantInvestor` / `netDirection` (buy/sell/flat) / `alignedWithPriceDirection` / weekly net sums
- `exDividendInfo` — `hasRecentExDividend` / `exDate` / `type` / `cashDividendPerShare` / `stockDividendRatio` / `daysFromToday` / `status` (upcoming/today/past)
- `peers` — per-peer full data (same shape as primary, includes each peer's own `newDataQualityFlags`)
- `peerComparison` — flat comparison table across primary + all peers
- `newDataQualityFlags` — discrepancies detected THIS run (persisted flags stay in metadata files)

### `<MetaDir>` (persistent, cross-invocation)

- `<code>.json` — per-stock daily OHLC history with source URL + timestamp per record
- `market_index.json` — TAIEX daily history (shared across all queries)
- `<code>_institutional.json` — T86 per-day snapshots per stock
- Each record gets a `flags` array appended if a new fetch's value differs from the stored value on the same trading day

## Script content INDEX

### Files at asset root

| File | Purpose |
|---|---|
| `fetch-stock-data.ps1` | Core: fetch + compute + skeleton + optional ChatGPT (see function map below) |
| `gui.ps1` | v1.1.0 WPF wrapper — resolve name→code, dispatch to fetch script, in-window summary, copy skeleton to `reports/`, auto-open |
| `stock-query.cmd` | Double-click launcher for `gui.ps1` (hidden-console + Bypass execution policy) |

### `fetch-stock-data.ps1` function map (line numbers as of v1.1.0 snapshot, will drift):

| Line | Function | Purpose |
|---|---|---|
| 86 | `ConvertTo-PlainNumber` | Strip commas, coerce to double; empty → 0 |
| 92 | `ConvertFrom-RocDate` | ROC yyy-MM-dd (e.g. `1150728`) → ISO |
| 101 | `Get-Json` | HTTP GET + save raw to `-OutDir`; unified error-halt |
| 111 | `Update-Metadata` | Cross-check new vs stored value; append `flags` on divergence; returns `newFlags` for this run |
| 164 | `ConvertTo-StockDayRecords` | Normalize STOCK_DAY response into `{date, open, high, low, close, volume, source}` records |
| 183 | `ConvertTo-MarketIndexRecords` | Same shape for FMTQIK (TAIEX) |
| 200-241 | `Get-WeekdayZh` / `Format-Val` / `Format-BoolZh` / `Format-NumberZh` / `Format-SignedNumberZh` / `Format-DirectionZh` | Report-side formatting helpers |
| 243 | `New-ReportMarkdown` | Compose the full skeleton string (all sections including `## 展望` placeholder) |
| 491 | `Get-StockDayData` | Per-code STOCK_DAY fetch + cache (primary-code deduplication) |
| 528 | `Get-InstitutionalForCode` | Filter shared T86 daily snapshots for one code, assemble weekly trend |
| 549 | `Get-StockData` | End-to-end per-code processing: OHLC + ex-div + T86 + metadata check + 3 auto-computations |

Section map (procedural flow after the function definitions):

| Line | Section | Purpose |
|---|---|---|
| 398 | Name-to-code mode | Fuzzy match against TWSE company list; early-return JSON |
| 429 | All-market close | Latest snapshot for name lookup / shared with primary + peers |
| 434 | Market index | TAIEX weekly; shared |
| 447 | Ex-dividend flags | `TWT48U_ALL` fetch; shared |
| 456 | Optional monthly revenue | `-IncludeRevenue` opt-in |
| 464 | Optional quarterly financials | `-IncludeFinancials` opt-in |
| 472 | Market metadata cross-check | Once per invocation |
| 477 | Auto-compute market weekly % | Reused across primary + peers |
| 510 | T86 daily-snapshot loop | Downloads each date once, primary + peers share |
| 698 | Primary + peer processing loop | Runs `Get-StockData` per code |
| 709 | Peer comparison table assembly | Flat table for direct reading |
| 729 | Summary composition | Assemble `summary_<code>.json` |
| 747 | Report + ChatGPT branch | `-GenerateReport` / `-AskChatGPT` post-processing |

## Related assets

- `[[finance-verify-twse-data]]` skill — API endpoints, parsing rules, verification policy, 0050 special rule, 7786/9958/2072 hold-context
- `[[ask-chatgpt-web-script]]` — script called by `-AskChatGPT`; provides `PASS`/`FAIL` wrapper around ChatGPT web UI
- `stock-query-runner` subagent (`~/.claude/agents/stock-query-runner.md`) — thin orchestrator (code resolution + trigger + save); receives its SOP from this SKILL

## Setup

The script has no runtime dependency beyond Windows PowerShell 5.1 and internet access to `twse.com.tw`. First run creates `metadata/` directory automatically.

For `-AskChatGPT` mode, the `[[ask-chatgpt-web-script]]` asset must be installed and its regular Chrome profile must have an authenticated ChatGPT session (Free tier acceptable, Plus recommended).

Sanity check after install:

1. `fetch-stock-data.ps1 -Code 2330 -OutDir <tmp>` → expect exit 0 + `summary_2330.json` in `<tmp>`
2. Second run with same args → `newDataQualityFlags` count should be 0
3. `fetch-stock-data.ps1 -Code 2330 -OutDir <tmp> -GenerateReport` → expect skeleton with `## 展望` placeholder present

## Debugging

- **`newDataQualityFlags` populated** — same-trading-day historical value diverged from metadata store. Determine whether TWSE published a correction (rare, historical data should be immutable) or the script's parser has a bug. If pattern repeats across runs, fix the script; do not skip.
- **ChatGPT `FAIL: page state unknown`** — `[[ask-chatgpt-web-script]]` exit 6 cold-start flake. Re-run once. If persistent, check `KNOWLEDGE.md` § `exit-6-flake-observed` in the ask-chatgpt-web asset.
- **ChatGPT `FAIL: usage limit reached`** — Free-tier quota hit; wait or authenticate Plus session.
- **`Where-Object` result `.Count` returns nothing** — PowerShell single-item result is not an array. See KNOWLEDGE.md § `where-object-single-item-count-trap`.
- **Chinese property lookup fails after edit** — file lost UTF-8 BOM. See KNOWLEDGE.md § `utf8-bom-required-for-cjk-props`.

## Editing this asset

- Use **Edit tool** (differential) for `fetch-stock-data.ps1`, never `Write` (full-file rewrite drops UTF-8 BOM → script parse fails).
- When adding a new data dimension (a new endpoint, a new computed field), extend `fetch-stock-data.ps1` in place — do not create parallel scripts.
- Re-test after every edit: at minimum run twice against the same code, confirm `newDataQualityFlags` count = 0 both times. If adding a new failure detection path, deliberately induce a failure once to confirm the alarm fires.
- Bump `version:` in this SKILL.md frontmatter on any user-visible behavior change (new switch, new output field, changed exit code).

## KNOWLEDGE INDEX

- utf8-bom-required-for-cjk-props — script has Chinese property-name string literals; BOM loss = CP950 parse failure
- where-object-single-item-count-trap — `.Count` on single-item Where-Object result returns `$null`, not `1`
- metadata-verify-loop-discipline — the "connect twice, expect 0 flags" acceptance loop and why it catches parser drift
- exdiv-window-native-definition — TWSE `TWT48U_ALL` window defines "recent"; no need for custom day threshold
- 0050-no-pnl-no-advice — special-case rule for holdings-specific analysis
- 7786-hold-context-and-peers — hold-context and default peer set (`9958,2072`)
- t86-per-date-shared-download — T86 downloaded once per trading date, shared across primary + peers
- askchatgpt-line-oriented-reply — why prompt requires line-oriented reply (innerText mangles tables/fences)
- askchatgpt-string-replace-not-regex — placeholder substitution uses `.Replace()` to avoid `$` regex meta
- askchatgpt-no-auto-retry — FAIL branch preserves reason; retry left to caller
- report-skeleton-composition-order — where each section slots in; how to insert a new one
- edit-tool-only-for-script-changes — Write drops BOM; PowerShell 5.1 breaks silently on missing BOM
- write-tool-drops-bom-add-back-with-utf8encoding — new-file case: Write drops BOM, post-process with `UTF8Encoding.new($true)` to add it back
- gui-dispatches-not-embeds — gui.ps1 subprocess-calls fetch-stock-data.ps1 rather than embedding logic (preserves Claude Code compat)

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `PURPOSE.md` — understand the intended outcome.
2. Read `CHECKLIST.md` — understand the acceptance criteria; note `[auto:*]` vs `[manual]` tags.
3. Skim the KNOWLEDGE INDEX above; open `KNOWLEDGE.md` for any item that matches the current task.
4. Use the capabilities listed in this SKILL to reach the outcome.
5. `[manual]` items: self-review against the result before declaring done.
6. If any Required item fails, correct the result and re-check.
7. If a new error or caveat surfaces that future runs should avoid, append it to `KNOWLEDGE.md` and update the INDEX above.
8. Deliver only when Purpose is achieved and Required items pass.
