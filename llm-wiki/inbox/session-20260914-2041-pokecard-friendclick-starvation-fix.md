---
title: PokeCard friend_click() 跨帳號飢餓根本解法稽核與修復
date: 2026-09-14
cwd: <LEGACY-BACKUP-REPO>
topics: [pokecard, friend-click, cross-account-starvation, sikulix-maintain-method, log-analysis]
status: raw
---

## §A 關鍵問題

PokeCard `friend_click()` 40-loop 會阻塞單執行緒主迴圈長達 600+ 秒，導致另一帳號的
`daily_get`/`daily_reward`/`mail_receive` 逾時退出（跨帳號飢餓，累積3個真實案例後）；
本次對話進行更根本解法的完整 O1 稽核＋O2 修復（`plans/pokecard-friendclick-cross
-account-starvation-root-fix/`）。

## §B 結論・決策・解法

- Contract QA 計畫審核 3 輪後 APPROVED（round1 CHANGES REQUIRED 5缺陷、round2
  CHANGES REQUIRED narrow「item4b 倒因為果推論錯誤」、round3 APPROVED），5輪上限
  用了3輪。QA subagent id `aeec5b9809c283bb9`。
- O1（11項稽核，findings F1-F11）+ O2（修復）均已 GREEN 並 commit 到 Contract
  檔案：`plans/pokecard-friendclick-cross-account-starvation-root-fix/pokecard
  -friendclick-cross-account-starvation-root-fix.md`。
- O2 實作 commit `84489fd`（game-automation repo），已 push origin+nas，parity
  已核對。workflow-backup repo commit 序列：`a5a445c`（Contract草稿）→`3fafe60`
  （round1修正）→`1e243a1`（round2修正）→`f40e98a`（O1 Evidence+O2 Fix）→
  `908cd37`（evidence raw-data檔案）→`383a6a9`（session handoff）。
- O3（真實情境驗證）維持 RED，待下次真實排程/手動觸發。
- 下一步（已寫入 `project/repeatable/game-automation/pokecard/runtime/RESUME.md`
  最上方）：新 session 第一件事是把完整 Contract 送回 QA subagent
  `aeec5b9809c283bb9` 做執行後審核，不要重新調查。

## §C 長期事實

- `PokeCard.py`（`e13f390`→`84489fd`）：`SECONDARY_TIMEOUT` 780秒（13*60）→840秒
  （14*60），`FRIEND_CLICK_TIMEOUT` 維持780秒不變，兩者不再刻意相等。
- `handle_friend_click()` 新增：`friend_click()` 回傳 True 後立即重設
  `acc["status_time"]`（BackTitle 3次確認之前）。
- `_open_others_collection_and_process()` 新增40-loop耗時監控log（>500秒觸發
  `write_log`，純增量不影響既有邏輯）。
- 真實單次40-loop耗時：中位數約610秒、最大639秒（n=9，2026-09-13/14兩天樣本，
  8/9筆自然跑滿40/40，只有1筆提前break在20/40）。
- `BackTitle()` 內部 escalation 門檻900秒（15*60）不變，`SECONDARY_TIMEOUT` 新值
  840秒距此門檻僅60秒邊際（縮小自既有120秒慣例，已在 Contract F6/F7/item10 誠實
  揭露這個取捨）。
- 明確 deferred（不採用）方案：調降40次迭代上限＋可續傳設計——8/9真實樣本都跑滿
  40/40，調降會讓「續傳」從邊界情況變常態，捲動位置（相對非絕對）與跨呼叫佇列
  狀態判定兩個風險都還未解決，效益跟風險不成比例。
- `FCDone` 截圖：`common.CapturePic()` 寫入 `Ankulua\0AutoLog\Detail\
  {HHMMSS}_{account}FCDone.png`，40-loop本體自然跑滿或提前break（`dragged_
  count>0`）都會執行到這一行，是判斷「40-loop本身是否真的成功過」最可靠的錨點。

## §D 踩雷

