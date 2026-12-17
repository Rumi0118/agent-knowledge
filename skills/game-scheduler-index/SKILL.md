---
name: game-scheduler-index
description: 修改 game-scheduler.ps1 前的入口索引——觸發規則表、關鍵路徑、改版流程、tray 選單說明。開始動 game-scheduler 前先讀這份。
license: MIT
version: v1.0.2
metadata:
  hermes:
    tags: [game-scheduler, game-automation, index, schedule, nikke, gf2, ankulua, bahamut]
    category: dev
    related_skills: [game-sikulix-index, game-log-bridge]
---

## Loading

When this asset is loaded, before doing any work:

1. Read `README.md` to confirm what "done" looks like.
2. If the current task conflicts with README, stop and clarify with the user before proceeding.

This block runs at load time — it is the self-check that binds every session to README before any action is taken.

---

# game-scheduler-index

> **用途：修改 game-scheduler.ps1 前查閱，快速確認觸發規則與部署流程。**  
> 這份 SKILL 是索引，不是 SOP——腳本邏輯看 SKILL.md 本體，部署用 deploy.ps1。

## 角色與架構

| 項目 | 說明 |
|---|---|
| 種類 | WinForms NotifyIcon 工具列常駐 tray app |
| 觸發頻率 | 每 5 分鐘自動 tick（`$IntervalMin = 5`）（啟動後 5 秒跑第一次） |
| 執行方式 | 呼叫 `.bat`（`Start-Process cmd /c bat` 非阻塞），不等腳本結束 |
| 持鎖上限（v1.5.0） | Nikke 240 分、GF2 150 分超過 → 只停該遊戲、重開遠端筆電、放鎖；原「hour < 4 自動 skip」已取消。細節見專案 AGENT.md |
| 每日 04:00 清理（v1.4.3） | 04 時第一輪：Stop-GameScripts（停 java、放鎖）→ 觸發 RemoteReboot（SikuliX 重開遠端筆電、自己持鎖），該輪不觸發其他遊戲；磁碟標記 `Detailgame-scheduler_cleanup_<日期>.txt`。細節見專案 AGENT.md |
| semaphore | scheduler 不判斷鎖；`Invoke-Bat` 只檢查同專案是否已在跑（`skip: already running`），螢幕鎖由各腳本自己 `Semaphore` wait/lock（v1.4.0 起） |

## 觸發規則

| 遊戲 | reset_hour | 第一輪條件 | 第二輪（時間 ≥ 17:30，2026-12-15 起；2026-10-16 起為 18:30，原 hour ≥ 21） |
|---|---|---|---|
| Ankulua | — | 每輪都觸發（無 finish sem 判斷） | 無（每輪都觸發） |
| Bahamut | 0 | finish sem 不存在 | 無 |
| Nikke | 4 | finish sem 不存在 | ✅ 17:30 起每天一次清除 finish sem，下輪自然重觸發 |
| GF2 | 5 | finish sem 不存在 | ✅ 17:30 起每天一次清除 finish sem，下輪自然重觸發 |
| PokeCard | — | 平常手動觸發（tray 選單）；凌晨 01 時當天 daily_reward 完成記號不存在才補跑（2026-12-15 起） | 無 |
| RemoteReboot | — | 只由 04:00 清理觸發（或 `gs-start.ps1 -Game RemoteReboot`） | 無 |

**Finish semaphore 命名格式：**
```
{LogPath}\Detail\{project}_{project}_{yyyy-MM-dd}_Log.txt
```
`{yyyy-MM-dd}` 為 `Get-GameDay(reset_hour)` 的結果（凌晨 reset_hour 前算前一天）。

## 關鍵路徑

| 用途 | 路徑 |
|---|---|
| 主程式（部署後） | `<DROPBOX-ROOT>\Game\game-scheduler\game-scheduler.ps1` |
| 標準來源（SKILL.md） | `<DROPBOX-ROOT>\Game\game-scheduler\SKILL.md` |
| 部署腳本 | `<DROPBOX-ROOT>\Game\game-scheduler\deploy.ps1` |
| Agent 停止介面 | `<DROPBOX-ROOT>\Game\game-scheduler\gs-stop.ps1` |
| Agent 啟動介面 | `<DROPBOX-ROOT>\Game\game-scheduler\gs-start.ps1 -Game PokeCard` |
| 備份目錄 | 無獨立備份：`work-scriptgame-scheduler` 是 junction，指向部署目錄本身（B7b） |
| Semaphore 鎖 | `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\RemoteRun_lock.txt` |
| Scheduler log | `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\game-scheduler_{yyyy-MM-dd}_Log.txt` |
| Detail（finish sem） | `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail\` |
| SKL bat 目錄 | `<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\SKL\` |
| 開機啟動捷徑 | `%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\GameScheduler.lnk` |

## 改版流程（必照此順序）

```
1. 編輯 SKILL.md（主程式來源，純 ps1，無 markdown 包裝）
2. 更新 CHANGELOG.md（版號 + 異動說明）
3. 執行 deploy.ps1
4. 確認輸出最後一行是「=== 部署完成 ===」
```

**deploy.ps1 內含 6 步驟**：SKILL.md → ps1（UTF-8 BOM）→ Parse 驗證 → 停舊 process → 啟動 → log 確認。  
沒有看到「=== 部署完成 ===」= 未完成，不得宣告交付。

```powershell
powershell -ExecutionPolicy Bypass -File "<DROPBOX-ROOT>\Game\game-scheduler\deploy.ps1"
```

## Tray 選單說明

| 項目 | 說明 |
|---|---|
| 上次排程：HH:mm | 最後一次 tick 的時間（disabled，純顯示） |
| ▶ 立即執行 [遊戲] | 繞過 finish sem + 時間限制，強制呼叫 bat |
| ⏹ 停止執行中腳本 | 強制終止含 sikulix 特徵的 java.exe + 清 semaphore（永遠 enabled） |
| ⏸ 暫停排程 / ▶ 繼續排程 | toggle；tick 繼續 fire 但 skip 所有觸發 |
| 開機啟動：ON/OFF | toggle Startup 捷徑（管理 %APPDATA%\...\Startup\GameScheduler.lnk） |
| 離開 | 關閉 tray app（不影響已觸發的 SKL 行程） |

## 與其他工具的關係

- **RebootV4**：2026-12-06 實測行程、排程工作皆無 RebootV4（檔案 `RebootV4.bat`／`.py` 仍在）；排程觸發由 game-scheduler 負責。若看到它在跑不要停（見 `game-sikulix-index`「RebootV4 Is Not an Obstacle」）
- **Semaphore**：與 RebootV4、各 SKL 共用 `RemoteRun_lock.txt`；game-scheduler 不判斷鎖，由各腳本自己 wait/lock（v1.4.0 起）
- **game-sikulix-index**：系統全局索引；修改遊戲腳本（Nikke.py/GF2.py 等）前看那份，修改 game-scheduler 看這份

## 邊界

- 這份 SKILL 是索引，不是 SOP——遇到具體部署問題，看 deploy.ps1 本體
- 路徑全是家用機（<HOME-MACHINE>）專屬路徑，套用到其他機器需確認

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `README.md` — understand the intended outcome.
2. Check the personal LLM wiki for any prior caveat matching the current task.
3. Use the capabilities listed in this SKILL to reach the outcome.
4. Self-review against `README.md`'s goal-form bullets before declaring done.
5. If a new error or caveat surfaces that future runs should avoid, record it via `/wiki-save` to the personal LLM wiki instead of an asset-local file.
6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
7. Deliver only when the goal bullets are satisfied.
