---
name: feedback-game-scheduler-deploy-missing
description: "game-scheduler 每次更新後必須 deploy ps1 到 Dropbox 目錄並驗證啟動，漏做導致每次新版都無法啟動"
metadata:
  type: feedback
---

game-scheduler 每次版本更新後，必須執行 deploy+test 流程，否則 Dropbox 目錄的 ps1 不會更新，startup 捷徑啟動時找不到檔案，常駐程式無法啟動。這個問題已確認至少發生 2 次以上。

**Why:** SKILL.md 的異動（依 asset-set 規範）；workflow-backup 備份的是 work-script 的 ps1；但開機捷徑指向的是 `<DROPBOX-ROOT>\Game\game-scheduler\game-scheduler.ps1`。這三個路徑各自獨立，更新 SKILL.md 後沒有自動部署到捷徑所指的位置。

**How to apply:** 每次修改 game-scheduler 後，跑一次 deploy.ps1 即可，它會自動執行部署+驗證全流程：

```powershell
powershell -ExecutionPolicy Bypass -File "<DROPBOX-ROOT>\Game\game-scheduler\deploy.ps1"
```

deploy.ps1 內含：SKILL.md → ps1（UTF-8 BOM）→ Parse 驗證 → 停舊 process → 啟動 → log 確認，6 步全過才輸出「部署完成」。

deploy.ps1 本機備份：`<LEGACY-BACKUP-REPO>\work-script\game-scheduler\deploy.ps1`

跑完沒有看到「=== 部署完成 ===」= 未完成，不得宣告交付。