1. **觸發條件**：核對 PokeCard 跨帳號飢餓真實案例的 `friend_click()` 實際耗時 →
   **現象**：Contract 自己 objective 段落引用的「796秒，16:03:58→16:17:14」樣本
   其實是引用錯誤——16:17:14 是 account2 進入 `daily_get` 狀態後某次 tick 的
   時間戳，被誤植成 `friend_click` 結束時間 → **修法**：改用 `FCDone` 截圖檔案
   時間戳核對真正完成時間，正確數字是637秒；任何「起訖時間戳」型的耗時量測，
   優先找該迴圈自己專屬的完成標記（如 `CapturePic`），不要用「下一個不同狀態
   出現的時間戳」代替，兩者在多次tick的情況下不等價。

2. **觸發條件**：拆分同一帳號短時間內多次 `account_ friend_click` main log entry，
   判斷是否為同一次呼叫 → **現象**：同一帳號可能因0迭代導覽guard失敗
   （`region.exists("1780562135525.png",30)` 逾時）連續多次重新進入
   `friend_click` 狀態，若不拆分會把「0迭代失敗」跟「真正40-loop」混在一起
   算出失真統計 → **修法**：逐一核對 Detail log 的 `Clicked N of N` 行數，
   >0 代表真的跑了迴圈，=0 代表只是導覽失敗；量測「單次呼叫耗時」前一律先
   確認候選時窗內狀態進入 log 只出現一次，出現多次要拆開個別回報。

3. **觸發條件**：檢查 `handle_friend_click()` 的 `FRIEND_CLICK_TIMEOUT` 判定
   機制 → **現象**：`acc["status_time"]` 只在帳號**第一次**進入 `FRIEND_CLICK`
   狀態時設定，且只在 BackTitle 3次確認**成功**時才重設；若40-loop本體已成功
   但後續確認全部失敗，下一輪tick會用舊時鐘誤判逾時，**把已完成工作整個丟棄**
   → **修法**：`friend_click()` 回傳True後立即重設 `status_time`（不等確認
   結果），已用真實案例佐證（2026-09-13 account1，`15:17:53`首次進入→
   `15:20:15`呼叫40-loop自然跑滿→`15:30:52`逾時退出，精確對上
   `15:17:53+780秒`）。這是「成功後單次確認閘」Pattern 1 的第3個變體——不是
   確認閘本身失效，是確認閘失效**之後**，外層逾時判定用的時間戳沒有反映
   「核心工作已經成功過」這件事；檢查這類設計時，除了確認閘本身的重試機制，
   還要往外一層檢查外層逾時/退出判定的時間戳有沒有在核心工作成功那一刻被
   正確更新。

4. **觸發條件**：`FCDone` 截圖檔名格式 `HHMMSS_<account>FCDone.png`（無日期
   欄位）→ **現象**：不同天同一時刻完成的呼叫會互相覆蓋彼此的截圖檔案，導致
   用檔案是否存在來判斷「這次呼叫有沒有完成」不可靠（本次稽核撞到2筆這種
   情況）→ **修法**：需搭配 Detail log 的 `Clicked N of N` 行數與後續狀態
   轉換時間戳交叉核對推算，不能只看檔案存在與否。

5. **觸發條件**：`workflow-backup` repo `nas` 遠端 git push 被拒絕 →
   **現象**：`plans/game-wait-click-fail-reduction/` 這個既有專案的 evidence
   檔案在沒有對應 Contract commit 的情況下被推入，觸發 NAS hook 的 I-1 規則1
   （Contract必須先於Evidence），導致**所有**後續push（即使跟這個違規完全
   無關）都被擋下 → **修法**：這是 pre-existing、與本次任務無關的違規，已
   多次 flag 給使用者尚未收到裁示，暫時只能 push origin，nas 持續被擋，等
   使用者裁示是否修復那個違規本身；`origin` push 成功即視為本次完成，不必
   為了不相干的既有違規卡住手上任務。
