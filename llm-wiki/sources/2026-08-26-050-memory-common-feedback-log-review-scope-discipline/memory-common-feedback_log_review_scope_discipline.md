---
name: feedback-log-review-scope-discipline
description: "查log/診斷時只報告有具體證據的問題，不對異常現象做未查證的定性猜測"
metadata:
  type: feedback
---

診斷/查log時，只專注在有辦法確實找出問題(error/exception/wait-fail等有具體證據支持)的地方，不要對查到的異常現象做沒有證據支持的定性判斷（例如「這應該是正常的XX機制，跟本次改動無關」）。

**Why**：查 Nikke log 驗證 `OpenRemote` 改動時，發現一次 run 沒有正常的 `Nikke_End`（中間夾了 `RemoteRun_lock.txt wait/released/created` 後直接接下一個 `Nikke_Start`），我在沒有深入查證 semaphore 交接機制實際行為的情況下，直接下結論說這是「既有機制在動作，不是crash，跟本次改動無關」——這是不牢靠的猜測性定性判斷，容易誤導使用者以為已經查清楚了。使用者要求之後只聚焦在真正查得出問題的地方。

**How to apply**：
- 查log/診斷時，能用具體證據（Exception/Error/wait fail/retry耗盡等）支持的問題才報告為「問題」。
- 對於「看起來異常但沒有深入查證」的現象，要嘛進一步查證到有把握才下結論，要嘛中性描述「觀察到但未深入診斷」，不要用猜測幫它貼上「正常」或「無關」的標籤。
- 這條也適用於一般除錯/程式碼分析場景，不只限log查詢。
