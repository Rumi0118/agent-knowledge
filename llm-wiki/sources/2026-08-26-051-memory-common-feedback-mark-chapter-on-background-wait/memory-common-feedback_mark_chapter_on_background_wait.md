---
name: feedback-mark-chapter-on-background-wait
description: "背景任務(bash/powershell/agent)在等結果時，先mark_chapter標記再專心等，不分心開新支線"
metadata:
  type: feedback
---

啟動一個背景任務（Bash/PowerShell `run_in_background: true`、或背景 Agent）、且接下來的動作要等它的結果才能繼續時，動手前先呼叫 `mark_chapter` 標記這段「等待中」，然後專心等通知回來，不要同時分心跑其他不相關的探索或動作。

**Why:** 使用者明確要求（2026-07-26，NIKKE SikuliX 重現腳本除錯過程）——背景任務跑重現腳本時常常要花好幾分鐘（例如要跑完整登入流程），這段時間如果分心去做別的事，容易失焦或搞錯後續動作的前提狀態。標記起來一來讓 transcript 清楚看出「這段在等」，二來提醒自己這段時間該專心等，不要同時開別的支線。

**How to apply:**
- 呼叫背景任務（`run_in_background: true` 的 Bash/PowerShell，或 `run_in_background` 的 Agent）之後，如果緊接著的下一步依賴這個任務的結果，立刻呼叫 `mark_chapter`，標題反映「在等什麼」（例如「等待挑戰畫面重現截圖」）。
- 標記後不要接著開新的、跟這次等待無關的背景工作或探索——專心等 harness 的完成通知（`task-notification`）自然觸發下一步，不要用短間隔 `sleep`/`ls` 之類的方式主動輪詢。
- 純粹「順手跑一下、不影響下一步」的背景動作（例如跟主線無關的旁支查詢）不需要套用這條規則——只有「下一步卡在這個結果上」的等待才需要標記。
