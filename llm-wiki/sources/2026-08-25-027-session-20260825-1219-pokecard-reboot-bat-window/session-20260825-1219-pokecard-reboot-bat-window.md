---
title: PokeCard BackTitle RebootRemote 重開 NB + bat CMD 視窗常駐未落地
date: 2026-08-25
cwd: <CLAUDECODE-ROOT>
topics: [pokecard, game-scheduler, reboot-remote, bat-window]
status: raw
---

## §A 關鍵問題

找出誰把遠端 NB（ASUS-BX303U）重開機，並確認 game scheduler bat 視窗「常駐」宣稱已做但實際未落地。

---

## §B 結論・決策・解法

**NB 重開機元凶：PokeCard.py `BackTitle()` → `utility.RebootRemote()`**

- 程式碼位置：`<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCard.sikuli\PokeCard.py:296-304`
- 觸發條件：遊戲畫面 15 分鐘回不到主畫面（BackTitle timeout），且 `RunningCheck()` 確認遊戲視窗消失
- 最多觸發 3 次（`reboot_count > 3` → `STATUS_EXIT` 放棄重試）
- Log 確認特徵：`BackTitle WhileForceBreak_Reboot #1`（或 #2、#3）
- Log 位置：`<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\PokeCard_<date>_Log.txt`

**bat CMD 視窗為何看起來「背景跑」**

- bat → runsikulix.cmd → java（全程同步呼叫，無 `start`）
- java 跑的時候 CMD 視窗確實在（如 GF2 截圖所示）
- java 結束後 CMD 立刻消失（bat 有 `exit /b`，無 `pause`）
- 看不到視窗 = java 早期崩潰退出，或使用者找不到視窗，不代表是「背景跑」

**bat 常駐「兩天前做好了」— 實際未落地**

- git log 查無任何 `pause` / `/k` 相關 commit（最近 3 天 bat 無任何變更）
- 現在 PokeCard.bat 仍是：`runsikulix.cmd -r ..\PokeCard.sikuli` → `exit /b`
- 應有的修改（尚未做）：在 `exit /b` 前加 `pause`，讓 CMD 在 java 結束後停住供確認

**game-scheduler 視窗政策（設計如此）**

- 開機捷徑：`powershell.exe -WindowStyle Hidden`，scheduler 本身無視窗
- Ankulua：`WindowStyle Hidden`（每 5 分鐘觸發，視窗太頻繁）
- Nikke / GF2 / Bahamut / PokeCard：`WindowStyle Normal`（有 CMD 視窗，方便確認 + 手動終止）

---

## §C 長期事實

- PokeCard `reboot_count` 是 per-session in-memory 計數器，每次 java 重啟歸零，不持久化
- `BackTitle` 除了 RebootRemote 路線，還有 `region=None` → 下一輪走 `EnterGame` 重啟遊戲（重啟 MuMu 視窗，非重開機）；兩條路由 `reboot_count` 判斷
- PokeCard 僅手動觸發（tray 選單），不在自動 tick 內；見 [[Game Automation System]]

---

## §D 踩雷

**宣稱完成但未 commit → 下次 session 查不到**
觸發：「前兩天叫你做 bat 常駐，你說做好了」→ 實際 git log 查無任何相關 commit，bat 檔內容無 pause → 原因推測：當時改了本機但沒有 git add / commit / deploy
修法：功能變更完成後必須立即 commit + push，不能只改本機就說「做好了」

**BackTitle 卡住 → 連環 RebootRemote（最多 3 次）**
觸發：遊戲畫面長期卡死（MuMu 崩潰、網路中斷等）→ BackTitle timeout → RunningCheck fail → RebootRemote
現象：NB 在使用者不知情下重開機
修法：查 PokeCard log 找 `BackTitle WhileForceBreak_Reboot #N`，確認根因是 MuMu/遊戲崩潰而非腳本 bug
