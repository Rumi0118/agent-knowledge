---
title: Nikke MoneyBuy 2026-08-25 失敗根因分析與驗證
date: 2026-08-25
cwd: <CLAUDECODE-ROOT>
topics: [nikke, sikulix, moneybuy, bug-analysis, log-analysis]
status: raw
---

## §A 關鍵問題

Nikke MoneyBuy（付費商店 daily/weekly/monthly 免費領取）在 2026-08-25 05:30 失敗，從 detail log 計時分析確認兩個獨立 bug（Issue A、B）。

---

## §B 結論・決策・解法

### Issue B（程式 bug，已確認）

**MoneyBuyStep 的 section tab click 被放在 if 塊裡，2nd/3rd call 跳過它。**

- 現行 Nikke.py line 195–202（`<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\Nikke.sikuli\Nikke.py`）：
  ```python
  def MoneyBuyStep(Pic):
      if not exists(Pattern("1722240339630.png").similar(0.90), 0):
          BackTitle()
          pic_click("1722240300991.png", ...)     # shop icon
          pic_click(tab S:0.90, sec=10, wait)     # ← 在 if 裡，2nd/3rd call 跳過
      pic_click(Pic, sec=5, wait)                 # item → fails
  ```
- 第 2、3 次 call（Weekly、Monthly）：`exists(tab, 0)` 回 True（shop 頁面中 tab 可見）→ 跳過整個 if 塊含 tab click → items 不可見 → pic_click(item) 在 5s timeout 失敗。
- **log 計時驗證**：`Nikke_2026-08-25_Log.txt`（主 log）：StartWeekly `05:30:47`，detail log `05:30:53` Failed P(weekly_item)，間隔 6 秒 = 5s timeout + 1s overhead，無任何 BackTitle 或 nav 跡象。Monthly 同樣 6 秒（05:31:16 → 05:31:22）。
- **修法**：把 tab click 移出 if 塊，永遠執行：
  ```python
  def MoneyBuyStep(Pic):
      if not exists(Pattern("1722240339630.png").similar(0.90), 0):
          BackTitle()
          pic_click("1722240300991.png", ...)
      pic_click(tab S:0.90, sec=10, wait)   # ← 移到 if 外
      pic_click(Pic, sec=5, wait)
      ...
  ```
- 截至本 session 結束，**修法尚未套用**（等使用者確認後操作）。

### Issue A（圖片失效，待處理）

- section tab `1722240339630.png` 在 2026-08-25 05:30 的 Daily call 中 `pic_click(sec=10, wait)` 失敗：
  - detail log line 1072：`05:30:19_[pic_click][wait][05:30:19] Failed: P(1722240339630.png) S: 0.9`
  - BackTitle 成功進 shop（`05:30:01` 起找到 `1722240300991.png` 並點擊），但 tab 圖不匹配。
- 原因：UI 細微變化使 tab 圖的實際相似度低於 0.9。
- **待辦**：降閾值到 0.85 試跑，或重抓截圖後替換。

### Probe 腳本（NikkeMoneyTest）

- 在 2026-08-25 14:56 啟動（PID 13636）以收集 `tab_exists=True/False` 截圖。
- 結果：BackTitle 找不到主畫面標誌（`1773153628191.png`），卡迴圈 70+ 分鐘，15 分鐘 timeout 觸發 ExitAPP → `utility.RebootRemote()` 卡在反覆 TYPE "#UP."。
- 截圖未產出，probe **未提供有效資料**。
- 截至本 session 未確認是否終止（PID 13636、13852，等使用者授權 `Stop-Process`）。

---

## §C 長期事實

- `exists(tab, 0)` 在 shop 頁面（tab 元素可見，但並非已在 section items 頁）會回 True。這不等於「section items 已顯示」，不應當作跳過 tab click 的依據。
- BackTitle 成功條件：同時找到 `1773153628191.png` **和** `Pattern("1722240300991.png").targetOffset(-328,61)` 才 break；其中一個找不到就繼續迴圈。
- 使用者 2026-08-25 中午從手機登入手動購買，導致 probe 執行時遊戲不在 BackTitle 能識別的主畫面，probe 因此卡住。
- NikkeMoneyTest probe log 路徑：`<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail\NikkeMoneyTest_2026-08-25_Log.txt`（`init_paths` 以 "NikkeMoneyTest" 初始化）；production log 是獨立的 `Nikke_2026-08-25_Log.txt`。

---

## §D 踩雷

- **觸發**：MoneyBuyStep state-based 優化（`exists(tab)=True` 跳過 if 塊）改進後 commit，Weekly/Monthly 也被跳過 tab click。**現象**：detail log 顯示 Weekly/Monthly 各 6 秒（等於 `sec=5 + delay=2` 的純 timeout），無 BackTitle 跡象。**修法**：tab click 移出 if 塊，永遠執行；只有 BackTitle + shop icon 在 if 塊裡（省去從首頁重新進入商店的成本）。
- **觸發**：手機端手動操作遊戲後，probe 腳本啟動 BackTitle 找不到主畫面。**現象**：BackTitle while 迴圈持續空轉，遊戲可能停在充值頁面、活動頁面或其他 BackTitle 無法識別的狀態。**修法**：probe 前先確認遊戲狀態（截圖確認主畫面），或 probe 結束後等遊戲自然回到主畫面再啟動。
