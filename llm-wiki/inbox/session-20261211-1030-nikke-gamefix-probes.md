---
title: Nikke /game-fix --all 12-11：登入器「正在運行」修法與白天單跑探查結果
date: 2026-12-11
cwd: <LEGACY-BACKUP-REPO>
topics: [nikke, game-fix, sikulix, launcher, probe]
status: raw
---

## §A 關鍵問題
Nikke 排程早班（12-11 04:13）沒跑到 Nikke_End；逐項修 12-10/12-11 使用者回報的失敗（登入器卡「正在運行」、GetHeart 10x、週任務分頁、Hidden Badge Pass、應援），並確保每日排程不被測試影響。

## §B 結論・決策・解法
- 登入器顯示「正在運行」會無限迴圈：`EnterGameLauncherNew` 最後的 while 迴圈，每次 Retry 後加 `LauncherCloseNew()`（右鍵工作列圖示→結束），再 `RunCMD` 重開。不加時間門檻。使用者裁示原話：「能夠成功點擊／能夠完整跑完／在成功跑完的前提下減少運作時間」。檔案：`<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\Nikke.sikuli\Nikke.py`。simply-check 第二版 yes（我自加的 15 分鐘門檻被擋回，已還原）。
- probe13 實測（12-11 09:39 起，408 秒）：第一次 `LauncherCloseNew_Fail`、第二次 `_Done`，走到 `StartNikkeLauncherEnter`。尚未排程驗證；第一次關閉失敗原因（兩個工作列圖示）待查。
- GetHeart 入口（probe14，12-11 10:07–10:15）：四個入口樣板白天都找得到、進得了諮詢名單（10/10），樣板沒壞。修法重點在程式：`FrontlineBaseGetHeartEnterList`（:938）四步結果被忽略且永遠回 True；`FailStreakBreak` 以次數收手違反規則 10/19，要改成復原重試的 state flow。
- 週任務（probe15，10:22）：任務視窗四分頁＝每日／週任務／主線任務／成就；`GetDailyMissionAchievement`（:1701）只在預設每日分頁按一次全部領取，其他分頁從未切過。
- Hidden Badge Pass（probe15）：連點橫幅 6 次，打開的全是同一個聖誕 Mission Pass（任務分頁右上有紅點），沒輪到 Hidden Badge Pass，要先讓橫幅停在該張，不能用固定次數撞。
- 應援（champion cheer）：需要有可選擇的冠軍賽畫面才能驗，本輪未探；guard 在 Nikke.py ~:1420 尚未 live 驗證。
- 排程器由使用者 08:57 手動暫停，不得替他恢復。
- 探查工具：scratchpad `run_probe2.sh Nikke_Start CODEFILE`（插入 #SINGLERUN→啟動 `SKL\Nikke.bat`→還原後 `cmp`→等 java 結束）；程式碼要以 `finally: ExitAPP()` 收尾；收尾必做 ExitAPP→放鎖→SINGLERUN 計數 0→刪 `Detail\*_P15_*` 測試截圖。

## §C 長期事實
- 鎖檔：`<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\RemoteRun_lock.txt`（Ankulua／GF2／Nikke 共用）；log：同資料夾 `Nikke_YYYY-MM-DD_Log.txt`（最新在上），截圖在 `Detail\`。
- 規則出處：game-fix SKILL 規則 6/7/10/18/19；item 位於 `project\repeatable\game-automation\nikke\items\`（含 launcher-running-state、getheart-consult、weekly-mission-tab、hidden-badge-pass）；運作細節寫在 `nikke\runtime\OPERATION-DETAILS.md`。
- 待做：GetDailyMissionAchievementNew（依分頁逐個領）、GetHeart XxxNew state flow、Hidden Badge Pass 版型探查、應援 live 驗證。

## §D 踩雷
- 開探查腳本用 ExitAPP 開頭 → 遠端狀態不明時 ExitAPP 失敗並觸發 RebootRemote → 白白浪費約 10 分鐘 → 探查開頭不要 ExitAPP，先看畫面。
- 把逾時「跳過」改成 `while True` 無限重試 → 拿掉了「卡住一定時間→ExitAPP 重開」出口，排程卡 2 小時 44 分 → 改回並保留重開出口（規則 10 增補，12-11 使用者：「原本卡住一定時間不是會重開機然後繼續」）。
- 自加「15 分鐘」門檻 → simply-check 擋下（12-04 已移除過類似 15 分鐘 ExitAPP，因含遊戲啟動時間會誤重開遠端機）→ 刪掉門檻，改以「Retry 後關閉登入器」處理。
