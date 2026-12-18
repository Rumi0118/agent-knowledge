---
title: Home Infrastructure
type: entity
tags: [hardware, home, windows, home-assistant, cowork]
created: 2026-08-20
updated: 2026-08-26
sources:
  - sources/2026-08-20-001-memory-import/project_home_devices.md
  - sources/2026-08-20-001-memory-import/project_cowork_nox_conflict.md
  - sources/2026-08-26-032-memory-home-project-home-devices/memory-home-project_home_devices.md
  - sources/2026-08-26-033-memory-home-project-cowork-nox-conflict/memory-home-project_cowork_nox_conflict.md
  - sources/2026-08-26-034-memory-home-reference-memory-dir-is-junction-to-workflow-backup/memory-home-reference_memory_dir_is_junction_to_workflow_backup.md
  - sources/2026-08-26-035-memory-home-reference-plans-folder/memory-home-reference_plans_folder.md
status: active
---

## Overview

家用主機（<CLAUDECODE-ROOT> 所在機器）及相關實體設備清單。作為遊戲自動化系統和 Home Assistant 的核心運算節點。

## 家用機桌機（主機）

| 項目 | 規格 |
|---|---|
| CPU | Intel i5-4460 @3.2GHz，4核4緒，無超執行緒（2014年代） |
| 記憶體 | 15.9GB |
| 硬碟 | C: 465GB、D: 149GB、E: 1000GB |
| 虛擬化 | CPU VT-x 已開；**Hyper-V/Virtual Machine Platform 刻意關閉**（避免跟 Nox 衝突） |
| 主要用途 | 24hr 常駐遊戲自動化、Claude Code |

2026-07-24 資源快照：可用記憶體 0.8GB，Memory Compression 啟動中。主耗：NoxVMHandle(617MB)、Claude sessions(約800MB)、Dropbox(291MB)、java/Sikulix(453MB)。
2026-08-23 快照：RAM 96.2%（15.3/15.9 GB），CPU 累積高（NoxVMHandle 212K 秒正常）。21 個 claude process = 約 2 GB，定期關閉舊 session 是維護習慣。

**⚠️ PC 常駐服務禁止令（2026-08-22 確認）**：記憶體長期接近滿載，**任何新的常駐 server / service 不得跑在這台 PC**，一律部署到 NAS。

## Cowork 無法使用

家用機 Claude Desktop 的 Cowork 功能**永久關閉**。畫面顯示的原文訊息是「**Missing HCS services: HNS, vmcompute**」。

- **根因（2026-07-18 診斷確認）**：缺少 `vmcompute`/`hns` Windows 服務，因為 Windows 選用功能「Virtual Machine Platform」沒有啟用。**硬體/韌體端沒問題**——CPU 虛擬化擴充、韌體虛擬化開關、SLAT、DEP 四項皆通過，純粹是這個 Optional Feature 沒開。
- **決策**：啟用 Virtual Machine Platform（或 Hyper-V）需重開機，而這台機器同時裝了 Nox。虛擬化層容易跟 Nox 衝突，使用者評估後選擇保留 Nox，明確表示「**會影響到 Nox 那就不要動了**」。
- **現況**：系統維持原狀未變更，`vmcompute`/`hns` 服務仍不存在，`HypervisorPresent` 仍為 `False`。
- **操作影響**：Claude Code CLI 不受影響，正常使用。

遇到「Cowork 打不開」不需重新診斷，直接引用此記錄說明原因。**除非使用者主動表示願意犧牲 Nox 或想重新評估，否則不要再建議開 Virtual Machine Platform／Hyper-V。**

## 記憶體目錄架構（junction）

`<USER-HOME>\.claude\projects\C--ClaudeCode\memory` 是 **Windows directory junction**，實際指向 `<LEGACY-BACKUP-REPO>\memory`。

**重要含意**：
- 對任何一個路徑的編輯都立即反映到另一端（同一 inode）
- 撰寫操作這兩個路徑的腳本時，**不能假設兩邊是獨立複本**，驗證時很可能透過 junction 讀到同一份
- `memory-deploy` 複製 `common/`、`home/` 到根目錄時，目標仍在 `workflow-backup/memory/` 底下
- **這解釋了 `memory-deploy` 為什麼常在覆寫 `MEMORY.md` 那一步撞到「檔案正被另一個處理序使用」**——當下的 session 本身就是透過 junction 路徑在讀 `MEMORY.md`，跟 deploy 想覆寫的是同一份檔案

**已發生的假通過事故**：2026-08-13 執行 execute-item 整併舊 memory 管理工具的任務時，item-003 的驗證腳本因為路徑假設錯誤，意外經由這個 junction 讀回來源檔本身，得到**誤判的 PASS**。

**跨機器注意**：`asset.ps1` 的程式碼邏輯仍然假設兩者是獨立位置、各自維護一份索引更新——邏輯本身沒錯，只是在這台機器上兩個目標剛好是同一個實體位置；多做的複製動作在「子資料夾攤平（common/home → 根目錄）」這件事上仍有實際效果，不是完全空轉。若未來在別台機器 bootstrap 這套 memory 系統，**不能預期同樣有這個 junction**。

