---
title: ankulua-gf Mission 52 新隊 7/8 選隊確認（只截圖）與 10-20 log review
date: 2026-10-20
cwd: <LEGACY-BACKUP-REPO>
topics: [ankulua-gf, mission52, team-select, log-review]
status: raw
---

## §A 關鍵問題
Mission 52 改用新隊 7/8 後，第 8 隊被放到第 7 隊出場位置；加選隊確認檢查，並補做 10-20 的 log review。

## §B 結論・決策・解法
- 事實：2026-10-19 23:57 第 7 隊選隊畫面開成 tab 8 高亮＋「部署中」；使用者確認最終是左下=第 8 隊、右上空。成因未證實；「Team7.png 誤匹配 tab 8」已用離線 NCC 否定（Team7 44x72/Team8 46x69 為純數字白底裁圖，選取／未選取分數 0.905/0.976，無法區分）。
- 實作（`<DROPBOX-ROOT>\Game\Ankulua\GirlsFrontline\GirlsFrontlineMissionFunction.lua`）：`GFMissionTeamSelCheck(TeamIn)` 在 `GFMissionTeamIn` 的 `WaitClickRandom(TeamIn,3)` 之後呼叫；樣板 `image\Team7Sel.png`／`Team8Sel.png`（由 10-20 09:24 正常截圖 (8,148,120,176) 裁切，多 tab 相對亮度圖，離線同態 1.000／異態 0.735）。
- 使用者只授權「截圖檢查」：我先前版本含 wait(1) 與最多 3 次重點，被糾正後已改回只截圖（分數 ≤0.9 只存 `GFMissionTeamSelFail_<隊>`，不重點、不等待、回傳值不使用）。未實機驗證，需重載腳本。備份：該 session scratchpad `GirlsFrontlineMissionFunction.lua.bak_1020`。commit 8aad928（前版 bd24e8c）。
- `GFMissionRemainCheck` 回傳：88=戰鬥正常結束、89=異常離開（GFCancelSet 命中 Cancel 圖、CombatIcon、Desktop 等）、90=找到 MissionStartCombat。
- 10-20 review 結果與新／追加 item：[[ankulua-gf]]；items：`todo-changeteam-pos-click-error-since-1018.md`（新，ChangeTeamPOSClickError 10-10~10-17 為 0、10-18 10、10-20 24）、`todo-mission-white-long-run-and-teamclickfail-0919.md`（白圖 266 分離群場、Team7 Wait 失敗）、`todo-team-reassignment-1018.md`。commit a76a06c、053621e。

## §C 長期事實
- `Cancel2.png` 是「是否中斷計畫？」對話框的「取消」按鈕；10-20 18:16 白圖 Result 89 的截圖即此對話框。
- 使用者規則：唯讀查詢不用問；commit 是備份直接做（路徑限定 `ankulua-gf`，不 push）。

## §D 踩雷
- 授權範圍「加截圖檢查」→ 我擅自加了重點重試 → 使用者糾正 → 只做截圖，回報時要明講哪些是行為改動。
- 本機 Python 只是 Store stub（無 cv2/PIL）→ 圖像比對 → 用 PowerShell `Add-Type` C# NCC 自寫。
