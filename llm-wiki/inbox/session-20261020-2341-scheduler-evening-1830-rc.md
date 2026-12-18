---
title: game-scheduler 晚間第二輪改 18:30、單一物理檔 junction、Pokecard RC 逾時
date: 2026-10-20
cwd: <CLAUDECODE-ROOT>
topics: [game-scheduler, evening-reset, junction, remote-control]
status: raw
---

## §A 關鍵問題

(1) game-scheduler.ps1 repo 版與部署版分岔，只想留一份；(2) 晚間第二輪 21:00~24:00 佔住螢幕，要改到通勤時段 18:30；(3) 手機 Remote Control 看不到 Pokecard session。

## §B 結論・決策・解法

- 分岔方向與使用者前提相反：部署版（`<DROPBOX-ROOT>\Game\game-scheduler\`）是 v1.4.0（2026-08-30），repo 版較舊。B7 先把 ps1/CHANGELOG/README 從部署版同步回 repo（commit b23ea54）。
- B7b：`work-script/game-scheduler/` 改為 NTFS junction → 部署目錄，只剩一份物理檔案；git 續追蹤 5 個檔，加 `.gitignore` 規則（37bfb3a）與 `skip-worktree` 護欄。細節見 `project/repeatable/game-automation/game-scheduler/runtime/RESUME.md` B7b 段。
- B8（2026-10-16）：`SKILL.md` `Invoke-Tick` 晚間 reset 條件 `$hour -ge 21` → `TimeOfDay -ge 18:30`，`deploy.ps1` 部署（PID 2420），文件同步 commit 7501ed2、驗證 commit 1ea39fb。
- B8 實測通過：scheduler log `18:32:35` Nikke/GF2 `evening reset: cleared done signal (local+NAS)`，`18:37:34/35` Triggered Nikke(19848)/GF2(13852)。
- 18:30 觸發後實際跑起來被共用鎖排隊：Nikke 18:37 觸發，PokeCard 約 16:45–20:44、GF2 20:46–21:37 先佔鎖，Nikke 21:37 才開跑（預估 23:45~00:00 結束）。提早到 18:30 不代表螢幕被佔用時間縮短，仍受 PokeCard 約 4 小時執行時間影響；未查 PokeCard 為何跑 4 小時。
- Pokecard RC：2026-10-17 22:52:27 開啟逾時（22:53:27 `Remote Control connect timed out`），連線 22:53:40 才 ready（晚 13 秒）被丟棄；23:00:25 重試 15 秒連上，網址 `https://claude.ai/code/session_01TQzQSY1HUWs6bwMZN7YdwP`。

## §C 長期事實

- 部署流程：改 `SKILL.md` → `deploy.ps1`（需看到「=== 部署完成 ===」）→ ps1；`deploy.ps1` 會重啟排程器，`$script:EveningResetDate` 歸零，當日已過 18:30 重啟會再重置一次。
- 桌面版 Claude 的 RC 事件 log：`<USER-HOME>\AppData\Local\Claude\Logs\main.log`（`Enabling remote control`、`Failed to toggle`、`Late Remote Control connect`）；`%APPDATA%\Claude\logs` 是舊的（停在 2026-08）。
- `[[game-automation-system]]` 已同步 18:30。

## §D 踩雷

- RC 開啟 → 桌面版 60 秒內沒連上就報 `couldn't connect` → 連線晚到會被 `Late Remote Control connect ... disconnecting` 丟棄；桌面版有記憶體壓力警告（CliGovernor）時容易發生 → 稍後 Try again，通常 15 秒內成功。
- 管理端 `list_sessions` 顯示 `remoteControlState: on` ≠ claude.ai 端真的看得到；判斷要看 main.log 有沒有該 session 的 `Remote control enabled` 事件。
- 用 Python 在 Bash heredoc 改檔，若 `python` 是 Windows Store 殼會無聲失敗（exit 0 但沒改）→ 改用 sed 並用 `git diff --cached --stat` 確認。
- `git update-index --cacheinfo` 只 stage 自己的 hunk（HEAD 內容 + 自己的改動）可避開同檔其他 session 的未提交變更被一起 commit。
