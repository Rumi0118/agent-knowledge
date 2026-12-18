# PURPOSE — game-log-bridge

## 使用者原文（逐字保留）

Dropbox 容量快滿，根因是 MoveLog.bat 沒有定期自動跑，只在遊戲 session 結束時由 SikuliX Ending() 觸發，且 Ending() 夾帶不再需要的 Dropbox kill/start 邏輯。已存在 Task Scheduler 任務 GameLogBridge_Push（每 2 分鐘）跑 push-log.ps1，把 0AutoLog mirror 到 DropboxRealSync 供遠端瀏覽。NAS 搬移整合進去更自然，不再依賴 SikuliX 觸發。同時整理 SKILL 命名（limited-event → Nikke 專用正名）並建立兩個新 SKILL，讓後續對話有全貌可查。

## 背景 / 問題

Dropbox 容量快滿。MoveLog.bat 負責把舊 log 搬到 NAS，但只在 SikuliX Ending() 結束時觸發，Ending() 同時夾帶已不再需要的 Dropbox kill/start 邏輯。Task Scheduler 的 GameLogBridge_Push（每 2 分鐘）已在跑 push-log.ps1 做 /MIR 鏡像，但沒有 NAS 封存這段。

## 目標

把 NAS 封存（/MOV /MINAGE:1）整合進 push-log.ps1，由 Task Scheduler 定期觸發，不再依賴 SikuliX Ending()。將三層 log 架構設計、push-log.ps1 操作規則、故障排查固化成 SKILL，讓後續對話有參照依據。

## 非目標

今日 log 必須留在 Dropbox 供遠端瀏覽，/MINAGE:1 不能移除。不動 GF2.py/Nikke.py 的 Dropbox.exe 啟動行（屬另一個 Dropbox TODO）。

## 設計決策

Detail 目錄先於主目錄封存，避免主目錄抓到半寫的 Detail 檔。沿用既有 Task Scheduler 排程（GameLogBridge_Push 每 2 分鐘）免改排程設定。NAS 路徑用 Test-Path 守門，NAS 不通時靜默跳過，不中斷鏡像主流程。
