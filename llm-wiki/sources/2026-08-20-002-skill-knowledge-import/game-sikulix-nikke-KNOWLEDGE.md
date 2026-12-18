# Knowledge

## local-duplicate-click-functions

`Nikke.py` 在地重複定義了 `ExistClickRandom`/`WaitClickRandom`（`WaitClickRandom`甚至被重複定義兩次，Python只認最後一個，是潛藏舊bug）/`WhileClickRandom`，完全沒有透過 `common.` 前綴呼叫共用 lib。掃描舊一代點擊函式呼叫量時，只算 `common.X` 前綴會嚴重低估——`Nikke.py`原掃描顯示23次，實際含本地bare呼叫共226處，是原估的10倍。之後遇到「看起來像共用函式呼叫、但檔案沒有 `common.` 前綴」的情況，要先確認是否有本地重複定義，不能只信賴前綴掃描。

## bare-vs-common-prefixed-call-behavior-differs

`Nikke.py` 裡同名函式的「本地bare呼叫」與「`common.`前綴呼叫」底層行為不同，遷移到 `pic_click` 時**不能套同一組參數**：
- 本地bare呼叫（本地版本行為）：`click` + `sleep(2)` + 額外點擊`(100,100)` → 對應 `delay=2, click_away=True`
- `common.`前綴呼叫（共用版本行為）：`sleep(3)`、沒有額外點擊 → 對應 `delay=3`（無 `click_away`）

這是226處遷移中最容易出錯、也最重要的細節：兩種呼叫語法表面看起來是同一支函式，實際參數對應完全不同。

## blocking-poll-timeout-behavior

`pic_click(method="exist"/"wait")` 底層呼叫 SikuliX 的 `reg.exists(target,sec)`/`reg.wait(target,sec)`，兩者都是「阻塞輪詢到timeout」語意——`sec`給大值、圖片又真的不存在時，會空等滿`sec`秒才回傳，不是立即失敗。這是「Nikke加速計畫」的根因分析基礎：多處失敗後整段重跑`BackTitle()`（全域重試）比只重試失敗那一步慢很多。

## stage-needs-unique-feature-image

把某段流程從 `StepsRun`（全域重試）改寫成 `common.run_flow(FLOW, recover)` + `detect_stage`（單步重試）的前提是**每個 stage 都要有獨立的特徵圖**，`detect_stage` 才能安全區分目前處於哪個 stage。`FrontlineBaseRecycleRoomUpdate`（`Nikke.py:519`）外層自己的 `StepsRun` 因為兩個 stage 共用同一張圖（`Item`），無法安全拆分，維持原樣未改。第一輪試行改寫的是 `FrontlineBaseRecycleRoomUpdateEnter`（`Nikke.py:502`），3個stage（`Enter_recycle_room`/`Enter_upgrade_tab`/`Select_category`）各自有專屬特徵圖，2026-07-28驗證改動生效且穩定。

## live-remote-probe-file-lock-race

即時連遠端環境用探測腳本（例如呼叫 `common.CapturePic()` 或任何寫入 `Ankulua\0AutoLog\Detail\` 的動作）驗證改動，即使正確走了 semaphore 鎖流程，semaphore **只保護「誰在操控畫面點擊」，不保護「同時寫檔案到 Detail 資料夾」**——2026-07-27 一次探測腳本執行期間跟24hr常駐的 `RebootV4` 監控寫入同一資料夾產生檔案鎖衝突，導致 `RebootV4` 出現兩次 `CapturePic Error: Permission denied`，連帶延誤了當輪 Nikke 排程啟動。之後驗證改動應改成「部署後被動等真實排程跑、事後查log」，不要用即時探測腳本。

## undefined-function-infinitepassgetcheck

`InfinitePass()`（`Nikke.py:240`）呼叫一個從未被定義過的函式 `InfinitePassGetCheck`，會直接 `Exception Error: global name 'InfinitePassGetCheck' is not defined` 崩潰。2026-07-27、2026-07-28都各出現過一次，watchdog（RebootV4）能在數分鐘內偵測並自動重啟，沒有造成資料損失，但這是一個尚未修的 pre-existing bug，跟其他改動無關，遇到時不要誤判成新改動造成的問題。

## runcmd-cmd-window-dependency

`utility.RunCMD()` 的實作是「在遠端桌面（ASUS BX303U）上用圖片比對找到 CMD 視窗（`1734311968999.png`），再用 `slow_type` 打字輸入指令」。**遠端機器重啟後 CMD 視窗不會自動恢復**，此時 `RunCMD` 找不到圖片會靜默 Fail（只寫 log `RunCMD Fail: <cmd>`）、不觸發任何 exception，整段呼叫直接跳過。

後果連鎖：`RebootRemote()`（`utility.py:122`）內部呼叫 `RunCMD("C:\Tools\Reboot.bat", 300)`，因此 CMD 視窗消失時連重啟指令也會一併失效。2026-08-14 早上，`BackTitle_WhileForceBreak` 觸發 `RebootRemoteByChrome` 重啟後，CMD 視窗未恢復，導致 `RunCMD Fail` 從 04:40 持續到 12:01（約 7.5 小時），nikke_launcher_hmt.exe 連續失敗。

決定暫不修此 bug（2026-08-14）。根本修法方向：讓遠端機器開機自動開 CMD 視窗（startup folder），或讓 `RunCMD` 找不到視窗時用 Win+R 主動開一個。

**診斷 log 特徵：**
- `RunCMD Fail: C:\NIKKE_HMT\Launcher\nikke_launcher_hmt.exe` — CMD 視窗不在
- `RunCMD Fail: C:\Tools\Reboot.bat` — RebootRemote 也受影響
- `RunCMD cmd: C:\NIKKE_HMT\...` — 成功（CMD 視窗已恢復）

## exitapp-rightclick-no-timeout-fixed

`ExitAPP()`（`Nikke.py:1253`）在右鍵點擊 NIKKE 工作列圖示（`1729579032719.png`）後，若找不到預期的右鍵選單項目（`1729579070985.png`），原本設計是無限 `while True` 迴圈重試，**沒有最大重試次數上限**，會永久卡住。

2026-08-14 以標準 `WhileForceBreak` 模式修復：加入 `tmp` 計數器，`tmp > 10` 時改呼叫 `utility.RebootRemote()` 並 `break`，新增 log 特徵 `right click WhileForceBreak`。修復後邏輯與腳本其他函式的 while guard 模式一致。

**修復後 log 特徵：** `ExitAPP right click WhileForceBreak`（出現代表已超過 10 次重試，已走 RebootRemote 退出）
