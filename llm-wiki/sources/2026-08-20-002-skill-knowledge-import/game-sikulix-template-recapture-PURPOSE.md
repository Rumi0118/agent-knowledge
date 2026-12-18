# PURPOSE

## 使用者原文（逐字保留）

這邊想要處理 nikke balabala()那邊實際上作用失敗的問題，修改有些細節可以參考限時活動修改的skill，如果是sikulix的通用情況我想要整理起來存，存現有的某個skill或者新建，限時活動專用的部分再留在他專屬的skill裡面

[稍後追加] 上面處理失敗是主目標 下面是並行可以一併處理的部分

[稍後修正] 是balalink()

[step3 選項回答] 不用(推薦)：內容全部是 Bash/PowerShell 檔案系統操作+SikuliX/blablalink.com 特定細節，只能在 Claude Code 用，包成 Cowork 沒意義

## 背景 / 問題

`game-sikulix-limited-event-recapture` 這個既有 SKILL（v0.2.0）裡，§0前置依賴、§2座標系統、§3 grid裁圖、§4導航等待技巧、§5 pic_click隨機點擊機制、§6.2-6.4裁圖技巧、§7部署踩雷，這些內容其實都是通用的「畫面/網頁樣板圖比對失敗時重新截圖+裁圖+寫回+部署」SOP，跟「限時活動」這個觸發情境本身無關；只有 EndDate 過期觸發條件、§6.1 的 MissionSpe 具體案例、活動命名慣例才是限時活動專屬。這次修復 `Nikke.py` 的 `Balalink()`（網站日常任務，非限時活動，因 blablalink.com 改版導致追蹤按鈕樣板圖失效）證實同一套 SOP 可以套用在非限時活動場景，是拆分這兩塊內容的直接動機和第一個實測案例。

## 目標

把通用的樣板圖重抓 SOP 搬到新建的 `game-sikulix-template-recapture` skill，用 `Balalink()` 的實戰過程（連線截圖、grid裁圖定位新版「+追蹤」按鈕與「已追蹤」圖示、一次性 findAll 驗證腳本、部署遇到的空白 IDE 鎖檔問題）當作第二個具體案例補充進去；`game-sikulix-limited-event-recapture` 同步瘦身，只留限時活動專屬的觸發條件、MissionSpe 案例、活動命名慣例，其餘機制章節改成引用新 skill，不重複維護兩份幾乎一樣的 SOP 內容。

## 非目標

不重新設計或驗證 `MissionSpe()` 本身邏輯（那是既有已驗證內容，原封不動搬移，不是重寫）；不處理 GF2.py 對應的限時活動版本探勘（原 SKILL §8 TODO 已明講留待之後）；不動 `FrontlineBaseMissionSetOff()` 這個另一個獨立的 TODO 項目（今天對話一開始誤判過一次目標，已被使用者糾正為 `Balalink()`，跟這次 skill 拆分無關）。

## 設計決策

新 skill vs 併入 `game-sikulix-screen-capture`：使用者選新建，理由是 screen-capture 目前範圍明確限定在「觸發一次截圖」，不含裁圖/導航/部署，硬塞進去會讓該 skill 超出原本邊界。新 skill 不包成 Cowork：內容是 Bash/PowerShell 檔案系統操作+SikuliX/blablalink.com 這台機器特定細節，只能在 Claude Code 用。

## 新功能追加 — 2026-07-29

**使用者原文（逐字保留）**：

上面的處理有沒有值得紀錄到 skill 的部分；好 現在啟動
