---
title: PokeCard.py 缺少 Semaphore("wait") 修復 + 診斷流程教訓
date: 2026-08-25
cwd: <LEGACY-BACKUP-REPO>
topics: [game-automation, semaphore, pokecard, sikulix, diagnosis]
status: raw
---

## §A 關鍵問題

NIKKE 與 PokeCard 同時在跑，追查是誰沒有 Semaphore，找到 PokeCard.py 缺少 `Semaphore("wait")` 並修復。

## §B 結論・決策・解法

- **根因**：`PokeCard.py` line 1028 前原本只有 `common.Semaphore(semaphore_file, "lock")`，缺少 `"wait"` 步驟
  - `Semaphore("lock")` 實作是直接 `open(file,'w').write("lock")`，完全不檢查鎖是否已存在
  - 當 NIKKE 持有鎖時，PokeCard 呼叫 `lock` 覆蓋鎖 → NIKKE `finally` 呼叫 `release` 刪鎖 → PokeCard 失去保護 → 第三支腳本可滑入
- **修法**：在 `lock` 前插入一行 `common.Semaphore(semaphore_file, "wait")`；正確順序 wait → lock → work → release(finally)
- **Nikke.py / GF2.py** 本來就有正確的三步順序；PokeCard.py 是漏網之魚
- **game-automation git commit**：`f7d9a52`（`fix: PokeCard.py add Semaphore wait + 2026-08-22 bug fixes`）→ push GitHub + NAS，2026-08-25
- **NIKKE 停止方式**（不清鎖，因 PokeCard 仍在跑）：只 kill 含 `Nikke.sikuli` CommandLine 的 java PID（用 `Where-Object CommandLine -like '*Nikke.sikuli*'`）
- **wiki 更新**（workflow-backup commit `feaf78c`）：`game-automation-system.md` 加 PokeCard semaphore fix 記錄 + Claude 協作規則段落
- **新增 memory**：`home/feedback_feedback_game_automation_read_index_first.md`（遊戲任務前必讀 game-sikulix-index）

## §C 長期事實

- `common.Semaphore()` 實作（`libs/common.py:539`）：
  - `"wait"` = while 等鎖消失（60s poll）
  - `"lock"` = 直接寫檔，**無任何存在檢查**
  - `"release"` = 若檔存在則刪除
- game-scheduler.ps1（v1.3.4+）的 `Invoke-Bat` 不寫 semaphore 檔；鎖的生命週期由 scheduler 透過 process tracking 管理，game script 端**已移除** wait/lock/release（2026-08-08 deadlock 修復）
  - 但 PokeCard.py 是**手動觸發**，走不同路徑，仍由 script 自己管理 semaphore

詳見 [[Game Automation System]] § 已知問題 / PokeCard.py 缺少 Semaphore("wait")。

## §D 踩雷

- **未先讀 game-sikulix-index skill 就動手** → 推斷 RebootV4 是根因（RebootV4 根本沒在跑，使用者已確認）→ 誤解 "SemaPHOnE" 為函式名稱（實為使用者拼音）→ 多輪 false start 後才找到真正問題
  - 修法：任何遊戲腳本任務，第一步 `Skill("game-sikulix-index")`，唯一豁免是使用者明確說「不用讀 skill」

- **停 NIKKE 同時清鎖** → PokeCard 失去 semaphore 保護，下一輪 game-scheduler tick 立即觸發新腳本
  - 觸發：使用者說「停 NIKKE」→ 直覺 kill java + `Remove-Item RemoteRun_lock.txt`
  - 修法：確認 PokeCard 是否仍在跑，是的話**不清鎖**，只 kill 帶 `Nikke.sikuli` CommandLine 的 java process
