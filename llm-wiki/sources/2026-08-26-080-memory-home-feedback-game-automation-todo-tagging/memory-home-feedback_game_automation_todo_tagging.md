---
name: feedback-game-automation-todo-tagging
description: "遊戲點擊TODO一律加[遊戲點擊]分類標籤；owner標籤純資訊性不做篩選；分類標籤未來要跟Google Tasks對照"
metadata:
  type: feedback
---

遊戲點擊(SikuliX/Ankulua按鍵遊戲自動化)相關的TODO.md項目，標題開頭一律加`[遊戲點擊]`分類標籤（已在`workflow-backup/TODO.md`本檔實踐）。

**Why**：`TODO.md`是家用機/工作機共用的單一清單，遊戲自動化項目會跟其他家用雜項、跨機協作事項混在一起。用標題開頭的方括號分類標籤，可以快速視覺辨識、搜尋篩選出同一主題的項目，不用逐條看內文才知道是哪個領域。

**補充脈絡（2026-07-21跟使用者確認）**：
1. **Owner標籤（標題結尾括號的`（家用機）`/`（工作機）`）純粹是資訊性標記，不是嚴格篩選門檻**。使用者明確表示：不用糾結owner分類是否精確，也不需要程式化篩選/隱藏——全部項目攤開列出，由使用者自己人工判斷要不要處理。分類標籤（方括號）跟owner標籤（結尾括號）是兩個獨立維度，不要混為一談或試圖對齊。
2. **分類標籤未來要跟Google Tasks的分類系統連動對照**——見`TODO.md`另一則「TODO清單與Google Tasks連動，標示Claude可處理vs現實工作提醒」項目。新增/調整分類標籤時，可以留意跟Google Tasks對齊的可能性，但實際連動機制尚未實作，目前只是設計時的考量點。

**How to apply**：之後在`TODO.md`新增遊戲點擊相關項目時，標題開頭加`[遊戲點擊]`；看到其他主題（居家自動化、3D列印等）比照用該主題的方括號標籤，不要發明新的隨意格式。完整專案背景見 `home/project_sikulix_game_automation.md`；TODO基本規則見 `common/reference_todo.md`。
