---
name: feedback-sikulix-legacy-flexibility
description: 改進 Sikulix/Ankulua 按鍵自動化系統時，不必受限於現有架構，可以跳脫思考重新設計
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 2df5f17e-b835-413d-bf99-6cd58746751c
---

處理 [[home/project_sikulix_game_automation]] 相關的改進工作時，不需要硬是完全符合現在的運作模式，可以跳脫思考、提出更好的架構或做法。

**Why：** 這套系統從2015年就開始運作、一路調整過來，很多設計是「當初不懂技術細節、先求堪用」留下的產物，不是深思熟慮的最優解。例如會另外用 AutoHotkeyScript 寫輔助腳本，只是因為同樣的指令當時在 SikuliX 裡跑不起來、原因也沒搞懂，於是繞道處理——這類「堪用但非最優」的痕跡在整個系統裡還有很多（如 libs 資料夾命名沿用、SKL/libs各自帶一份不同版本引擎等）。

**How to apply：**
- 之後若要改進、重構、或新增功能，優先考慮「現在怎麼做比較好」，而不是「怎麼跟現有模式保持一致」
- 遇到現有設計看起來繞路或不合理時，可以直接提出更直接的做法並說明理由，不必假設現狀是刻意的決定
- 但涉及會影響現行24hr運作中系統（RebootV4.sikuli等）的改動，仍要照一般風險判斷跟使用者確認後才動手，不是「隨意重寫」的許可證
