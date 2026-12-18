---
name: feedback-pic-click-random-position
description: "common.pic_click 點擊比對到的圖片時是範圍內隨機選一點，不是固定座標——正式生產腳本要用 pic_click(pattern)，不要寫死 click(Location(x,y))"
metadata:
  type: feedback
---

`common.pic_click()`（以及舊一代已退役的 `WaitClick`/`ExistClickRandom` 等）點擊圖片比對到的目標時，是在該圖片比對範圍（bounding box）內**隨機**選一個座標點擊，不是每次都點同一個固定像素。

**Why:** 使用者原文指出這件事，要求記起來做通則，這是 [[project_sikulix_game_automation]] 這套系統原本就有的設計慣例（隨機點擊位置，避免每次點同一個像素）。

**How to apply:** 之後在 `Nikke.py`/`GF2.py` 等**正式生產腳本**裡新增或修改點擊邏輯時，一律用 `common.pic_click(image_or_Pattern(...), ...)` 讓它處理圖片比對＋範圍內隨機點擊，不要為了省事寫死 `click(Location(x,y))` 這種固定座標點擊。

一次性偵察/截圖用的臨時腳本（例如為了找新活動畫面而寫、跑完即刪的 `NikkeCap*.sikuli` 之類）可以用固定座標 `click(Location(x,y))` 做導航權宜之計——因為那時候還沒有新活動的圖片樣板可以比對——但這只限於探索階段，**最終寫回 `Nikke.py`/`GF2.py` 正式檔案的點擊，一律要換成 `pic_click` + 裁切好的圖片樣板**，不能把探索腳本裡的固定座標點擊直接帶進正式程式碼。
