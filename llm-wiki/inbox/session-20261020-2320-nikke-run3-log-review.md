---
title: Nikke 10-20 run3 log review 與 /game-log-review 改為「當場記 item、不問裁示」
date: 2026-10-20
cwd: <LEGACY-BACKUP-REPO>
topics: [nikke, game-log-review, sikulix, workflow]
status: raw
---

## §A 關鍵問題
10-20 當天 Nikke 第 3 輪（run3）跑完後用 `/game-log-review NIKKE` 檢查，並把 `/game-log-review` 流程改成「檢查到問題就先記進 item，裁示事項留在 item 的 `待裁示`，review 當下不逐項詢問」。

## §B 結論・決策・解法
- `/game-log-review` 流程修改已 commit：`c522c7c`（workflow-backup，未 push）。新規則：每個 item 追加節固定三段 `事實` / `不能說` / `待裁示`；需要裁示的事只寫進 `待裁示`，等使用者之後說要處理該 item 才問。檔案：`commands/game-log-review.md`。
- run2 write-back 為 `7688be0`；run3 write-back 為 `063446a`（7 個檔案、99 行新增、2 行刪除，pathspec commit、未 push）。路徑皆在 `<LEGACY-BACKUP-REPO>\project\repeatable\game-automation\nikke\`。
- 10-20 run3（18:39:02～20:30:06）乾淨結束：Failed 31、Exception 0、無 `WhileForceBreak`；當天 3 輪都乾淨結束。
- run3 寫進 item 的五個症狀（各自分開記，不合併成單一因果）：
  - GetHeart（`items/todo-frontlinebasegetheart-finish-never-increments-loop-exhausts-cap.md`）：兩次呼叫都從計數檔 9 起，共 24 次連續 `PeopleCheck fail`（各 12 次，等於 `finish+3` 上限），`FailStreakBreak` 於 18:51:53 與 18:58:35，約 13.7 分鐘，該窗口無截圖。
  - FinishBattle（`items/todo-2026-10-08-finishbattle-100-cap-0531-0542.md`）：run3 同款「增益效果」對話框 19:34:59～19:35:21 出現，但 `FinishBattle` 於 19:36:45 正常離開，是 run2 撞 100 上限的反例；誰關掉對話框不明。
  - RecycleRoom（`items/todo-2026-10-20-recycleroom-1753454920453-failed-x10.md`）：19:02 截圖為好友對話框蓋在大廳；當天 `1753454920453` 共 14 次 Failed（run1 10／run2 2／run3 2）。
  - BalalinkPostClick（`items/todo-balalinkpostclick-15min-timeout-visited-stuck.md`）：正常結束約 8 分鐘；`visited` 在 20:25:19～20:29:16 停在 4；`1778040700414` Failed 11 次、Found 3 次；3 張截圖中 1 張為 lightbox。
  - PVPchampion（`items/todo-pvpchampion-fail-0831-f11.md`）：當天 6 張 `PVPchampion Fai` 截圖、無任何 `PVPchampion_Complete`；已開 2 張截圖顯示「結束」橫幅。
- 各 item 的 `待裁示`（尚未問使用者）：版面偏移處理、`EnterList` pic_click 檢查、`FinishBattle` 增益對話框處理、GetHeart 上限與診斷截圖、刪除舊 GetHeart 函式、Balalink 內層迴圈 timeout、遊戲 repo（`Nikke.py` 與新圖）commit。
- 另有一項待使用者決定：`commands/game-log-review.md` 的邊界句「不自動 commit」與使用者 memory 規則（workflow-backup commit 只是備份、直接做）衝突，未改。
- 相關既有頁面：見 [[game-automation-system]]。

## §C 長期事實
- 主 log `0AutoLog\Nikke_<date>_Log.txt` 為最新在最上；沒有 Found／Not Found 行。完整 log 在 `0AutoLog\Detail\Nikke_<date>_Log.txt`，截圖為 `Detail\HHMMSS_<template>.p.png`（`method="exist"` 探測不留截圖）。
- `FrontlineBaseGetHeartNew`（`Nikke.py:575-612`）出口：`finish>=10`→`CountReached`；`fail_streak >= finish+3`→`FailStreakBreak`；`runtime>12`→`WhileForceBreak`；計數檔 `FrontlineBaseGetHeartCount` 另有每日 lock。
- `PVPchampionCheck`（`Nikke.py:781-802`）：`exist` 檢查 `1754296496001`（similar 0.90）為 false 才 `CapturePic("..._PVPchampion Fail")`，true 才印 `PVPchampion_Complete`。
- `BalalinkPostClick`（`Nikke.py:1224-1331`）的 15 分鐘 timeout 只在外層 while 開頭（`:1262`）檢查；內層 `for m in matches` 不檢查，且忽略 `pic_click("1778040700414.png", sec=10, method="wait")` 的回傳。
- 本機沒有 Python；git 會有 LF→CRLF 警告（無害）。

## §D 踩雷
- 一次用單一大型 heredoc 對 5 個檔案 append → bash 報 `unexpected EOF while looking for matching '''`、完全沒寫入（用 `grep -c` 確認）→ 改成每段用 Write 工具寫到 scratchpad，再逐一 `cat >>` append。
- 多個 session 共用 workflow-backup 的 git index，working tree 常有別的 session 的半成品 → 直接 `git add -A`／commit 會把別人的未完成檔案一起帶走 → 先 diff 確認，只用 pathspec 精準 add／commit，不 push。
- `game-log-query` 只看本機 `0AutoLog`（約保留 2 天），超過天數不報錯而是靜默漏掉 → 查封存日要直接讀 NAS `<NAS-SMB>\OldData\00 Old Game Log\Record\`（Detail 在 `Record\Detail\`）。
