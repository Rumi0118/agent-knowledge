---
title: PokeCard 10-20 手動 run 的 game-log-review（EBSP 第二次實跑、領取 fail 行第二次樣本）與新版 review 流程
date: 2026-10-20
cwd: <LEGACY-BACKUP-REPO>\project\repeatable\game-automation\pokecard
topics: [pokecard, game-log-review, enter-battle, daily-claim, sikulix]
status: raw
---

## §A 關鍵問題
`/game-log-review pokecard`：檢查 10-20 15:12→17:21 使用者手動 run（selfPVP＋每日任務＋RunPool），把事實記進 pokecard 的 items／STATE／PROCESS_LOG，不改程式。

## §B 結論・決策・解法
- 整輪 129:22 乾淨結束（鎖檔已刪）；`Exception`／`RebootRemote`／`WhileForceBreak`／`home timeout`／`CRD gone`／`Enter_PVP fail`／`BattleReturn timeout` 皆 0。selfPVP 兩帳號 5/5 約 41:51（10-19 約 47 分）、friend_click 約 30 分、`Reboot.bat` 5:25、RunPool 兩帳號各 99/50。
- `Enter_battle` 失敗：selfPVP 階段 14 次（步驟① 8、步驟② 6）＝`EBSP` 14 張；RunPool 階段 9 次＝主 log `Enter_battle FAIL` 9。已開 12 張截圖：`EBSP` 5 張（首頁、對戰分頁載入畫面、空白頁±載入圈、另一窗在私人房／標題畫面），沒有一張是選取樣式主頁；`BTpre` 2 張都停在 AI 牌組列表頁；`BTpost` 1 張是首頁加載入圈。與 10-19 同型，成因無證據。
- 每日領取：Detail log 有 gift 2／track 7／mail 7 的 fail 行，但兩窗畫面顯示「已獲得所有報酬」、禮物盒皆空（第二次樣本），入帳無畫面證據。
- 程式碼自 10-19 起未變（遊戲 repo `PokeCard.py` mtime 10-19 15:41，HEAD `7e97299`，`EBSP` 診斷為未 commit WIP），所以是再現，不是修法驗證。
- 記錄 commit：`169a027`、其後一個補充 commit（workflow-backup，未 push）。item：`project/repeatable/game-automation/pokecard/items/todo-run-20261020-selfpvp-daily-runpool-second-ebsp-sample.md`；另追加四個既有 item（三個領取、`todo-enterbattle-fail-step-classification-20261017.md`）。
- 10-20 之後 `/game-log-review` 的新版規則（使用者 2026-10-20 裁示）：查到問題當場寫進 item，追加節固定 `事實／不能說／待裁示` 三段；需裁示的事只寫進 `待裁示`，review 不逐項詢問使用者，回報只列 item 連結與一句話標題。
- 同日 22:58 重跑 review：17:21 後沒有新 run，只補看截圖並把追加段改成三段式。
- 相關：[[game-automation-system]]

## §C 長期事實
- PokeCard 主 log 在 `Ankulua\0AutoLog\PokeCard_<date>_Log.txt`（最新在上），step 級在 `Detail\`；`game-log-query.ps1` 不認 PokeCard 的標記，要手動解析。
- 主 log 的 `Enter_battle FAIL` 只計 RunPool 路徑；selfPVP 路徑的失敗只在 detail log（步驟② `pvp_s1_ready_wanfa.png`、步驟① `1778119210457.png` 的 Not Found）與 `*EBSP.png` 截圖。
- 截圖是全螢幕、左右兩個 MuMu 視窗，哪個是哪個帳號只是假設。
- 已裁示為刻意：RunPool 循序執行、selfPVP 後無條件 `RebootRemote()`。

## §D 踩雷
- 用 `tac | grep -n | head` 看流程標記 → 誤以為 `friend_click`／`daily_get` 缺漏 → 改用 `sed` 直接讀該行範圍確認。
- 在主 log grep 領取 fail 行 → 0 筆 → 這些行只在 detail log。
- 在 workflow-backup 多 session 共用 index：commit 前先 `git diff --stat -- <pathspec>` 確認只有自己的內容，並用 pathspec commit。
