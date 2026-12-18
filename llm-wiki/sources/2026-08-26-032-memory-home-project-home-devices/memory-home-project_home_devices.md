---
name: project-home-devices
description: "家用實體裝置統一清單（遊戲點擊+HA共用的裝置事實來源），含桌機規格與ASUS TS10 VivoStick"
metadata:
  type: project
---

## 用途

家用相關實體裝置的統一清單。獨立存放的原因：遊戲點擊(SikuliX/Ankulua)跟Home Assistant都會處理到同一批實體裝置，裝置規格分散寫在各自的project memory裡容易漂移——這裡當作單一真相來源，其他memory提到具體裝置時改用連結（`[[project-home-devices]]`）指過來，不重複記規格。

## 裝置清單

### ASUS TS10 VivoStick

- 狀態：閒置，尚未決定用途
- 2026-07-24 使用者提出：可以評估拿來運用（例如當作跑遊戲自動化腳本的獨立裝置，避免佔用桌機，見 `workflow-backup/TODO.md`「[遊戲點擊] 評估用VM跑腳本避免佔用桌機」項目）
- 規格/型號細節尚未記錄，待後續補充

### 家用機桌機（本機）

- CPU：Intel i5-4460 @3.2GHz，4核4緒，無超執行緒（2014年代機型）
- 記憶體：總共15.9GB
- 硬碟：C槽465GB、D槽149GB、E槽1000GB
- 虛擬化：CPU韌體VT-x已開，但Hyper-V/Virtual Machine Platform刻意關閉——為了不跟Nox模擬器衝突，見 `[[project-cowork-nox-conflict]]`（Cowork當初也是同一個原因被卡住）
- 用途：24hr常駐跑 `RebootV4.sikuli` 監測、透過Chrome Remote Desktop遠端操作另一台筆電上的遊戲畫面，詳見 `[[project-sikulix-game-automation]]`
- 同一台機器上還用Windows VM架設官方HAOS（Home Assistant OS），見下方「Home Assistant主機」
- 2026-07-24資源快照（單次量測，非即時狀態，之後若要判斷「現在能不能再加負載」建議重新量測而非直接引用這份）：
  - 可用記憶體剩0.8GB，Windows已啟動Memory Compression，代表當時記憶體吃緊
  - 佔記憶體最多的行程：NoxVMHandle(617MB)、多個claude session(合計約800MB)、Dropbox(291MB)、Windows Defender(284MB)、兩個java/Sikulix引擎(453MB)、兩個chrome(360MB)
  - 這次量測是為了評估「加開VM跑腳本」是否可行而做，結論記錄在 `workflow-backup/TODO.md`「[遊戲點擊] 評估用VM跑腳本避免佔用桌機」項目裡

### 洗衣機（Electrolux UltimateCare 700 Wash&Dry）

- 型號：Electrolux UltimateCare 700 Wash&Dry（洗脫烘一體機）
- 2026-07-24 使用者補充型號
- 待評估：整合進 Home Assistant，見 `workflow-backup/TODO.md`「`[HA]` 評估伊萊克斯洗衣機整合進 Home Assistant」項目——是否支援本地控制或只能走雲端、官方App/是否有公開API或HACS整合，都還待查證

### 掃地機器人（Ecovacs N9+）

- 型號：Ecovacs Deebot N9+
- 2026-07-24 使用者補充型號
- 待評估：是否整合進 Home Assistant（同洗衣機，本地控制 vs 雲端、官方App、HACS整合支援都還待查證，尚未開對應TODO項目）

### Home Assistant主機（HAOS）

- 架設方式：家用機桌機上用Windows VM跑官方 HAOS（Home Assistant OS）
- 現況：主控面板(dashboard)呈現方式使用者不滿意，但不熟悉客製化，細節見 `workflow-backup/TODO.md`「`[HA]` Home Assistant 主控面板不滿意，需要協助調整」項目
- 操作偏好：使用者要自己開瀏覽器登入HA(Claude不碰密碼欄位)，登入後Claude協助導覽/點選調整，不是純文字引導

### 智慧插座（Sonoff S31TPB (US) ×4）

- 型號：Sonoff S31TPB (US)，共4個
- 官方App：易微聯（eWeLink）
- 現況：目前透過易微聯雲端服務控制，不是走Home Assistant內網本地整合(local integration)，有延遲/依賴外部服務的疑慮
- 待查證（尚未動手，只是根據型號名稱的一般印象，非已查證資訊）：S31系列是常見Tasmota/ESPHome刷機對象，但這批實際韌體版本是否可刷、刷機是否失去保固、有沒有官方或HACS現成整合可以不刷機就走本地控制，都待查證
- HA面板上目前的痛點：插座卡片版面配置不理想
- 詳見 `workflow-backup/TODO.md`「`[HA]` Home Assistant 主控面板不滿意，需要協助調整」項目

### 萬用紅外線遙控器

- 型號：尚未記錄
- 現況：已整合進HA面板，但按鈕版面配置使用者不滿意
- 詳見 `workflow-backup/TODO.md`「`[HA]` Home Assistant 主控面板不滿意，需要協助調整」項目

### PS5（初代機型）

- 型號：PlayStation 5 最早一代機器
- 2026-07-24 使用者補充
- 用途/待整合方向：尚未記錄

### Switch（初代機型）

- 型號：Nintendo Switch 第一代
- 2026-07-24 使用者補充
- 用途/待整合方向：尚未記錄

### 行動裝置——現役

- Samsung Note 10 Plus
- iPhone 11 Pro
- Lenovo Legion Tab 8.8" 第三代（2026-07-24 使用者確認「3」是指第三代）
- 2026-07-24 使用者補充，用途/待整合方向尚未記錄

### 行動裝置——舊裝置

- iPhone 6 Plus
- iPhone 7
- iPhone 8
- iPad 2
- 2026-07-24 使用者補充，狀態（是否還在用/純保留/待處理）尚未記錄

## 待補充

- 跑遊戲的遠端筆電、本機Nox模擬器尚未搬進本檔，細節仍在 `[[project-sikulix-game-automation]]`。之後如果裝置資料開始在多份memory間重複，可以考慮把那些也搬過來統一管理。
- 萬用紅外線遙控器的實際型號待後續補充。
- PS5/Switch兩台主機使用者只給了機型，還沒說明想拿來做什麼（例如是否也考慮整合進HA、或跟遊戲點擊系統有關），待後續補充。
- 行動裝置（現役+舊裝置）目前只有機型清單，用途、保管狀態、是否要處理（例如舊機出售/資料清除/回收）都還沒談，待後續補充。
