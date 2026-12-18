---
title: Dropbox Sync Layer
type: summary
tags: [game, sikulix, dropbox, sync, storage, decision-history]
created: 2026-08-26
updated: 2026-08-26
sources:
  - sources/2026-08-26-028-memory-home-project-sikulix-game-automation/memory-home-project_sikulix_game_automation.md
status: active
---

## Thesis

遊戲自動化系統當年整套放在 Dropbox，是為了「遠端編輯能同步回來」＋「在外面能看即時 log」——當時還不知道 git。長期下來 Dropbox 的 Smart Sync／線上專用機制（NTFS reparse point）成為多類故障的共同根因。2026-07-21 定案改用 `com.dropbox.ignored` 讓 Dropbox 停止管理工作資料夾，另建單向橋接鏡像供離家瀏覽。**此頁記錄的是決策史；截至 2026-08-20，家用機已無 Dropbox 客戶端**，同步改由 NAS 端負責（見 [[Game Automation System]]「架構事實更正」）。

## Evidence

### 兩個原始痛點（長期累積）

1. Nox 模擬器的 log 同步回主機時，偶爾跟 Dropbox 卡住權限，不確定是哪一端鎖住的
2. SikuliX 專案資料夾偶爾突然大量丟失圖片，過去都是手動從 Dropbox 線上版本歷史找舊檔救回

這兩點是「一直想找 Dropbox 替代方案」的直接動機。

### 四個症狀同一根因（2026-07-21 統整）

Smart Sync／線上專用靠 NTFS reparse point（`FILE_ATTRIBUTE_RECALL_ON_DATA_ACCESS`）把檔案虛擬化成「看起來存在、內容要向 Dropbox 服務要」的佔位檔。檔案被外部程序頻繁寫入／建立／刪除，或 Dropbox 服務被強制關閉重開時，容易 race condition：

1. Nox log 同步鎖定衝突
2. SikuliX 圖片偶爾大量丟失（懷疑佔位檔在某次同步／重連時被誤判為可回收）
3. Dropbox 關閉重開留下殭屍行程（`taskkill /F` 可能沒收乾淨 Smart Sync 子行程）
4. git 物件寫入隨機失敗——**已確認**：`.git` 內部資料夾被即時轉成 reparse point

第 4 點的處置：`git init --separate-git-dir` 把 git-dir 移到 `<GIT-DATA-ROOT>\game-automation.git`，工作目錄留在 Dropbox 路徑不動。

**附帶佐證**：驗證過程中觀察到 `Sikulix.dota.v1.4`、`Ankulua` 這些現役工作資料夾平常顯示的是 ☁️ 線上專用狀態（不是綠勾勾完整同步），只有被存取時才臨時下載內容——與 root cause 推論吻合。

另實測發現：Dropbox 本身沒開時，讀取線上專用佔位檔會失敗甚至產生**損毀的複製結果**；重開 Dropbox 後問題消失。

### 架構認知修正（2026-07-21）

遠端筆電**只負責跑遊戲本身**，不會有腳本或 log 在那一端——SikuliX 腳本執行與 log 產生全部都在家用機本機（透過 CRD 操作遠端畫面）。

因此 Dropbox 的真正用途被改寫：不是「家用機↔遠端筆電」兩台機器互相同步，而是讓人**在外面時能確認系統運行狀態、臨時改腳本**。核心需求是「離家時的行動裝置存取」。

### 候選替代方案評估

**Synology Drive 降級（使用者親身經驗）**：過去實際用過，同步錯誤會留存好幾份 conflict 複本**而且不停增加**，不會自動收斂清理。因此從候選首選降級。

**更根本的洞察**：Dropbox（佔位檔）與 Synology Drive（conflict 複本累積）踩到的都是「**持續雙向同步工具**處理**頻繁被改寫的檔案**（尤其 log）」的通病——不管換哪套雙向同步軟體，只要 log 走雙向 sync 都可能重蹈覆轍。

### 關鍵設計原則：拆成兩條單向通道

log 的存取方向其實是單向的——只有家用機在寫，人在外面只是看，從不反向修改。**單向推送從設計上不可能產生 conflict**（conflict 只發生在雙方都可能修改同一檔案時）。

Ankulua 這邊進一步拆解為兩條獨立單向通道：

| 通道 | 方向 | 即時性要求 |
|---|---|---|
| log | 單向「出」（本機→外部） | 可定期推送（例如 30 秒一次），不需即時 |
| script | 單向「進」（外部編輯→本機執行位置） | 要求 change-detection 觸發，不是週期輪詢 |

