---
title: GF（ankulua-gf）log review 第20～27輪：Nox 白屏空轉與裁示變化
date: 2026-12-01
cwd: <CLAUDECODE-ROOT>
topics: [ankulua-gf, game-log-review, nox-white-screen]
status: raw
---

## §A 關鍵問題
例行 `/game-log-review gf`（11-22～12-01）：追 GF 舊 Ankulua Lua 腳本的 Nox 白屏空轉（GFTitle→ExitGame→ExitGameFail 循環），並記錄每輪時間。

## §B 結論・決策・解法
- 白屏空轉每天佔大量時間：11-24 約 18h；11-25 13h 以上；11-30 05:05→12-01 13:12 連續約 32h（目前最長）。
- 離開空轉的方式有三種：BackToTitle 久等後自行回標題（612／360／172min）、Script Load（11-22、11-28 22:25、12-01 13:30／13:52）、手動重啟 Nox（10 月）。原因未知，不能說「已修復」。
- 裁示：11-20 使用者選「加偵測並自動重啟」（走 /game-fix，使用者說開始才動手）→ 11-22 選「先不動」→ 11-29 使用者說「先不動的裁示取消」，回到 11-20 的待辦（尚未動手，等使用者說開始）。
- 11-29 使用者明確糾正：只是要取消裁示時，不要自己去設計／讀腳本；做完記錄即停（記在 `ankulua-gf/items/todo-nox-white-screen-exitgamefail-since-1003-1855.md` 末段、PROCESS_LOG 續67）。
- 規則 7（11-24）：每輪 review 的時間記到 `ankulua-gf/items/todo-longterm-speedup-total-runtime.md`；規則 8（12-01）：掃描到歸屬其他專案的 item 要搬走（已把 `todo-scheduler-ankulua-retrigger-every-5min-1024.md` 搬到 `game-scheduler/items/`）。
- 專案文件：`<LEGACY-BACKUP-REPO>\project\repeatable\game-automation\ankulua-gf\`（STATE.md 第20～27輪列、runtime/PROCESS_LOG.md 續61～69）。

## §C 長期事實
- GF log 在 `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\GirlsFrontline_<Mon>_<DD>.txt`（新紀錄在最前、無 Start/End 標記）；Nox 重啟機制在 SikuliX 端 `Sikulix-new\Ankulua.sikuli\Ankulua.py` 的 `restartNox_inner()`（只在 Nox.exe 不在或 Ankulua 訊息異常時觸發）；Lua 內 `GFExitGame()` 在 `GirlsFrontline.lua:21`、`GFTitle()` 在 :124。
- 抽 log 做法：合併各日 log，grep `ExitGame Start|Script Load==|Round finish, Use|GetReward Start|BackToTitle, Use Time: [0-9]{3,}`，sort 後以 >25 分鐘間隔切段。

## §D 踩雷
- 取消一個「先不動」裁示 → 我自行讀 Lua／Ankulua.py 做偵測設計並問許可 → 使用者中斷兩次並要求只做取消。修法：只記錄裁示，不展開設計。
