---
title: Nikke 遠端重開後前置條件修法（RemotePrepNew）與 game-fix 提問前審核
date: 2026-12-01
cwd: <CLAUDECODE-ROOT>
topics: [nikke, game-fix, sikulix, remote-desktop, scheduler]
status: raw
---

## §A 關鍵問題
`/game-fix --all nikke`：遠端筆電重開後，單跑停在 EnterGame（launcher 沒啟動、視窗被蓋住），BackTitle 15 分鐘逾時；順帶處理 GF2 console 視窗蓋住 Nikke 畫面、以及 game-fix 提問前沒審核修法。

## §B 結論・決策・解法
- 新增共用函式 `utility.RemotePrepNew()`（`Sikulix-new\libs\utility.sikuli\utility.py`，使用者裁示「新建函式在 utility」）：最小化 Edge → 點桌面對焦 → 點遠端搜尋圖示 → 輸入法不是英文就按 Shift → Esc。接在 `Nikke.py EnterGame()` launcher 迴圈、`RunCMD` 之前。樣板：`RemoteEdgeMin.png`、`RemoteTaskbarSearch.png`、`RemoteImeEn.png`。
- 2026-12-01 16:19 測試：先切成中文輸入法，log 出現 `Edge minimized`、`IME toggled to EN`，`RunCMD("notepad")` 開出記事本；16:21–16:24 接入 EnterGame 後單跑 EnterGame→ExitAPP 通過（該次 Edge／輸入法本來正常，兩個分支各自在 16:19 驗證，未端到端同時重現）。觀察期 0/5，首次排程日 2026-12-02。
- GF2 的 console 視窗蓋住 Nikke（11-20 SimNew、12-01 PVPchampion 失敗）：依使用者選的「改排程器」，`game-scheduler.ps1` 的 `Invoke-Bat` 視窗樣式 Ankulua 以外由 `Normal` 改 `Minimized`。常駐排程器行程（PID 24124、18464）未重啟，尚未生效；已通知 Game scheduler session。
- game-fix 規則：積極度通則時點改為「開工前、每次 AskUserQuestion 提問前、收尾前」（由 Game fix session 完成，simply-check 第 2 輪通過）；舊 14 併入 8(c)、舊 17 併入 13。記錄見 `game-automation\game-fix\items\todo-ask-before-initiative-audit-of-fix-20261201.md`。
- 今日排程耗時：早班 04:14–06:28（約 134 分）、晚班 19:32–21:18（約 107 分），記在 `nikke\items\todo-2026-11-16-runtime-speedup-longterm.md`。
- 另開 item：`todo-2026-12-01-remoteprepnew-no-log-when-nothing-to-do.md`（沒事可做時不留 log，觀察期看不出有沒有跑）。

## §C 長期事實
- `utility.RunCMD` 的樣板 `1734311968999.png` 是遠端工作列搜尋（放大鏡）圖示，指令打進 Windows 搜尋框執行，不需要 CMD 視窗。舊說法「RunCMD 依賴 CMD 視窗、2026-08-14 決定不修」已在 wiki `game-automation-system.md` 加更正註記。
- 遠端重開後的真正前置條件：輸入法要英文、Edge（重開後自動最大化啟動）不能蓋住 launcher／遊戲視窗；CRD 第一次點擊只是對焦。
- 本機工作列（y≈1060）有長得像的圖示（搜尋 (72,1059)、英、終端機 (955,1059)），影像比對一律限定在遠端畫面的 Region。
- 遠端沒有遊戲視窗時 `ExitAPP()` 會讓遠端重開。

## §D 踩雷
- 用整張畫面比對 `RunCMD` 樣板 → 本機工作列的相似圖示也命中，CMD 存在檢查永遠為 True → 限定 Region 後仍為 True，才打開樣板發現它是搜尋圖示 → 整個改寫，不做 CMD 邏輯。
- 提問前沒用 /initiative 審核自己的修法 → 拿「遠端缺 CMD 視窗」的錯誤說法去問使用者 → 實測後才更正；現在規則要求每次提問前重讀 /initiative（壓縮後系統附回的 game-fix 是載入當時舊版，不能憑記憶）。
- 用 Python 腳本改檔 → `python` 在這台機器是 stub，靜默無作用 → 改用 Edit 或 PowerShell。
