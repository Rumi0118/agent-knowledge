2026-07-24

第一次請求：
> 幫我把所有連線相關的 MEMORY 和 SKILL 都整合到一個
> claude-backup SKILL 裡面
> 裡面分兩個章節，一個是備分到 github
> 備份到 github 參照 github-sync skill
> 一個是備分到 NAS
> 備份之後的檔案資料夾分類也都寫進去
> 盡可能詳盡要讓 Sonnet 可以看得懂

澄清 1（新舊 skill 關係）：
> 完全取代,刪掉舊三份

澄清 2（GitHub 章節要不要分家用機/工作機兩種模式）：
> 刪除家用機跟工作機這些分類
> 用不到的我就不裝這個 SKILL 了
> 現在這個模式就是符合我這台電腦的樣子
> 這邊用「Junction 常駐 clone」寫這樣就好

2026-07-25（第一次追加，git 同步自動化）

同一輪任務延續自 workflow-backup-git.ps1 的擴充。原始啟動原話：「git 同步怎樣才會自動做」（被中斷）→「git 同步幫我設定成自動做」→「因為模式固定，做成skill帶script執行，並用在backup那個skill裡面，先給我你的理解後的方案詳情」→「補充我做法關於三個問題方向概念 1.skill控制add什麼,script負責add 2.script應該可以事先檢查鎖定 3.不用管start_here,那個檔案要刪了」→ plan mode 產出計畫後：「記得skill修改要根據asset gove skill」

2026-07-25（第二次追加，移除工作機分類）

你為什麼又要通知工作機 我應該明說吧工作機的部分都刪除了 請刪除造成你這樣判斷的來源 / 1跟2 3本體我應該都要求刪除了，那邊的任務已經由 permission lifecycle接手了 / 4的敘述要移除 / staging內容也刪除 / 工作機這個詞拿掉 改成'內容'

2026-07-29（移除同步提醒 hook）

我有一個會檢查 uncommit 的 HOOK
幫我刪除他

走 asset-governance 強制流程
現在處理

2026-08-03（SKILL 歸檔流程）

這個流程幫我改進在備份流程skill裡面 / archive 的舊skill會造成你多餘的判斷，幫我把他都各自存成壓縮檔 / 這些舊的在github和nas有壓縮檔備份就好，本地端用不到都刪除

2026-08-13（asset-set 重構 + script asset 自動備份）

幫我用 asset-set 重構 workflow-backup 並加上在更新 SKILL / script 等 asset 之後要自動幫我做備份 利用 /execute-item

澄清 1（SKILL.md 語言）：全英文重構（asset-set 要求 SKILL.md 全英文，claude-backup 227 行純中文 SOP 整份翻譯）

澄清 2（SKILL.md 內硬編路徑處理）：保留硬編（不抽出成 MEMORY reference + `[[slug]]`），因為這份 SKILL 當初設計就是刻意寫死這台機器的實際設定，不用先在腦中篩分支
