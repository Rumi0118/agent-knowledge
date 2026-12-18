---
title: 陽台儲水排水系統專案建立與 5 張說明圖（含 11 項逐項確認）
date: 2026-10-20
cwd: <CLAUDECODE-ROOT>
topics: [balcony-water-system, fishtank, balcony-plants, diagrams, home-life]
status: raw
---

## §A 關鍵問題
把使用者零散上傳的魚缸換水、陽台儲水排水、陽台植物照片與說明，整理成有單一權威來源的專案，並做出 5 張實景說明圖。（工作實際發生於 2026-09-12 ～ 2026-09-25，本檔 2026-10-20 存入。）

## §B 結論・決策・解法
- 專案切分（各專案一個權威、其餘用路徑連結，不重複寫規格）：
  - 水路設備與配置 → `project/repeatable/home-life/balcony-water-system/`（2026-09-12 建立）
  - 魚缸換水紀錄 → 併進既有 `fishtank/`，新增 `runtime/WATER_CHANGE_LOG.md`（append-only 表）
  - 多肉澆水「建設計畫」（尚未實現）→ 改為一次性專案 `project/one-shot/20260912-balcony-succulent/`（git mv 自 repeatable）
  - 陽台植物擺設與照片 → 新 repeatable 專案 `balcony-plants/`（使用者選 C，2026-09-13 建立）；AGENT.md 有「照片收件流程」（使用者說「先不要整理」時只存檔＋簡短回覆，等使用者收尾訊號再整合）
- 說明圖 5 張（01 總覽／02 進水／03 排水／04 儲水／05 未來構想）放在 `balcony-water-system/runtime/diagrams/`，含 `src/*.html`、`style.css`、`render.ps1`；重出指令 `.\src\render.ps1 [-Names "02-intake"]`。commit：6cd95fa（初版）、35c8290（11 項確認後的版本）。皆未 push 時已入庫，工作樹乾淨、未被 .gitignore 擋。
- 11 項不確定處已全部由使用者逐項確認（2026-09-25），圖上不再有待確認標記；只有第 5 張「電磁閥＋HA」是構想（橘色虛線＝非現況）。
- 其他 commit：4c55fdc、84c898d、9512679（電磁閥構想）、a9a4d8c（HA 目前無水閘控制）、7b734e6（拆 balcony-plants）、f954224（plants 第一批 6 張）。
- 相關頁：`fishtank` 專案（見 [[fishtank]] 若 wiki 有）。

## §C 長期事實
- 水路（全部經使用者確認，2026-09-25）：廁所馬桶供水兩分管 → 魚缸架子處分兩條：(a) 供掃拖機器人水箱（只供水，不回流）(b) 主線 → 10 吋二管過濾（PP 1µm + CTO，2026-06-21 於蝦皮「七星淨水網」購入，訂單 $468）→ 兩分球閥（手動）→ 滴在沉水過濾槽白棉上 → 過濾槽溢流孔 → 水位偵測抽水馬達 → 排水管與冷氣排水管同一穿牆孔到陽台 → 陽台水盆（銅錢草＋金魚藻，金魚藻由 1 尺缸分株；底部打孔穿水管套件做溢水孔）→ 20L 水桶（內有沉水馬達，其出水軟管是取水澆花用）→ 桶上溢流孔＋導流管併入冷氣排水管（最終出口，避免滴到鄰居）。
- 採購：10 吋二管過濾器 $360（貨號 3212）、CTO 濾心 $50（2213）、進水三通 $45（B2313）、2 分電鍍球閥 $35（B2315）。
- 未來構想：進水球閥換電磁閥，由 Home Assistant 控制自動換水；HA 目前沒有水閘控制能力，純屬預想；HA 專案 `home-assistant/home-devices` 等只用路徑連結，未修改（當時有其他 session 的未提交變更）。
- 上傳照片無 EXIF 日期；拍攝日期以使用者口述為準（6 張植物照 2026-09-13 中午前後）。
- 圖的製作工具鏈：HTML＋共用 CSS，Edge headless（`C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe --headless=new --window-size=1600,1000 --screenshot`）轉 1600×1000 PNG。此機 python 是 Windows Store 假檔，無 exiftool／imagemagick，影像檢查用 PowerShell＋System.Drawing。
- 仍缺（非阻塞）：濾殼流量、水盆／水桶容量、馬達規格、各球閥有無切換時機規則；balcony-plants 的方位對照（正面／側面／轉角）未確認。

## §D 踩雷
- 把照片裡下垂的軟管猜成「水盆溢流管」→ 使用者更正：那是 20L 水桶內沉水馬達的出水管（取水澆花用）→ 已修文件與圖；教訓：照片物件功能別憑外觀推，逐項問使用者。
- 文件寫「滴流進 2 尺缸」與 fishtank 09-01 紀錄矛盾 → 實際是滴在沉水過濾槽白棉上 → 以使用者確認後的版本修正。
- HTML 轉圖：CSS 類別 `.pin.g` 與版面 `.g`（grid）撞名，灰色圓點文字不顯示 → 改名 `.pin.gy`；字形箭頭在 headless Edge 缺字 → 改用 CSS 三角形；右側「想看更多」面板被擠出 grid → 用單一欄位 div 包起來。
- 多個 session 共用 workflow-backup 的 git index → 只 `git add` 指定路徑、不用 `git add -A`；hook 的 freshness 警告常把自己剛做的 commit 報成「非本 session commit」，用 `git log` 核對即可。
