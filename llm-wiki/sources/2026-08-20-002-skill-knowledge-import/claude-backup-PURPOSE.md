# Purpose — claude-backup

- 記錄這台家用機（<CLAUDECODE-ROOT>）workflow-backup git repo 實際的備份設定，取代舊三份 skill（`ops-dual-remote-git-backup`、`ops-add-secondary-machine`、`ops-restore-on-new-machine`）
- 只涵蓋這台機器目前的實際狀態（Junction 常駐 clone、GitHub + NAS 雙 remote 都已設定好），不寫「多機器」「有無 NAS」等條件分支
- 內容分兩章：GitHub 備份（日常 push/pull 流程 + 壞掉時的初始設定 SOP）、NAS 備份（含跨 session 鎖定機制 + 壞掉時的初始設定 SOP）
- 備份 repo 的資料夾分類規範寫清楚，讓 Claude 一看就知道某個檔案該放哪個資料夾
- 內容盡可能詳盡具體，讓 AI 可以直接照做，不必自己先篩選哪些分支適用
- 完成一段有意義的改動（新增/編輯 SKILL、memory、TODO.md、process log，或 work-script/ 底下的固化工具腳本等 script asset）之後，Claude 主動判斷並自動觸發 GitHub（與已設定好的 NAS）備份，不用先問使用者
- 不使用機械式 hook（例如不經 Claude 判斷的 PostToolUse）直接 commit+push；備份永遠是 Claude 主動判斷後呼叫固化 script，範圍（`-Files`/`-AllFiles`）由 Claude 明確決定
- push NAS 前遵守 `.push-owner` 鎖定協議，避免多個 session 同時寫入衝突；鎖被別人佔用時這次跳過 NAS push，GitHub 照常推
- NAS 連不上時不讓整個流程卡死，GitHub 推完即視為本次同步完成，跟使用者說明即可
- 提供退役整個 SKILL、或壓縮 SKILL 的 `archive/` 子目錄的標準流程（zip 打包 → commit+push 進 git history → 本地清空），需要還原時可用 `git checkout <hash> -- archive/skills/` 取回
- 不涵蓋新機器從零設定或換機復原的完整流程（原三份舊 skill 涵蓋的情境，這次整合時已判斷這台機器用不到，一併刪除）
- 不經手 GitHub/NAS 密碼、Token 或 SSH 私鑰內容；帳號申請與密碼輸入一律由使用者自己操作
