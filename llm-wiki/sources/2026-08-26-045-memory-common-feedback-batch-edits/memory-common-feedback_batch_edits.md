---
name: feedback-batch-edits
description: 多處修改同一檔案時，用多次 Edit 分開處理，不要整合成一次 Write
metadata:
  node_type: memory
  type: feedback
  originSessionId: 56f68c75-21c9-4ce8-8e36-19283b0e3f27
---

多處修改同一檔案時，用多次 Edit 分開處理，每次一個小改動。

**Why:** 整合成一次 Write 需要額外時間組合內容，用戶無法接受這段等待。多次 Edit 雖然需要多次點確認，但每次都是即時的，整體體驗更好。

**例外：** section 重排（整塊內容搬移）無法用 Edit 完成，這種情況才用 Write。

**How to apply:** 預設用 Edit，只有在需要物理搬移整個段落時才用 Write。
