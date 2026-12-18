---
name: feedback-test-before-delivery
description: "腳本/常駐程式交付前必須實際啟動驗證，不能只確認語法就算完成"
metadata:
  type: feedback
---

腳本/常駐程式/GUI 工具交付前，必須實際啟動並驗證能跑，不能只確認語法正確或說「建好了」就算完成。

**Why:** 使用者明確指出「建出來也沒有試」「每一次新版都壞掉」——語法通過是必要條件，不是充分條件；runtime 能起來、副作用可觀察，才算真正完成。

**How to apply:** 任何 ps1 / 常駐程式 / GUI 工具的交付 checklist：
1. 語法驗證通過（ParseInput 或執行時無 error）
2. 實際啟動並確認 process 存活（`HasExited = $false` 或等效檢查）
3. 確認至少一個可觀察副作用（log 有寫入、tray icon 出現、輸出正確等）
4. 三步全過才算交付完成，不接受「語法沒問題所以應該可以」

這條規則優先於「功能看起來已實作完」的主觀判斷。
