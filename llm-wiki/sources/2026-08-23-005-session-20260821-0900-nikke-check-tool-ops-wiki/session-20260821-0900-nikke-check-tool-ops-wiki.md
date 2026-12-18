---
title: NikkeCheck.sikuli 常態視覺驗證工具建立 + game-automation-ops SKILL 更新
date: 2026-08-21
cwd: <CLAUDECODE-ROOT>
topics: [nikke, sikulix, game-automation, wiki-skill]
status: raw
---

## §A 關鍵問題

建立 NikkeCheck.sikuli 作為常態性視覺確認工具（不是一次性 probe），並修復兩個 bug：
1. Nikke.py comment 內 apostrophe 造成 SikuliX IDE cleanBundle 報錯
2. 視覺確認工具無法導航到物品列表頁（hardcode 座標失敗）

---

## §B 結論・決策・解法

**NikkeCheck.sikuli 建立為永久工具（2026-08-21）**
- 路徑：`D:\...\Sikulix-new\NikkeCheck.sikuli\NikkeCheck.py`
- 流程：`BackTitle()` → `SaveShot(home)` → `OpenBoxEnter()` → `SaveShot(items)` → `ExitAPP()`
- 截圖用 `capture(Screen()) + shutil.move` 存入當前 session scratchpad（不用 `common.CapturePic()`，避免 race with RebootV4 Detail folder）
- ⚠ scratchpad 路徑寫死在 py 內，每次新 session 跑前須更新 `SCRATCH` 變數

**OpenBoxEnter() 是正確的導航方式**
- 直接呼叫 Nikke.py 裡現有的 `OpenBoxEnter()` 函式（圖片比對）
- 不要用 hardcode `click(Location(x, y))` 猜底部導覽列座標
- `OpenBoxEnter()` 使用 `exists("1779258062428.png", 0)` 確認在物品頁，否則 `BackTitle()` + `pic_click("1776656992520.png")` 導航進去

**game-automation-ops SKILL.md 新增正式章節（2026-08-21）**
- 新增：`## Post-Run Notification Check`（在 Division of Responsibility 前）
- 內容：觸發時機、現有腳本清單（NikkeCheck 已完成、GF2Check/PokeCardCheck 待建）、執行 SOP、截圖判讀、腳本結構說明
- Division of Responsibility 也更新，加入此工具範疇

**視覺確認結果（2026-08-21 上午）**
- 2026-08-21 06:10-06:33 log 確認腳本跑完，SSR confirm（1787230959260.png）有正常觸發
- INVENTORY 物品列表截圖取得，物品箱 nav icon 右上角**無紅點**，僅商店浮動按鈕有 badge（不是未開箱的通知）

---

## §C 長期事實

**NikkeCheck.sikuli scratchpad 路徑問題**
- `SCRATCH` 變數寫死為當次 session 的 scratchpad 絕對路徑
- 每次在新 session 執行 NikkeCheck 前，須先更新 py 內的 `SCRATCH` 路徑，否則截圖存到前次 session 的 temp 目錄（可能已不存在）

**SikuliX IDE cleanBundle apostrophe 限制**
- SikuliX IDE 的 cleanBundle parser 不是完整 Python parser
- `.py` 檔案 comment 內的 apostrophe（`'s`、`it's`、`don't`）會被誤判為未結束字串
- 終身規則：SikuliX 腳本的 comment 不要用 apostrophe，改用無撇號的同義寫法

**遊戲主畫面底部導覽列座標（本機 1920×1080）**
- 導覽列文字標籤在 y≈722
- 浮動快捷按鈕（付費商店/商店/前哨基地）在 x≈415–550, y≈640–720，部分覆蓋導覽列
- 點擊導覽列請用圖片比對函式，不用絕對座標

---

## §D 踩雷

**SikuliX IDE cleanBundle apostrophe 報錯**
- 觸發：在 Nikke.py `FrontlineBaseRecycleRoomUpdateEnter()` comment 寫了 `detect_stage's`、`Update()'s`
- 現象：IDE 報 `possible incomplete string in line 506`、`cleanBundle aborted (uncomplete_comment_error)`
- 修法：刪除 comment 裡所有 apostrophe，改為 `detect_stage`、`Update() own steps`

**NikkeCheck 用 hardcode 座標點物品箱圖示失敗**
- 觸發：`click(Location(783, 702))` 試圖點底部導覽列物品箱圖示
- 現象：截圖仍停在大廳（大廳 tab 沒切換），多次調整 y 座標（702、735、700）均失敗
- 根因：浮動按鈕遮擋部分座標範圍，且座標估算本身有誤差；商店按鈕延伸至 y≈720
- 修法：改用 `OpenBoxEnter()` 函式（圖片比對），完全不猜座標
