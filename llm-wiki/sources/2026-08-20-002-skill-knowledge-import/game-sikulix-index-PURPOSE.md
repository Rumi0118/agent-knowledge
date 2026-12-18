# PURPOSE

## 使用者原文（逐字保留）

計畫步驟 2（GroupA），需走 asset-governance new mode。
觸發時機：開始任何遊戲自動化任務前，作為入口索引查閱現有資源。
內容結構：
  架構（SikuliX 本地操控遠端畫面/Ankulua/Nox）
  現役腳本（Nikke.py/GF2.py/PokeCard.py/GF.py/RebootV4.py）
  關鍵路徑（腳本根目錄/0AutoLog/<GIT-DATA-ROOT>\game-automation.git/SKL目錄）
  重要規則（git add 只加指定檔案、開工前先掃各 game script 的本地函式定義）
  工具清單（game-sikulix-skl-deploy/screen-capture/template-recapture/nikke-limited-event-recapture/game-log-bridge）
  可查資源（memory home/project_sikulix_game_automation.md + game-log-query.ps1）
啟動：/asset-governance 建立 game-sikulix-index

## 背景 / 問題

每次開始遊戲自動化任務，需要從記憶或多個分散的 memory/SKILL 拼湊系統現況——腳本在哪、路徑是什麼、git 操作規則、現有工具清單。沒有單一入口索引，新 session 開工前需要反覆重新定向，容易遺漏細節（例如 git add 不加 -A 的規則、每支腳本需要掃本地 def 的要求）。

## 目標

提供一份開工前可快速查閱的系統索引，涵蓋架構、現役腳本、關鍵路徑、重要規則、可用工具清單與可查資源，讓每次任務開始時能在一個地方取得完整背景定向，不需要再拼湊各處分散的資訊。

## 非目標

- 不是任何具體任務的 SOP，不包含步驟指引（步驟在各功能型 SKILL）。
- 不是教學文件，不解釋基礎概念。
- 不取代各功能型 SKILL（game-sikulix-skl-deploy/screen-capture 等）的詳細說明，這裡只指向它們。

## 設計決策

索引獨立成一個 SKILL 而非嵌入各功能型 SKILL：系統路徑或腳本清單異動時只需更新一處，不需要逐個功能型 SKILL 同步。

## 新功能追加 — 2026-07-31

**使用者原文（逐字保留）**：

game-sikulix-index SKILL 的「可查資源」表格和「log 查詢常用指令」區塊裡，game-log-query.ps1 的路徑寫的是 dropbox-game-bridge\game-log-query.ps1（錯），正確路徑是 <WORK-SCRIPT>\game-log-query\game-log-query.ps1。GroupD 執行 log 驗證時踩到此 bug，修正後繼續執行。

## 新功能追加 — 2026-07-31

**使用者原文（逐字保留）**：

game-sikulix-index 幫我補充 這個 SKILL 裡面有 GF 和 GF2 GF 的用途是簡單單項的重複小工作，點擊本機上的夜神模擬器裡面的少女前線1代 GF2 的用途是完成每日任務，Chrome Remote 點擊遠端筆電上面開起來的少女前線2追放的PC版程式 / ASUS TS10 那個架構只是構想沒有實行，我剛剛補充的是現況 / <DROPBOX-ROOT>\Game\Ankulua\GirlsFrontline，這邊裡面就是 GF 用的每日任務腳本，但是他是用夜神模擬器裡面開啟 ankulua 獨自執行，記在這個條目可能混亂 / ankulua 和 sikulix 的交集只有在 rebootV4 裡面會去觸發點擊 ankulua app icon("1697446410799.png")，和 ankulua 懸浮開始按鈕(Pattern("1697446584877.png").similar(0.80))，讓 ankulua 開始工作

## 新功能追加 — 2026-07-31

**使用者原文（逐字保留）**：

NIKKE 是遠端到筆電執行 NIKKE 的PC端程式 / PokeCard 的執行環境現況是是遠端到筆電執行 MUMU 模擬器

## 新功能追加 — 2026-08-02

**使用者原文（逐字保留）**：

遊戲點擊 你這邊 agent 在運作的時候都會偵測到 rebootv4 然後把他當作阻礙 rebootv4 主要的任務是維持所有的自動化能夠按時執行 現在有兩個方向處理 1. 讓 agent 正確認知 RebootV4 不是阻礙 2. 把背景確認的改成其他的排程檢查不要用 sikulix SKL 我偏好第二點 因為目前用的 agent 很難辦到第一點我每次提點有點厭煩了 這件事情幫我 PLAN 之後加到 TODO；只把程式執行的部分存成 powershell 點擊的部分一樣還是交給 sikulix 來處理 所以 ankulua 可能會需要一個 sikulix 專案 巴哈姆特點擊也會需要一個 sikulix 專案 把前後權責切割乾淨；這些內容邏輯都要記錄到 game-sikulix-index 裡面整理

