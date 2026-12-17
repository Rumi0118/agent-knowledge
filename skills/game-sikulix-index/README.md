# 目的

- 提供遊戲自動化系統架構概覽（GF 走本機 Nox；GF2/NIKKE/PokeCard 走 CRD 連遠端筆電）
- 提供現役腳本清單（RebootV4/Nikke/GF2/PokeCard/GF + common.py），含各腳本用途與執行環境說明
- 提供所有關鍵路徑（腳本根目錄/log/git-dir/工具腳本/semaphore 鎖檔/game-scheduler），供開工前定向
- 提供開工前必讀規則（git add 限制/pic_click 隨機點擊/semaphore 鎖/RebootV4 不是障礙/行程終止確認/SikuliX 截圖命名）
- 說明 SikuliX / Ankulua 唯一交集（RebootV4 點擊 Ankulua icon 和懸浮按鈕；restartNox() 本家是 RebootV4.py）
- 說明排程責任拆分新架構（舊架構 vs 新架構對照表、SKL 路徑清單、semaphore 角色、子計畫清單、尚未遷移能力）
- 提供可用 SKILL 工具清單（9個）及觸發時機說明，含 game-automation-ops（排程診斷/bat 修復/截圖命名）、game-sikulix-nikke / game-sikulix-gf2（各遊戲 KNOWLEDGE + CODE INDEX）
- 提供可查資源（memory + game-log-query.ps1 + 常用查詢指令 + 排程責任拆分主計畫 + game-scheduler README）
