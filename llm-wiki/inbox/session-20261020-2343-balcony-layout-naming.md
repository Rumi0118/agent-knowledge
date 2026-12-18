---
title: 前陽台擺設／擴充問題啟動——方位命名、燈具與枯盆張力、照片留存慣例
date: 2026-10-20
cwd: <CLAUDECODE-ROOT>
topics: [balcony-succulent, home-life, layout, naming, photos]
status: raw
---

## §A 關鍵問題
使用者的前陽台（`project/repeatable/home-life/balcony-succulent`）有「擺設跟擴充」問題：想重新配置、擴充層架/掛勾骨架，且與尚未動工的「分層接力集水系統」可能衝突。本 session 只做到釐清術語與問題，尚未設計、未動工。相關 wiki 頁：[[balcony-succulent-system]]。

## §B 結論・決策・解法
- 使用者釐清（2026-09-11 AskUserQuestion）：問題含 (1) 與集水規劃衝突、(2) 日照/動線、(3) 視覺美觀；擴充＝新增層架或掛勾骨架；並認為「集水還沒布置，換層架位置或許更好布置」。
- 方位命名（使用者原話，已 verbatim 寫入 `requirements-raw.md`）：
  - 正面＝可以吊衣服那面
  - 側面＝有燈的那面
  - 轉角＝黃色、沒有魚的水盆那邊
  - 照片對應只是猜測：正面≈照片 02/05、側面≈04/07（弱猜）、轉角尚未出現在任何照片 → 待使用者確認，確認前不寫進 `agent/PROJECT.md`。
- 四個設計張力（`runtime/PROCESS_LOG.md`）：
  1. 燈在側面是為了不照到正面底下行人，但側面窄、不便觀賞。
  2. 想移燈到正面，但高度會與正門吊衣服/雨衣衝突，且有電線。
  3. 正面較容易被雨潑 → 電線＋潑水是用電安全問題，不只是美觀。
  4. 正面（進出必看的位置）放著狀況最差、已枯掉的一盆。
- 照片留存慣例：7 張陽台照片存於 `project/repeatable/home-life/balcony-succulent/runtime/photos/`（命名 `2026-09-11-NN-<desc>.jpg`），並有 `README.md` 索引表；使用者明確要求「記得留存」。
- 待辦：補實測數字（層架垂直淨高、深、寬）、擴充目標位置照片、預算估算、分層施工圖；未 commit（只有使用者要求才 commit，且只 stage 指定檔）。
- 另開 TODO（permission-lifecycle audit，delta 312 新規則，total 424，watermark 112），commit 551a335，未執行。

## §C 長期事實
- 陽台專案：二樓陽台、防盜鐵窗當骨架、100+ 盆、窗外窄採光井不可滴水、地漏淨空不確定（設計避免依賴）；2026-07-21 起層架/磁磚台區改「深水盤＋排水閥」，吊掛層維持噴灑＋導水槽。
- 台北常陰天（使用者白天照片的說明），評估日照時應以陰天為常態。

## §D 踩雷
- 看到藍色容器 → 我假設是「魚缸」 → 使用者說「黃色沒有魚的水盆」，推翻 → 不要憑照片猜容器用途；寫進 `photos/README.md` 的「魚缸」措辭尚未更正，下次要先修。
- 用 Edit 在 PROCESS_LOG.md 以 "2." 當錨點 → 檔案實際是 "- " 開頭 → 失敗；先 `cat -A`/Read 確認原文再 Edit。
