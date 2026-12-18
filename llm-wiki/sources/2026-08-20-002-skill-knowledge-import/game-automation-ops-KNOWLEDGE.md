# KNOWLEDGE

## game-folder-dropbox-arch（2026-08-20 使用者確認）

**家用機無 Dropbox 客戶端**：`<DROPBOX-ROOT>\Game\` 是純本機資料夾，Dropbox 字眼只是歷史遺留命名，家用機從未安裝 Dropbox 客戶端。使用者計劃未來改名，但涉及大量腳本路徑，短期不動。

**唯一 Dropbox 上傳端**：NAS (<NAS-IP>)，裝有 Dropbox 客戶端，負責把 NAS 上的檔案上傳到 Dropbox cloud。

**`D:\DropboxRealSync` 從一開始就是死路**：從未接上任何 Dropbox 客戶端，push-log.ps1 對它的 robocopy 白跑，已於 2026-08-20 移除。

**log 封存實際流向**：
```
家用機 D:\Dropbox\...\0AutoLog
   ↓ push-log.ps1 /MOV /MINAGE:1（每 10 分鐘，從 2 分鐘降頻）
NAS <NAS-SMB>\OldData\00 Old Game Log\Record
   ↓ NAS Dropbox 客戶端上傳
Dropbox cloud → 手機瀏覽
```

**設計缺口（未解）**：/MINAGE:1 只移昨日以前的 log，今日 log 永遠留在家用機，NAS Dropbox 無法上傳。今日 log 是否有另外的路徑抵達 NAS 待確認。

**bat-fix-2026-08-04 的補充**：那條知識裡提到「Dropbox Smart Sync 路徑短名執行問題」——由於家用機無 Dropbox 客戶端，Smart Sync 本身不適用，但路徑裡有 Dropbox 字眼、且 cmd.exe 對這類長路徑名仍需完整引號，修法（完整引號路徑）本身仍正確。

---

## bat-fix-2026-08-04

**根因（雙重）**：
1. `cd` 未加 `/d` 旗標：cmd.exe 繼承 PowerShell 的 CWD（C:），`cd D:\...` 只改 D: 的當前目錄，不切換作用磁碟，bat 繼續在 C: 跑，找不到 `runsikulix.cmd`，約 1 秒結束。
2. Dropbox Smart Sync 路徑短名執行問題：即使 `cd /d` 成功，cmd.exe 仍無法以短名 `runsikulix.cmd` 在 Dropbox 路徑執行 `.cmd` 檔，必須用完整引號路徑。

**修復**：`cd /d D:\...\SKL\` + `"D:\...\SKL\runsikulix.cmd" -r ..\<Name>.sikuli`

**觸發點**：commit `18be879`（2026-08-03）把 bat 從 `.skl` 格式改成 `..\<Name>.sikuli` 資料夾格式，舊 `.skl` 呼叫方式剛好繞開了這兩個問題。

---

## finish-semaphore-pattern

**路徑格式**：`Ankulua\0AutoLog\Detail\<Project>_<Project>_<date>_Log.txt`

**辨識關鍵**：Project 名稱重複兩次（`<Project>_<Project>_<date>`）。一般 detail log 是 `<Project>_<date>_Log.txt`（不重複），外觀相似，務必注意。

**建立時機**：由 `common.Semaphore(path, "lock")` ONLY 在 session 完整跑完時寫入。中途崩潰或 watchdog 重啟不會建立，下次排程會重新觸發。

**Bahamut 特殊**：Bahamut 的 `finish_path` finish semaphore 保留（跟 running semaphore 不同），2026-08-08 semaphore deadlock 修復時刻意未移除。

---

## gf2txt-1sec-diagnosis

**適用範圍**：僅 Nikke.bat 和 GF2.bat（這兩個 bat 有 `echo [%date% %time%] Done. >> D:\GF2.txt`）。

**判讀規則**：Done 在 1 秒內出現 = SikuliX 從未啟動（bat 中途失敗）；正常執行歷時數十分鐘。完全沒有 Done = bat 還在跑或根本沒被呼叫。

**Bahamut / Ankulua / PokeCard**：bat 無此行，不能用此方法診斷。

---

## nikke-runcmd-dependency

**問題**：Nikke.py 的 `RunCMD` 函式透過圖片比對找到遠端桌面上預先開啟的 CMD 視窗才能執行指令（含 `nikke_launcher_hmt.exe`）。重開機後 CMD 視窗不會自動恢復，導致 `RunCMD` 靜默失敗，`nikke_launcher_hmt.exe` 連續重試數小時。

**症狀**：log 裡 `nikke_launcher_hmt.exe` 反覆出現但 LoginCheck 從未成功。

**緩解**：重開機後手動在遠端桌面開一個 CMD 視窗。

詳見 `[[game-sikulix-nikke]]` KNOWLEDGE.md：`runcmd-cmd-window-dependency`。

---

## gf2-task-toggle-not-a-diff-error

**說明**：GF2.py 底部有一個使用者用註解切換要跑哪個任務的區塊（BackTitle / LimitEvent / exit 等）。這是使用者刻意手動操作的，首次 git commit 或每次切換後 git diff 顯示這段有變動是正常行為，不是資料損毀或誤蓋。

**注意**：之後看到這段顯示 diff，先確認是不是使用者在切換任務，不要自行「修正」。

詳見 `[[game-sikulix-gf2]]` KNOWLEDGE.md：`manual-task-toggle-block-not-a-diff-error`。

---

## screenshot-naming-convention

**命名格式**：`<game>-<element>.png`（全小寫，連字號分隔，不含 flow 名稱）

**game 前綴**：`nikke`、`gf2`、`pokecard`、`bahamut`、`ankulua`、`rebootv4`、`common`

**element**：1–3 個詞描述畫面上該圖對應的 UI 元素（例如 `lobby`、`buy-button`、`selfpvp-s2-button`）

**策略**：不一次性批量改名（量太大）；改名時機是維護時「摸到哪個 sikuli 資料夾就順手改掉你打開的圖片」——identify → rename → 更新同資料夾內所有 `.py`/`.html` 引用 → `git add` 只含改名的檔案 → commit `rename: <game> <old> → <new>`

**範圍**：僅 SikuliX `.sikuli` 資料夾（Nikke / GF2 / PokeCard / Bahamut / RebootV4 / common libs）；Ankulua 圖片清理是獨立 TODO #20，不在此範圍。

**雷區**：不要改名你沒有打開確認過的圖片——先肉眼確認元素再改名，避免誤命名。

---

## openbox-behavior

**所在位置**：`Nikke.sikuli/Nikke.py` — `OpenBoxItem` / `OpenBox` / `OpenBox2`（優化版）

**導航邏輯（`OpenBoxEnter`）**：
- 先用 `exists("1779258062428.png", 0)` 確認是否已在開箱畫面（sec=0 = 立刻判斷，不等待）
- 如果不在 → `BackTitle()` 回主畫面 → `pic_click("1776656992520.png")` 點進開箱入口
- 重試上限 5 次（`for _ in range(5): ... else: WhileForceBreak`）

**原版 `OpenBoxItem` bug**：`WhileForceBreak` 的 log 函式名稱硬寫成 `'FrontlineBaseRecycleRoomUpdate'`（複製貼上殘留），優化版 `OpenBoxItem2` 已修正為 `'OpenBox'`。

**ItemCheck 用途**：點選物品後確認畫面有出現 `ItemCheck` 圖（表示點到對的道具）；若不見 → 關閉對話框 + return False，不執行後續操作。這是防止誤點的安全檢查，不是「物品是否存在」的偵測。

**ItemSelect（可選）**：`Pattern(...).targetOffset(x, y)` 格式；用途是點「最大數量」或「全選」按鈕。`False` 表示該物品不需要選擇數量（直接使用全部）。

**特殊選擇器**：
- `recycle_item_select`（`1779260224771.png` + offset）：資源回收類道具，出現時點 3 次確認
- `skill_book_select`（`1779256395535.png` + offset）：技能書類道具，出現時點 10 次確認

**優化模式（`OpenBox2`）**：以 `BOX_ITEMS` 資料表取代 16 次重複的 `savelog + OpenBoxItem` 呼叫，結構同 `FrontlineBaseRecycleRoom` 模式。原版 `OpenBox` 保留，未來驗證無誤後可替換呼叫點（`Nikke.py:1311`）。
