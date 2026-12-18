# PURPOSE — game-scheduler

## 使用者原文（逐字保留）

用 plan 模式幫我處理 game-scheduler 裡面的 log 整理機制
我希望達到下面效果
1. 會自動把本機運作位置的 LOG 檔和腳本修改存到 NAS
2. 和 <DROPBOX-ROOT>\Game\MoveLog - local.bat 邏輯相同，定時把 log 存到 NAS 封存省 dropbox 空間
3. 如果文件有從 dropbox 其他地方修改也要套用回來，而不是無腦蓋掉，例如我可能遠端刪除 semaphone或者遠端修改腳本

（追加）把整個 GAME 資料夾就好，就不用做一堆 MAPPING
（追加）只有 log archive 是針對 0AutoLog 這樣
（追加）log archive 還要排除 KEEP 資料夾
（追加）timer 15分鐘改5分鐘
（追加）完成之後幫我開一個 subagent 驗證 README 和實際運作相符

## 背景 / 問題

目前 dropbox-game-bridge 用兩個獨立 Task Scheduler 排程（GameLogBridge_Push / GameLogBridge_Pull）把 Log 和腳本在本機 D:\DropboxRealSync\ 和 <DROPBOX-ROOT>\Game\ 之間橋接，機制複雜、路徑分散；本機修改的腳本（如 Nikke.sikuli、GirlsFrontline lua）不會自動推到 NAS，只有從 NAS 拉回，在手機上看不到最新版。

## 目標

1. 把整個 Game 資料夾（含 log、腳本、bat 等）每 5 分鐘雙向同步到 NAS <NAS-DROPBOX-ROOT>\Game\（/XO，較新者勝）
2. Log 封存：0AutoLog 內 ≥1 天舊 log /MOV 搬到 NAS OldData，排除 KEEP 資料夾，Detail 先執行
3. 右鍵選單新增「🔄 立即同步 Game 資料夾」和「📋 查看規則」
4. README 新增程式 INDEX、觸發規則、同步規則章節
5. 停用 GameLogBridge_Push / GameLogBridge_Pull 兩個舊 Task Scheduler 排程

## 非目標

不做子目錄 mapping 或分層路徑處理；不立即刪除 D:\DropboxRealSync 和 dropbox-game-bridge（觀察穩定後再處理）；不做 log 2 分鐘高頻推送（統一 5 分鐘 Tick）

## 設計決策

整個 Game 資料夾一個函式（Invoke-GameSync）處理雙向同步，不拆 log/腳本兩條路；LogArchive 單獨針對 0AutoLog（對應現有 MoveLog - local.bat 邏輯），排除 KEEP；/XO Pass 1 → Pass 2 序列執行確保本機版優先；背景 Job 避免 WinForms UI 凍結；Game 資料夾不是 Dropbox 同步資料夾（實際 Dropbox 是 D:\DropboxRealSync\），新機制直接寫 NAS 不需中繼。
