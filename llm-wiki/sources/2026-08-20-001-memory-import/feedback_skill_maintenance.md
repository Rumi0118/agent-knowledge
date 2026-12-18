---
name: feedback-skill-maintenance
description: 新增內容到 skill 前，主動提醒用戶 skill 是否過大，建議拆分或避免重複
metadata:
  type: feedback
  originSessionId: 56f68c75-21c9-4ce8-8e36-19283b0e3f27
---

新增內容到 skill 時，判斷是否需要提醒用戶做處置（拆分、避免重複、改用引用）。

**判斷標準（看內容性質，不是行數）：**

需要提醒的情況：
- skill 裡有多個「詳細教學」段落，每段都有完整 code block + 說明
- 某段落跟另一個 skill 的職責重疊（例如 test-env 裡出現 sheet 操作說明）
- 加完後 skill 裡有超過兩個「完整範例程式碼」區塊

不需要提醒的情況：
- 行數多但每段都是精簡的 checklist / 規則條列
- 每個段落職責清楚，沒有跨界

**Why:** skill 過大會拖慢 Write 速度，也讓 skill 難以維護。

**How to apply:** 適用所有專案的所有 skill 檔。新增內容前先評估上述條件，符合就提醒並給具體建議（拆分到哪個 skill、或改為引用）。
