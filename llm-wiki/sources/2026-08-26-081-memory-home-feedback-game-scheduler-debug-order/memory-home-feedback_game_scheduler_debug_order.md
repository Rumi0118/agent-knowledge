---
name: feedback-game-scheduler-debug-order
description: "game-scheduler 排查順序：SKILL.md → bat → common.py → log，不可先讀 log 就下結論"
metadata:
  type: feedback
---

game-scheduler 排查問題時，**先讀 SKILL.md** 確認 scheduler 架構與設計注釋，再讀 bat 檔確認 SikuliX 是同步還是非同步啟動，再查 `common.py` 確認 Semaphore() 實作細節，最後才讀 log 做事件時序重建。

**Why:** 上次 session 先讀 log 就下斷論，導致結論錯誤被使用者糾正多次。bat 同步性和 Semaphore poll 間隔是關鍵事實，不查源碼不能猜。

**How to apply:** 收到 "game-scheduler XXX 有問題" 時，按此順序：SKILL.md → bat 檔（有無 `start` = 同步/非同步？）→ common.py（Semaphore 實作、poll 間隔）→ scheduler log → game script log。不可跳過中間步驟直接讀 log 後下結論。