**背景**：Claude agent 每次運作時偵測到 RebootV4（24/7 SikuliX 排程看門狗）就當成阻礙，導致使用者每次要提醒 agent 不要干擾 RebootV4。game-sikulix-index 缺乏明確說明「排程/觸發」與「點擊/執行」責任切割的架構章節。

**目標**：v1.3.0 新增排程責任拆分架構說明（排程 → PS Task Scheduler；點擊 → 各自獨立 SKL）；明確標示 RebootV4 不是障礙。

**非目標**：本次不改 RebootV4 程式碼本身；不實作 game-scheduler.ps1 或新 sikulix 專案（另有獨立子任務）。

**設計決策**：選擇方向 2（排程改 PowerShell）而非方向 1（教 agent 認知 RebootV4），原因：方向 1 難以對 agent 持久有效，使用者每次提點很耗精力。Ankulua 須先取得 semaphore 再動螢幕；Bahamut 完成後寫 finish semaphore——兩項關鍵設計同步記錄進 SKILL。

## 新功能追加 — 2026-08-03

**使用者原文（逐字保留）**：

幫我在 <DROPBOX-ROOT>\Game 建一個資料夾把 TASK3 成果放進去，用 asset-governance 流程確認裡面該有的 README 之類的文件都要有，然後在 game-sikulix-index 標註好索引和提示 / PURPOSE 要加上，為了方便管理，也避免往後 agent 要修改處理 sikulix 的時候搞混，要把排程和 sikulix 脫鉤

**背景**：game-scheduler.ps1（WinForms 工具列常駐排程程式）已完成並部署到 <DROPBOX-ROOT>\Game\game-scheduler\。SKILL 中現有的「排程責任拆分」段落仍標記「計畫中」，路徑也指向舊的 work-script 來源。此外，排程與 SikuliX 點擊過去混在 RebootV4 一支程式裡，agent 每次作業都容易把兩件事搞混。

**目標**：v1.3.1 移除所有「計畫中」標記，改為已部署狀態；更新 game-scheduler 路徑至 Game/game-scheduler/；新增 PokeCard.skl 到 SKL 路徑清單；在可查資源加入 game-scheduler README.md；排程方式描述從「Task Scheduler」改為「WinForms 工具列常駐」。

**非目標**：不改 game-scheduler.ps1 程式邏輯；不實作 Nikke.bat/GF2.bat（仍維持 RebootV4 現況）；不動其他 SKILL。

**設計決策（補充）**：patch 版本（v1.3.1），只更新文字狀態標記和路徑，不改 SKILL 內容結構或邏輯。排程與 SikuliX 脫鉤的根本原因（使用者原話）：「為了方便管理，也避免往後 agent 要修改處理 sikulix 的時候搞混，要把排程和 sikulix 脫鉤」——排程邏輯（何時觸發、是否完成）由 game-scheduler.ps1 獨立管理；SikuliX 只負責螢幕點擊、對排程無感知。兩者通過 semaphore 鬆耦合而非緊耦合在同一支程式。

## 新功能追加 — 2026-08-04

**使用者原文（逐字保留）**：

他在 rebootv4 裡面，game-scheduler 就是把rebootv4 裡面的東西拔出來寫的，請去讀 game-sikuix-index，如果這邊沒有標註這件事情的話請幫我記錄起來，我已經不是第一次講解了。現在的方向是要把 RebootV4 的內容搬出來給 game-scheduler 讓他可以獨立運作，我預期他要可以取代 RebootV4。

**背景**：game-sikulix-index 未記錄 restartNox() 來自 RebootV4.py、以及 game-scheduler 是從 RebootV4 拔出排程判斷邏輯另立的、最終計畫是 game-scheduler 取代 RebootV4（遷移尚未完成）。每次查 GF 問題都要重複解釋這個脈絡。

**目標**：v1.3.2 補記：(1) restartNox() 目前定義在 RebootV4.py，尚未遷移至 game-scheduler；(2) game-scheduler 是從 RebootV4 拔出排程觸發邏輯另立，目標是完整取代 RebootV4；(3) GF Ankulua Lua 腳本不含 restartNox()，目前依賴 RebootV4（外層）提供 Nox 重啟能力，game-scheduler 完整取代前此能力缺口仍存在。

**非目標**：本次不遷移 restartNox() 到 game-scheduler（另有規劃）；不改動 RebootV4.py 或 GF Lua 腳本。

**設計決策**：patch 版本（v1.3.2），只在 SKILL.md 的「SikuliX / Ankulua 交集」和「排程責任拆分」段落補記說明，不改結構。
