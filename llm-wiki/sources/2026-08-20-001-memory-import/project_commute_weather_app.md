---
name: project-commute-weather-app
description: "Completed standalone Windows PowerShell/WPF app that shows commute rain probability by date-pick — location, how it works, and maintenance notes"
metadata: 
  node_type: memory
  type: project
  originSessionId: f9b11d3f-83c3-4dd6-a538-eb9fdd03e1fc
---

Standalone Windows app (double-click desktop shortcut, no Claude Code needed) that shows rain-probability commute advice for the fixed [[commute_weather_route]] using CWA's official API (see [[reference_cwa_opendata_api]]). Built and verified working end-to-end on 2026-07-17/18.

**Location**: `<WORK-SCRIPT>\CommuteWeatherApp\` (moved 2026-07-18 from `<USER-HOME>\CommuteWeatherApp\` — see [[feedback_work_script_convention]] for why)
- `config.json` — CWA key (app's own copy, separate from Claude Code's settings.local.json), dataset IDs, route, commute windows
- `app.ps1` — the WPF GUI, wrapped in try/catch that logs to `error.log` and shows a MessageBox on failure
- `weather.ico` — custom icon (blue circle + umbrella glyph)
- Desktop shortcut `通勤天氣.lnk` → `powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File app.ps1`
- `test_logic.ps1`, `test_0721.ps1` — headless test scripts kept for future debugging, not needed for normal use

**Features confirmed working:**
- DatePicker greys out past dates and dates beyond +6 days (`DisplayDateStart`/`DisplayDateEnd`), matching CWA's actual data coverage boundaries
- Query button pulls real 3-hourly PoP (0-3 days out) or falls back to 12-hourly (4-6 days out) via [[weather-cwa-commute]]'s dataset IDs
- Max-risk-node methodology: reports the worst district's PoP per time block, not an average
- Commute windows that straddle a CWA time-block boundary (e.g. 17:30-18:40 crossing the 15:00-18:00/18:00-21:00 boundary) are shown as separate cards
- When CWA hasn't computed PoP yet for a block (raw value `"-"`), the card shows an explanatory note instead of silently showing nothing
- Picking a date auto-triggers the query (`DatePicker.SelectedDateChanged`) — no button click needed; the query button still exists for manual re-trigger. An initial query also fires on window open for today's date.
- Window uses `SizeToContent="Height"` (with `MaxHeight`/`MinHeight` and an internally-scrolling `ScrollViewer`) so it hugs the actual card content instead of leaving fixed blank space below short results

**Bugs hit and fixed during the build** (root causes now also recorded in [[weather-cwa-commute]] for reuse):
1. `Invoke-RestMethod` mis-decoded CWA's UTF-8 response as Latin-1 (mojibake) → silently zero results. Fixed with `WebClient.DownloadData` + manual `UTF8.GetString`.
2. Off-by-one in the day-range threshold: the "3-day" dataset actually covers day+0 through day+3, not day+2 — fixed threshold from `-le 2` to `-le 3`.
3. Desktop shortcut opened and closed instantly with no error and no log line at all (proving the script never even started) — root cause was PowerShell's default execution policy (`LocalMachine`/`CurrentUser` both `Undefined`, effectively Restricted for a freshly-spawned process outside an already-Bypass session). Fixed by adding `-ExecutionPolicy Bypass` to the shortcut's launch arguments.

**How to apply:** If asked to modify or debug this app, start by reading `app.ps1` directly — the file itself is the source of truth. This memory is a locator/summary, not a spec. If the app breaks again after a Windows update or similar, check `error.log` in the app folder first (the try/catch logs there), and check `Get-ExecutionPolicy -List` if the shortcut silently fails to open a window at all.
