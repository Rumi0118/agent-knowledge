---
name: project-game-scheduler-semaphore-design
description: "game-scheduler semaphore 設計決策：雙層鎖、各遊戲 queue/skip/no-timeout 規則（2026-08-26）"
metadata:
  type: project
---

RemoteRun_lock.txt 由 Python script（wait/lock/release）和 scheduler（Watch-RunningProcess 清殘留鎖）**雙層共管**。

設計決策（2026-08-26 確認）：
- Nikke / GF2 / Bahamut：每日一次 → **排隊等待，no timeout**（Invoke-Tick 直接呼叫 Invoke-Bat，不先判斷 Test-SemFree）
- Ankulua：每 5 分鐘重試 → **skip**（Invoke-Tick 保留 if(Test-SemFree) 判斷，不排隊）
- PokeCard：manual-only → 排隊（tray click 觸發 pending 機制）

**單一 pending slot 規則**：同一遊戲重複呼叫 → 靜默 no-op（不重設 PendingQueuedAt）；不同遊戲 → log "deferred"，不覆蓋。

**Why:** 每日一次的遊戲超時取消等於今天白費；Ankulua 跑 288 次/天，跳過幾輪無所謂。原始設計是 skip，2026-08-26 改為 queue（no timeout）。

**How to apply:** 修改 game-scheduler semaphore 行為前，先對照此決策表，確認 queue/skip/timeout 是否符合設計意圖。
