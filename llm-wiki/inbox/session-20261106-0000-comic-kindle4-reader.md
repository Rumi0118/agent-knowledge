---
title: 漫畫收藏整理（海賊王重複封存）與 Kindle 4 遠端閱讀模式
date: 2026-11-06
cwd: <LEGACY-BACKUP-REPO>
topics: [comic, kindle4, comic-reader, onepiece, powershell-unc]
status: raw
---

## §A 關鍵問題
整理漫畫收藏（海賊王重複單話封存、繁簡檢查、風雲驗證），並讓 Kindle 4 能遠端閱讀 NAS 上的漫畫而不必存進機器。

## §B 結論・決策・解法
- 專案文件：`project/repeatable/web-station/comic/`；待辦一律是 `items/todo-*.md`，完成改名 `done-`（根目錄 TODO.md 不用）。
- 海賊王：卷→話對照表 `runtime/onepiece_volume_chapter_map.json`（來源 Wikipedia；第 113 卷＝1145–1155 話）。單話 368–1155 共 788 個 zip（3.91GB）被第 1–113 卷涵蓋，已搬到 `<NAS-SMB>\OldData\00 Old Books\comic\One Piece(jpg+png)\單話\`，無刪除；manifest `runtime/manifest_onepiece_dup_archive_2026-11-06.tsv`；留存 1156–1197 共 42 個。commit 5a41531、f7a599d。
- 繁簡抽查：看漫畫卷、小良HMM卷、manhuaren 單話皆繁體字，語言同級，取捨回到「單行本優先」。
- 風雲：mobi 98 檔結構檢查通過（檔頭 BOOKMOBI、PDB 記錄表、尾標 E98E0D0A）；115–121 話不缺（ISO＋mobi 第一部已涵蓋 1–121）。
- Kindle 4 模式（commit fa41a5d、d48e9f8、bb15e75）：`work-script/comic/web/kindle.js`＋`server.js` 4 行轉接，備份 `server.js.bak-kindle`；NAS 部署目錄 `<NAS-SMB>\web\comic-reader\`。路由 `/k/`（瀏覽）、`/k/r`（單頁閱讀）、`/k/img`（灰階縮圖 600×780）、`/k/diag`（轉檔工具偵測）。連線只走家中 Wi-Fi：`http://<NAS-IP>:8002/k/`。
- NAS 實測：Node v12.22.12，有 ffmpeg 與 convert，灰階縮圖生效（每頁 0.04–0.34 秒、約 50–115KB）。
- 使用者真機驗證（2026-11-06）：可進入、翻頁鍵模式可用。項目結案 `items/done-kindle4-remote-reading.md`。
- 未做：Kindle 模式不支援電子書文字（mobi／epub／txt）。

## §C 長期事實
- Kindle 4 開瀏覽器：Menu → Experimental Browser → Menu → Enter URL；可存書籤。
- 改 NAS 上 comic-reader 的 `.js` 後要「先 pkill 舊 node，再按啟動任務」才生效（`require` 有快取，只改 public 檔不用重啟）。
- 本機空資料夾 `C:\<NAS-IP>\`（Join-Path 事故遺留，系統保護路徑刪不掉）可由使用者手動刪。

## §D 踩雷
- 用 PowerShell `Join-Path` 組 `<NAS-SMB>\…` → UNC 前綴被吃成單斜線 → 檔案落到本機 `C:\<NAS-IP>\…` → 改字串串接，搬完立即以目的路徑檔數／大小驗證。
- 瀏覽頁只列子資料夾與 zip → 點進「直接放圖片的資料夾」顯示「沒有項目」→ 瀏覽頁偵測到圖片就 302 到 `/k/r`。
- Kindle 4 側邊翻頁鍵在瀏覽器中等於捲動（page up/down），不送 JS 按鍵事件 → 方向鍵 JS 無效 → 新增翻頁鍵模式 `?m=s`：頁面前後各墊一個螢幕高空白、載入停中間、捲離中間即換頁（使用者回報可用）。
- 傀儡馬戲團首次開啟卡住，重試後正常；NAS 端實測不慢，原因未證實（推測首次載入／磁碟喚醒）。
- 一條會殺全部 node 的 pkill 指令被權限分類器擋下 → 改為依埠號找單一 PID（`Get-NetTCPConnection -LocalPort`）確認命令列後只停那一個。
