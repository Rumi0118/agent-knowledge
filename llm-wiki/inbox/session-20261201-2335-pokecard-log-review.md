---
title: PokeCard 2026-12-01 /game-log-review（審 11-30 遊戲日）與新增規則 8（item 歸屬搬移）
date: 2026-12-01
cwd: <LEGACY-BACKUP-REPO>\project\repeatable\game-automation\pokecard
topics: [pokecard, game-log-review, game-fix, item-ownership]
status: raw
---

## §A 關鍵問題
對 PokeCard 做例行 `/game-log-review`（只審 log、記錄、不改程式碼），並套用使用者 2026-12-01 新增的規則：log review 與 game-fix 掃到歸屬其他專案的 item，要搬到負責專案的 `items/`。

## §B 結論・決策・解法
- 11-30 遊戲日（17:19:06→19:24:04，手動觸發）`GREEN LIGHT`，兩帳號每日任務收完；整輪約 125 分，低於基線 full_run p25（129 分）但只差約 4 分；SelfPVP 5/5 約 54–56.5 分、`DRv2 total_claims=4`×2、limit 無活動走 skip。
- 獨立事件（各自記 item，互不假設因果）：
  - 包裹滑動：a2 第 2 次成功、a1 三種拖法失敗 → 19:11:15 `ExitAPP` → `EnterGame OPEN` 134 s（19:14:33），重啟後 friend_click／daily_get／mail_receive 重做；累計成功 11／失敗 14。
  - `1794220000003` wait-Failed ×1（19:11:49，`BackTitle recover: close window` 後約 31 s）。
  - `MailOkDismissNew` live 命中 ×2（a2 19:05:07 score 0.91、a1 19:05:59 score 0.90，皆 `still=0`）；OK 框內容未看過畫面。
  - friend_click 約 42.2 分（18:13:31→18:55:44），高於基線 28–37 分（前三輪 34.6／33／36）；原因未查證。
- 晉升追蹤：11-30 有 pack 復原，依 11-26 慣例不計入也不歸零；`MailPackSwipeNew` 維持 0、`MailOkDismissNew` 維持 1。
- 規則 8 執行：`done-scheduler-launch-native-lib-collision-20261106.md` 從 pokecard 搬到 game-scheduler 專案 `items/`（根因在共用 `SKL\runsikulix.cmd`，非 PokeCard.py）；`STATE.md` 兩處連結已改。
- 本次 review 約 10 分（23:21:14→約 23:31），已記入 `pokecard\items\todo-longterm-total-runtime-reduction.md`「review 跑的時間」；沒給修法，所以沒跑 simply-check。
- 規則 8 原話出處：使用者 2026-12-01「log review 和 game fix 我希望都做一件事，就是把掃描到歸屬其他專案的item就搬移到負責專案去」，已在 skill `game-log-review` 第 8 條。

## §C 長期事實
- PokeCard log 最新行在檔案最上方，需 `tac` 才是時間順序；遊戲日 14:00 換日，`DayChanged` 會截斷進行中的輪次。
- PokeCard 無排程，皆手動觸發；MAIN 流程：無 `daily_reward` 標記 → `RunSelfPVP(5)` 再 `RunPool(limit,50)`；有標記 → `RunPoolNew random 20`。
- 舊 log 與 `Detail\` 截圖在 `<NAS-SMB>\OldData\00 Old Game Log\Record\`；整個 `Detail` 列表會逾時，要用有針對性的 glob。
- 專案根：`<LEGACY-BACKUP-REPO>\project\repeatable\game-automation\pokecard\`；同層專案：ankulua-gf、game-fix、game-scheduler、gf2、nikke。

## §D 踩雷
- 在 Bash 用 python heredoc 改檔 → 靜默沒做事 → 這台沒裝 python；改用 Edit，或 `cat >> file <<'EOF'` 追加。
- 對 NAS `Detail` 做完整列表 → 逾時 → 改用帶日期／檔名樣式的 glob。
- 在 Bash 用 `cd` 後 primary working directory 會被改成該目錄 → 之後相對路徑基準改變 → 一律用絕對路徑。
