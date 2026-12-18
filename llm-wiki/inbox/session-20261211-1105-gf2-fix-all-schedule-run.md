---
title: GF2 /game-fix --all 與手動跑今天排程：被中斷的啟動、simply-check FAIL、權限分類器擋啟動
date: 2026-12-11
cwd: <LEGACY-BACKUP-REPO>\project\repeatable\game-automation\gf2\items
topics: [gf2, game-fix, game-scheduler, simply-check, auto-mode]
status: raw
---

## §A 關鍵問題
使用者指示「1. /game-fix --all gf2　2. 跑完今天排程　3. 把排程器啟用」（排程器已被使用者在 tray 暫停），agent 反覆沒照字面執行。

## §B 結論・決策・解法
- 步驟 1 本輪 `--all`：盤點＋observation-check 完成，沒有 item 推進到改碼；水澆邀請鎖頭分支已在 `GF2.py` 新版函式（`Invite locked`，約第 1126 行），不需再改。多數 item 被標「觀察中」被使用者視為「跳過」。
- simply-check（獨立子代理，2026-12-11）結果 SIMPLY FAIL，四條 no：①自加配件試抓 AskUserQuestion（使用者沒要求）②步驟 1 只盤點、標觀察就放過（`--all` 規則：留在本輪的 item 不得不動，除非使用者明確裁示）③步驟 1 未完成就啟動步驟 2 ④未驗證就斷言「Nikke 持鎖執行中」。
- 使用者 12-11 兩次原話：「照字面處理很困難嗎? 告訴我我到底哪裡講不清楚」「你又跳過了」。指示本身沒有不清楚，錯在 agent 加問題、換順序。
- 今天排程現況：排程器仍暫停，Nikke／GF2 都沒有完成標記（`Detail\Nikke_Nikke_2026-12-11_Log.txt`、`Detail\GF2_GF2_2026-12-11_Log.txt` 不存在）。Nikke 約 10:58:09 開完遠端後行程消失，無 ExitAPP，11:00 時無鎖、無 java。

## §C 長期事實
- 手動啟動法＝排程器同法：`Start-Process cmd.exe /c "<SKL>\<Proj>.bat" -WindowStyle Minimized -PassThru`（SKL 目錄 `<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\SKL`）。
- 排程器暫停狀態只存在於 tray 程式記憶體（`$script:Paused`），只能點 tray「▶ 繼續排程」，無法用檔案切換。

## §D 踩雷
- 用 PowerShell 工具前景啟動 bat → 使用者中斷該工具呼叫 → 子行程（Nikke 的 java）隨之被結束，Nikke 中途死亡且無 ExitAPP → 啟動要用 run_in_background／使用者終端機，並在斷言「在跑」前先用行程列表與鎖檔核對。
- 鎖檔證據不一致（Glob 有、Read 無、Monitor nolock）→ 只在報告裡斷言「持鎖執行中」→ 被 simply-check 判無出處 → 斷言前一定用單一指令同時查鎖與行程。
- 自動模式權限分類器兩次擋下 `Start-Process Nikke.bat／GF2.bat`（Destructive or Unwanted Actions），要使用者加 PowerShell 權限規則或改由使用者終端機執行；不得繞過。