同一個檔案不會同時被兩端修改，從設計上就排除了 conflict 複本問題。實作上也更簡單：一個是 push-out（排程複製即可），一個是 watch-and-pull-in（需 FileSystemWatcher 或輪詢比對 mtime）。

### 30 秒推送頻率驗證實驗（2026-07-21）

在夜神關閉的情況下（避免與 Nox 交互干擾），建獨立測試資料夾（本機來源 `<GIT-DATA-ROOT>\dropbox_push_test\`、Dropbox 目的地 `Game\_dropbox_push_test\`），用 PowerShell 模擬「每 30 秒更新本機檔案＋單向複製進 Dropbox」，跑 15 輪約 7 分鐘。

**結果：15/15 輪全數 `is_reparse=False`**（屬性穩定維持 `0x20` 純 Archive，未被轉成雲端佔位檔）、`content_match=True`（內容無損毀）。假設得到初步驗證支持。測試殘留已清除。

**侷限性（不能當完整證明）**：
1. 測試時長只有 7 分鐘；線上專用轉換通常跟「長時間未存取」或「本機空間壓力」有關，長時間尺度風險沒測到
2. 只測單一小檔重複改寫，沒涵蓋 `.git` 問題的真正觸發情境——**短時間內大量建立小檔案**（如 Detail 截圖資料夾）
3. 測試期間 Nox 是關閉的，沒驗證 Nox 同步機制介入時是否一樣穩定

結論：單向推送方向得到支持，但正式導入前應針對「批次多檔案」＋「長時間閒置」再做延伸測試。

### 實作方向的演進與定案

原本設想兩條路：

- **方向 A：改 script/Nox 的工作目錄**——搬到 Dropbox 監控範圍外的本機路徑，需改動所有腳本寫死的路徑（`sys.path.append(r"D:\Dropbox\...")`）。一度定案選這條。
- **方向 B：改 Dropbox 同步設定**——檔案位置不動。查證發現 Windows 有 `CfSetPinState`（Cloud Files API, `cldapi.dll`）可腳本呼叫，理論可行，但語意不確定（pin 是否真能避開 race condition，還是只保證 hydrated）且未實測，暫不採用。

**最終定案（2026-07-21）：改用 `com.dropbox.ignored` 忽略標記，取代方向 A/B。** script/log 實際位置完全不動（省掉方向 A 最大的工程），改用 Dropbox 官方支援的擴充屬性（ADS）讓 Dropbox 對該資料夾徹底停止管理；另用單向橋接腳本把 log 複製到一個新建、仍正常同步的鏡像資料夾供離家瀏覽。

### `com.dropbox.ignored` 實測驗證（2026-07-21，完整通過）

- `Set-Content -Path <folder> -Stream "com.dropbox.ignored" -Value "1"` 在這台機器的 **PowerShell 5.1** 測試（檔案層級＋資料夾層級都測），寫入／讀回都成功。網路上有討論說 PS 5.1 不支援，**實測沒有這個問題**。
- **本機端確認**：File Explorer「狀態」欄位圖示變成**灰色減號**（忽略中），明確區別於雲端專用（藍色雲朵）與完整同步（綠勾勾）。
- **雲端端確認**：dropbox.com 網頁版檔案列表裡，設定忽略的測試資料夾完全沒有出現，證實真的從雲端／其他裝置移除。
- 測試資料夾 `Game\_dropbox_ignore_test\` 已清除。

## Timeline

- 系統建立初期：整套放 Dropbox，兼職版本同步（當時不知道 git）
- 2026-07-20：建 git repo 時發現 `.git` 被轉 reparse point，改用 `--separate-git-dir`
- 2026-07-21：四症狀同根因統整；Synology Drive 降級；單向通道設計原則成形；15 輪推送實驗通過；`com.dropbox.ignored` 定案並實測通過
- 2026-08-20：**架構事實更正——家用機已無 Dropbox 客戶端**，`D:\Dropbox\...` 成為純本機資料夾（路徑名是歷史遺留）；log 改由 `push-log.ps1` robocopy 到 NAS，再由 NAS 端 Dropbox 客戶端上傳雲端

## Open Questions

- 「批次多檔案」與「長時間閒置」兩種情境的延伸測試從未執行（現行架構已繞開，可能不再需要）
- `com.dropbox.ignored` 的已知限制與 script 單向拉進通道的設計，當時記在 `TODO.md`，未在此展開

## Relationships

- 屬於：[[Game Automation System]]
- 相關：[[Home Infrastructure]]

## Sources

- sources/2026-08-26-028-memory-home-project-sikulix-game-automation/memory-home-project_sikulix_game_automation.md
