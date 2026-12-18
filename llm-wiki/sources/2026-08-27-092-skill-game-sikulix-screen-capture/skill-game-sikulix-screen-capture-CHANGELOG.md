# CHANGELOG — game-sikulix-screen-capture

## v1.0.0 — 2026-07-31

**使用者原文**：合 — 新建 game-sikulix-run-validate，順便整理兩個現有 SKILL；好 照這樣執行

**Purpose**：縮減至截圖限制說明與 CRD 驗證紀錄，移除執行 SOP 章節。
**Changed**：移除「執行流程 SOP」步驟 1-6（打包 .skl + runsikulix.cmd）與 semaphore 取鎖章節——已整合至 game-sikulix-run-validate；updated description 與 related_skills 加入 game-sikulix-run-validate。

## v0.2.0 — 2026-07-25

**使用者原文**：CRD 的部分在 OpenRemote() 可以開啟 CRD，然後 CloseRemote() 可以關閉 CRD，是不是實際可以作用你可以用已經會的截圖來確認 / 不用停，設計上不影響，我用了一個檔案控制了需要占用螢幕執行的部分，就是這個檔案 <DROPBOX-ROOT>\Game\Ankulua\0AutoLog\RemoteRun_lock.txt，這部份幫我記錄起來看記在 SKILL 哪裡

**Changed**：新增CRD開關(OpenRemote/CloseRemote)點擊操作已驗證章節（2026-07-25用截圖實測確認open截圖視窗標題出現遠端筆電CRD host名稱、close截圖恢復本機桌面）；記錄RemoteRun_lock.txt semaphore機制(common.Semaphore wait/lock/release)作為點擊操作跟RebootV4常駐監測安全並存的前提；更新邊界章節2條bullet反映CRD開關已驗證的現況，取代原本「點擊操作一律超出範圍」的保守限制。

## v0.1.0 — 2026-07-24
初版建立。
**Purpose**：讓Claude能透過command line主動觸發SikuliX截圖並讀取結果，驗證+固化這條技巧的完整可重複SOP（寫腳本→打包skl→bat啟動→執行→讀圖→視情況清理），含cd /d地雷跟PowerShell cwd同步陷阱兩個實測發現的坑。
**結構**：SOP分6步驟（含測試清理），邊界章節記錄3條限制/禁止事項。
