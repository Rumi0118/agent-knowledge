---
name: game-sikulix-gf2
description: GF2.py（少女前線2追放 SikuliX 腳本）的函式層級 CODE INDEX 與專屬踩雷 KNOWLEDGE INDEX；改動或查找 GF2.py 某功能時先載入，不必重新爬梳整份腳本。
version: v0.1.1
---

# game-sikulix-gf2

## Loading

When this asset is loaded, before doing any work:

1. 本 asset 只管 `GF2.py` 這支腳本自身的程式碼知識（函式索引＋專屬踩雷）；系統背景見 `[[game-sikulix-index]]`，樣板圖重抓見 `game-fix` 的 `references/sop-template-recapture.md`。
2. Skim the `## KNOWLEDGE INDEX` below; open `KNOWLEDGE.md` for any item that matches the current task.
3. Use the `## CODE INDEX` below to jump straight to the relevant function in the source file instead of re-scanning the whole script.

## KNOWLEDGE INDEX

- `no-local-duplicate-functions-clean-migration` — GF2.py has no locally-redefined click helpers, unlike Nikke.py; still verify by scan, don't assume
- `gf2-migration-param-mapping` — legacy click helper → `pic_click` parameter mapping for GF2.py's 2026-07-20 migration
- `bare-call-without-prefix-or-import-bug` — GF2.py:596 had a bare unqualified call with no import/local def; latent NameError bug, fixed during migration
- `manual-task-toggle-block-not-a-diff-error` — bottom-of-file task-switch block is manually toggled by the user via comments; a diff there on first commit is expected, not corruption
- `unexplained-short-run-not-necessarily-a-bug` — a short run with no exception is not automatically a failure; check whether the next run completes normally before concluding

## CODE INDEX

Function-level index of `GF2.py` (source: `[[reference-asset-storage-path-game-sikulix-gf2-source]]`, currently 1400 lines). Line numbers point to the `def` line. Regenerate this table whenever functions are added/removed/moved — do not hand-patch individual line numbers after an unrelated edit shifts the file.

| Function | Line | Notes |
|---|---|---|
| `LoginCheck` | 57 |  |
| `EnterGame` | 66 | 2026-12-11 由 EnterGameNew2 晉升 |
| `GetRewardClick` | 115 |  |
| `DispatchPopupClose` | 121 |  |
| `DispatchScrollDiag` | 133 |  |
| `DispatchDialogLoop` | 141 |  |
| `FinishMission` | 171 |  |
| `FinishBattle` | 179 |  |
| `BackTitle` | 201 | global recovery entry point |
| `EnterPage` | 247 |  |
| `EnterRewardPage` | 260 |  |
| `EnterOperationsRoomPage` | 263 |  |
| `RebootIfStuck` | 267 |  |
| `OpsClaimNew` | 274 | 調度室領取 state flow，4 輪升級，取代 force break |
| `LivingRoom` | 316 | 2026-12-11 由 LivingRoomNew 晉升 |
| `LivingRoomDailyEnterNew` | 421 |  |
| `LivingRoomEnter` | 470 |  |
| `LivingRoomWater` | 485 | 2026-12-11 由 LivingRoomWaterNew5 晉升 |
| `Guild` | 630 |  |
| `MarketEnter` | 672 |  |
| `MarketEnterFree` | 679 |  |
| `BuyResult` | 707 |  |
| `MarketLivingRoom` | 722 |  |
| `MarketSingleBuy` | 736 |  |
| `MarketListBuyAll` | 745 |  |
| `Market` | 765 |  |
| `EventCoinSpendNew` | 775 |  |
| `MissionSpe` | 859 | limited-event handling |
| `read_number_by_image_matching` | 911 | OCR helper |
| `PVP_SlotDone` | 967 |  |
| `PVP_PickSlot` | 971 |  |
| `PVP_NumberOCR` | 988 | OCR helper |
| `MissionPVPEnter` | 1010 |  |
| `MissionPVPreflashList` | 1026 |  |
| `MissionPVP` | 1036 | contains the bare `WaitClickRandom(...)` call fixed at line 596, see `bare-call-without-prefix-or-import-bug` |
| `MissionPVPNew` | 1101 |  |
| `MissionPVPTail` | 1180 |  |
| `Mission` | 1194 |  |
| `GetRewardFar` | 1201 |  |
| `GetReward` | 1222 |  |
| `GetSpeEnergy` | 1247 |  |
| `BossWeekly` | 1276 |  |
| `PeakWeeklyEnter` | 1292 |  |
| `PeakWeekly` | 1300 |  |
| `PeakWeeklyEnterNew` | 1312 |  |
| `PeakWeeklyNew2` | 1321 |  |
| `PeakWeeklyNew` | 1334 |  |
| `ExitAPP` | 1339 |  |

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `README.md` — understand the intended outcome.
2. Check the personal LLM wiki for any prior caveat matching the current task.
3. Use the capabilities listed in this SKILL to reach the outcome.
4. Self-review against `README.md`'s goal-form bullets before declaring done.
5. If a new error or caveat surfaces that future runs should avoid, record it via `/wiki-save` to the personal LLM wiki instead of an asset-local file.
6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
7. Deliver only when the goal bullets are satisfied.
