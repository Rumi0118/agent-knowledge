---
name: game-sikulix-screen-capture
description: 記錄 SikuliX 主動截圖的使用限制與 CRD 開關驗證結果（2026-07-25）；執行/驗證 SOP 見 game-sikulix-run-validate。
license: MIT
metadata:
  hermes:
    tags: [sikulix, game-automation, screenshot, crd]
    category: automation
    related_skills: [game-sikulix-skl-deploy, game-sikulix-run-validate]
---

# game-sikulix-screen-capture

> **截圖限制說明 + CRD 開關驗證紀錄。執行/驗證 SOP 見 `game-sikulix-run-validate`。**

## 截圖限制

SikuliX 截圖截的是**這台家用機（<HOME-MACHINE>）的螢幕**。

Nikke/GF2/PokeCard 三款遊戲跑在遠端筆電、透過 Chrome Remote Desktop 操作：
- CRD 連線視窗開著且可見 → 截得到遠端畫面
- CRD 視窗未開 → 只截到家用機自己的桌面（靜默失敗，截圖不會報錯但內容是錯的）

**遠端遊戲畫面內容的判讀尚未驗證**，已驗證的只有 CRD 連線視窗本身的開/關。

## CRD 開關驗證紀錄（2026-07-25）

`libs\utility.sikuli\utility.py` 的 `OpenRemote()`/`CloseRemote()` 在正確取得 semaphore 鎖的前提下驗證可安全操作：
- `open` 截圖：視窗標題顯示「Chrome 遠端桌面 - ASUS-BX303U」→ CRD 連線視窗確實開到最前面
- `close` 截圖：恢復家用機桌面 → CRD 視窗確實關閉
- 測試時 RebootV4 常駐監測腳本正在跑，未暫停，semaphore 保護有效

**遠端遊戲畫面內容（open 後截到空白灰色）未判定為失敗**，可能是截圖時機早於 CRD 畫面渲染完成。

## 邊界與禁止事項

- 點擊/操作腳本（CRD 開關、複雜遊戲流程）必須先取 semaphore 鎖，見 `game-sikulix-run-validate` § Semaphore 章節
- 純截圖（`CapturePic`）是唯讀動作，不需要鎖
- 遠端三款遊戲（Nikke/GF2/PokeCard）的遊戲畫面內容判讀仍未驗證
- 測試腳本殘留必須清除，見 `game-sikulix-run-validate` § A-4
