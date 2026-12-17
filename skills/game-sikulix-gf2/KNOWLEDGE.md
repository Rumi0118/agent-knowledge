# Knowledge

## no-local-duplicate-functions-clean-migration

跟 `Nikke.py` 不同，`GF2.py` 沒有在地重複定義 `ExistClickRandom`/`WaitClickRandom` 這類舊一代點擊函式——所有呼叫都乖乖走 `common.` 前綴，遷移到 `pic_click` 時掃描量跟實際呼叫量一致，不會有 Nikke 那種「本地bare呼叫讓真實規模遠大於原掃描」的問題。但**每次要動 GF2.py 前，仍要先掃描確認一次**，不能直接假設「跟 Nikke 一樣有陷阱」或「一定乾淨」，兩邊都要實測。

## gf2-migration-param-mapping

`GF2.py` 舊一代點擊函式遷移到 `common.pic_click` 的參數對應（2026-07-20，7階段遷移計畫階段G）：
- `common.ExistClickRandom`(34次) + `common.WaitClickRandom`(78次) → `method="exist"/"wait", delay=3`
- `common.WaitClick`(8次) → `method="wait", random_click=False`

實際遷移120處（比原估115略多）。共用同一支「括號/字串感知」PowerShell掃描器（逐字元找呼叫括號起訖、正確處理巢狀括號如 `Pattern("x.png").targetOffset(1,2)`），regex改成專找 `common.` 前綴。

## bare-call-without-prefix-or-import-bug

`GF2.py:596` 有一處裸呼叫 `WaitClickRandom(...)`，完全沒有 `common.` 前綴，檔案本身也沒有本地定義或 `from common import *`——這個 code path 一旦被觸發會直接 `NameError`，是一個從沒被抓到的潛藏舊bug。2026-07-20遷移時一併修正（等同順手修好）。**教訓**：即使確認檔案「乾淨、都走common前綴」，仍要用掃描器逐一比對，不能假設100%覆蓋。

## manual-task-toggle-block-not-a-diff-error

`GF2.py` 檔案最下面「今天要跑哪個任務」的區塊（`BackTitle()`/`LimitEvent()`/`exit(0)`等）是使用者自己手動用註解切換控制執行哪個任務，**不是固定不變的**。因為 `GF2.py` 是活著在跑、内容一直變動，過去長期被排除在commit範圍外，第一次commit時 `git diff` 比對基準是好幾小時前的最初備份，這段一定會顯示「改變了」。**這是正常現象，不是資料遺失或誤蓋**，之後再看到這段有diff，先確認是不是使用者自己在切換，不要誤判成錯誤自動去「修正」。

## unexplained-short-run-not-necessarily-a-bug

2026-07-21 觀察到 GF2 有一輪只跑19秒就中斷重啟，過程沒有任何 Exception/Traceback，原因不明（可能是正常重啟循環，也可能跟當時改動有關，證據不足以下定論）。緊接著下一輪已確認正常跑到 `GF2_End`，零錯誤。**教訓**：GF2執行時間短且無錯誤訊息不必然代表故障，遇到類似情況先看下一輪是否正常，不要單憑一次短暫執行就判斷改動失敗。
