---
title: PokeCard F10（BackTitle 回傳值）三輪修復、稽核與 sec=0 timeout 陷阱
date: 2026-09-10
cwd: <CLAUDECODE-ROOT>
topics: [pokecard, backtitle, pic-click, game-automation, contract-process]
status: raw
---

## §A 關鍵問題

PokeCard 的 F10 bug（`BackTitle()` 回傳值被忽略，導致帳號卡在每日任務鏈路、獎勵收不到）修復後，如何確認修復真的有效、修復過程本身合不合規、以及後續兩起回歸事故的根因判定（其中一起最終發現不是回歸，是 `pic_click` 一個既有的 `sec=0` 零等待陷阱）。背景見既有 [[game-automation-system]]。

## §B 結論・決策・解法

- **F10 根因**：`PokeCard.py` 的 `BackTitle()`（`PokeCard.py:307-357`）是單次嘗試就回傳（多數路徑回傳 `False`），不像 `Nikke.py`/`GF2.py` 的 `BackTitle()` 用 `while` 迴圈跑到真的回到標題才返回。呼叫端（`handle_friend_click`/`handle_daily_get`/`daily_reward()` 內部）原本沒檢查這個回傳值就無條件推進狀態，導致帳號卡在中途子頁面卻被判定「已回標題」。
- **三輪修復**（`game-automation` repo，`GIT_DIR=<GIT-DATA-ROOT>/game-automation.git`）：
  - `d88628a`：外層 handler（`handle_friend_click`/`handle_daily_get`）加上 `BackTitle()` 回傳值檢查
  - `bb3216d`：補上 `daily_reward()`/`friend_click()` 內部同款缺陷（呼叫 `BackTitle()` 卻不檢查回傳值）
  - `c05a187`：新增 `daily_reward_claimed` 旗標避免漏抓判定、`friend_click()` 40-loop 兩個 `return False` 出口補逃脫嘗試
  - 每輪都經獨立 subagent 審核，3 輪裡有 2 輪抓到真實缺陷（不是走過場）
- **修復流程本身被稽核**（`project/one-shot/(done)20260909-pokecard-f10-fix-audit/`）：抓到 2 次違反「獨立審核未回覆前不能講已修好」的事件（都事後證實方向正確，但講早了，仍算違規）；已修正紀律，固化進 `commands/game-shared-change-guard.md` C 節新增判準。
- **2026-09-09 同一天兩起「兩帳號同時卡 `friend_click`」事故，根因不同**：
  - 第一起（17:xx）：判定**非 `c05a187` 回歸**——是 MuMu 模擬器強制廣告異常高頻復發（16 次/5 分鐘，對照歷史 1-4 次）＋兩帳號完賽時間差異常小（16 秒，對照歷史 49 秒以上）兩個環境/巧合因素疊加，透過 `plans/pokecard-f10-ad-loop-regression/` 完整 Contract 稽核判定（含跟既有「共用 process 週期性凍結」歷史模式的三點比對，確認不吻合）。
  - 第二起（21:xx）：`common.pic_click(pic, sec=0, delay=3, ...)` 的 `method="exist"`（預設）分支，找不到圖片時 `delay` 完全不生效，等於零等待即時檢查——一度誤判成「模板可能過期」，實際上是 `skills/game-sikulix-template-recapture` 這份 SOP 早就記載的「timeout 太短誤判為圖片失效」坑（該 SOP 甚至已有一模一樣症狀的 2026-08-11 PokeCard 案例）。改成 `sec=30`（比照同函式旁邊既有的 30 秒等待）解決，commit `c5c9c60`，未動任何樣板圖。

## §C 長期事實

- `common.pic_click()` 的 `sec` 參數**預設值是 `0`**，`method="exist"` 分支找不到圖片時直接 `return`，`delay` 參數對這條失敗路徑完全無效——這跟 [[game-automation-system]] 已記載的 `blocking-poll-timeout`（`sec` 給大值但圖片不存在時會空等到 timeout）是**同一個函式的兩種相反陷阱**：一個是等太久，一個是根本沒等，兩者都要注意。
- PokeCard 是三支 CRD 腳本（連同 Nikke/GF2）裡少數 `BackTitle()` 採單次嘗試設計的，Nikke/GF2 都是 `while` 迴圈——這個架構差異是 F10 根因的關鍵，也是使用者自己比對兩邊程式碼後親自定案的。
- 新確立的專案治理慣例（2026-09-09/10）：
  - `commands/game-shared-change-guard.md` 新增「0. 動手前必讀 `game-sikulix-index`」強制第一步（不分情境，任何遊戲自動化診斷/修復都適用）
  - `project/repeatable/asset-maintain/claude-fail-count` 開始正式記錄（`governance-skip-on-instruction` 分類第一筆事件）
  - 使用者明確要求：跨 session 方法論教訓要寫進 project/command，**不寫進 Claude 私人記憶系統**——原話「memory你也常常判斷自己可以就跳過」，理由是 memory 是可以被自己判斷跳過的軟性提醒，command 才是寫進專案、跨 session 可見、不看自我判斷就該遵守的硬性流程

## §D 踩雷

**觸發條件**：`common.pic_click(pic, sec=0, delay=N, region=...)`（或完全省略 `sec` 參數，吃到預設值 `0`），且這個檢查點緊接在剛觸發畫面轉場的動作（點擊/導航）之後。

**現象**：CRD 遠端環境轉場偶爾較慢時，這個檢查連續多次 `Not Found`，看起來像是樣板圖過期或畫面改版，容易被誤判成需要重抓圖。

**修法**：先讀 `common.py` 的 `pic_click()` 原始碼確認——`method="exist"`（預設 method）找不到時 `delay` 不會生效，這行實際上是零等待即時檢查，不是「等了 N 秒還是找不到」。排除方式（`skills/game-sikulix-template-recapture` SOP 既有步驟）：把 `sec` 臨時拉大 2-3 倍重跑，圖片開始被找到 → 是 timeout 問題，不需要重抓圖。PokeCard 實戰改成 `sec=30`（比照同函式旁邊既有的等待值）解決。`grep -n "sec=0\b" <script>.py` 可以列出同類候選（Nikke.py 41 處、GF2.py 19 處，兩邊都已各自跑過稽核，各自的高風險清單記在自己專案的 `runtime/` 底下）。
