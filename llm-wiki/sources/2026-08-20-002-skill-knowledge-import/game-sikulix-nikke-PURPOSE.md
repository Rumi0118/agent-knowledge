# Purpose

- 累積 `Nikke.py`（NIKKE 女神異聞錄遊戲自動化腳本）本身的程式碼知識，讓之後改動這支腳本時不必每次重新爬梳整份 1300+ 行檔案
- 提供函式層級的 CODE INDEX（函式名稱＋行號），加快「這個功能在哪裡改」的查找速度
- 記錄 `Nikke.py` 專屬、已踩過的坑（本地重複定義函式、call 語法行為差異、阻塞輪詢陷阱、stage 設計準則、遠端探測風險等），避免同一個錯誤重複發生
- 跟 `[[game-sikulix-index]]`（系統總索引）、`[[game-sikulix-template-recapture]]`（樣板圖重抓通用 SOP）、`[[game-sikulix-nikke-limited-event-recapture]]`（限時活動專屬情境）分工：本 asset 只管 `Nikke.py` 這支腳本自身的程式碼知識，不重複這些既有 SKILL 的內容
