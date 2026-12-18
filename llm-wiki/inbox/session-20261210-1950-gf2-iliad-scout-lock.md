---
title: GF2 12-10：中篇物資偵察、孤兒鎖教訓、晚輪 PVP 空轉
date: 2026-12-10
cwd: <CLAUDECODE-ROOT>
topics: [gf2, game-fix, semaphore, iliad-event, log-review]
status: raw
---

## §A 關鍵問題
`/game-fix --all gf2` 途中要判斷伊利昂之圍「中篇」物資該不該開 MissionSpe 第二槽（使用者條件：第 1 關與第 5 關收益有差就等第 5 關可打再更新），並用 `/game-log-review gf2` 查 12-10 兩輪。

## §B 結論・決策
- 12-10 14:12 實機偵察：中篇已開（12.10–12.30，入口「劇情5%、物資0%」），物資模式只有 AF-1-1 可打，AF-1-2 起上鎖；AF-1-1 特殊獎勵 50 個物品，作戰獎勵清單未載入。第 5 關打不開、無法比較 → 依使用者裁示不改 `GF2.py`，`MissionSpeEnter2_run` 維持 False。記於 `project/repeatable/game-automation/gf2/items/todo-f3-iliad-event-1120.md`。
- `todo-rename-limitevent-to-missionspe-1209` 已結案改名 `done-`（12-09 晚輪、12-10 早輪皆有 `MissionSpe Start/End`、無 NameError）。
- 12-10 log review：早輪 09:55:01→10:57:17＝62.3 分；晚輪 18:41:06→19:32:32＝51.4 分；晚輪為設計內（18:34 evening reset 清完成檔、18:39 觸發）。晚輪 MissionPVP 在早輪已打滿 3 場後仍空轉約 4.5 分（`GF2.py:1586-1601`，19:09–19:13 連 11 次 Button not found → `battle limit reached`），另立 `todo-missionpvp-evening-limit-reached-idle-loop-1210.md`；晚輪 EnterGame `laps=20`（約 6 分）併入既有 `todo-entergame-startgame-click-loop-launcher-stuck-1122.md` 證據。

## §C 長期事實
- GF2 一天兩輪：早輪＋18:34 evening reset 後的晚輪；scheduler 每 5 分 tick，Ankulua 幾乎每 5 分都被觸發又很快結束。
- Nikke 單輪常持鎖數小時，GF2 偵察要搶鎖窗口：先預建好單跑副本、啟動後排在鎖後等待（`Semaphore wait` 無 timeout）。
- 單跑偵察副本做法：目的資料夾要先確認不存在再複製（否則會巢狀成 `GF2SingleRun.sikuli\GF2.sikuli`），複製後檢查再改名。

## §D 踩雷
- 偵察單跑副本結尾只寫 `ExitAPP()`、沒寫 `common.Semaphore(semaphore_file, "release")` → 單跑結束後 `RemoteRun_lock.txt` 成孤兒，Nikke／Ankulua 被擋約 9 分鐘（14:14–14:23）→ 修法：副本 try 區塊結尾 ExitAPP 之後必須 release；發現孤兒鎖時確認遊戲已 ExitAPP 才刪鎖。
- `Copy-Item` 到已存在的目的資料夾 → 巢狀複製、改名失敗 → 修法：先 `Remove-Item` 目的地並驗證不存在再複製。