確認方式：
```powershell
(Get-Item '<USER-HOME>\.claude\projects\C--ClaudeCode\memory' -Force).LinkType  # Junction
(Get-Item '<USER-HOME>\.claude\projects\C--ClaudeCode\memory' -Force).Target    # <LEGACY-BACKUP-REPO>\memory
```

## 計畫文件位置

計畫文件存放於：`<LEGACY-BACKUP-REPO>\plans\`（GitHub 自動備份）

已知計畫檔：

| 檔名 | 內容 |
|---|---|
| `pokecard-selfpvp-optimization.md` | PokeCard RunSelfPVP 並行化優化計畫（2026-07-31） |
| `pokecard-selfpvp-s2-fix.md` | PokeCard selfpvp s2 圖片修復主計畫，Phase 1-6（2026-08-01） |

與 `~/.claude/plans/` 的性質區分見 [[Claude Workflow Rules]]。

## 智慧家電

| 裝置 | 型號 | 現況 |
|---|---|---|
| 洗衣機 | Electrolux UltimateCare 700 Wash&Dry | 待評估 HA 整合 |
| 掃地機器人 | Ecovacs Deebot N9+ | 待評估 HA 整合 |
| 智慧插座 | Sonoff S31TPB (US) ×4 | 目前走易微聯（eWeLink）雲端，有延遲/依賴外部服務疑慮；待評估本地整合 |
| 萬用紅外線遙控器 | 型號未記錄 | 已整合 HA，按鈕版面待調整 |

**智慧插座本地化的待查證項**（僅根據型號名稱的一般印象，**非已查證資訊**）：S31 系列是常見 Tasmota/ESPHome 刷機對象，但這批的實際韌體版本是否可刷、刷機是否失去保固、有沒有官方或 HACS 現成整合可以不刷機就走本地控制，都待查證。HA 面板上目前的痛點是**插座卡片版面配置不理想**。

洗衣機與掃地機器人的 HA 整合同樣待查證：是否支援本地控制或只能走雲端、官方 App、有無公開 API 或 HACS 整合。

## Home Assistant

- 架設方式：家用機桌機上 VirtualBox VM 跑官方 HAOS
- VM UUID：`a7508f1d-f989-4742-8d15-dcbcfdbc7975`
- **唯一主機，無備援**：若關桌機或 VirtualBox 就整個 HA 停掉，不可隨意關機
- 現況：主控面板版面使用者不滿意；操作偏好為使用者自己登入 HA，Claude 協助導覽/調整（不碰密碼欄位）

## 行動裝置

**現役**：Samsung Note 10 Plus、iPhone 11 Pro、Lenovo Legion Tab 8.8" 第三代

**舊裝置（保留中）**：iPhone 6 Plus、iPhone 7、iPhone 8、iPad 2

## 其他設備

- ASUS TS10 VivoStick：閒置，評估中（可能作為獨立遊戲自動化裝置，避免佔用桌機）
- PS5（初代）、Switch（初代）
- 遠端筆電（ASUS BX303U）：透過 Chrome Remote Desktop 連線，實際跑 Nikke/GF2/PokeCard 遊戲

## Relationships

- [[Game Automation System]] — 遊戲自動化在這台機器上運行的細節
- [[Commute Weather System]] — work-script 工具部署在這台機器
- [[Claude Workflow Rules]] — memory 管理規則涉及 junction 架構

## Notes

- Hyper-V 若要啟用需重開機，且會跟 Nox 衝突，使用者已明確選擇不動
- 若要評估「加開 VM 跑腳本」可行性，建議重新量測記憶體（2026-07-24 的快照只是單次數據）

### 裝置清單的單一真相來源規約

家用實體裝置清單刻意集中在這裡，**不分散寫在各自的 project 記錄裡**。原因：遊戲點擊（SikuliX/Ankulua）跟 Home Assistant 會處理到同一批實體裝置，規格分散容易漂移。其他文件提到具體裝置時應連結指過來，不重複記規格。

### 對應的 TODO 項目

`workflow-backup/TODO.md` 裡有三個具名項目與本頁直接相關：

- `[遊戲點擊] 評估用 VM 跑腳本避免佔用桌機`（對應 ASUS TS10 與記憶體壓力）
- `[HA] 評估伊萊克斯洗衣機整合進 Home Assistant`
- `[HA] Home Assistant 主控面板不滿意，需要協助調整`（涵蓋插座卡片與紅外線遙控器按鈕版面）

### 待補充

- 萬用紅外線遙控器的實際型號
- PS5／Switch 兩台主機只有機型，使用者還沒說明想拿來做什麼（是否整合 HA、或與遊戲點擊系統有關）
- 行動裝置（現役＋舊裝置）只有機型清單，用途、保管狀態、是否要處理（舊機出售／資料清除／回收）都還沒談
- 本機 Nox 模擬器的規格細節仍在 [[Game Automation System]]，尚未併入本頁
