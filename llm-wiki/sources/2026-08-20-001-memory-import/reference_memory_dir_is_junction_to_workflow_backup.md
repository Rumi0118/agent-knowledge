---
name: reference-memory-dir-is-junction-to-workflow-backup
description: "本機 ~/.claude/projects/.../memory 是 junction，實體就是 workflow-backup/memory，不是獨立複本"
metadata:
  type: reference
---

`<USER-HOME>\.claude\projects\C--ClaudeCode\memory` 是一個 **Windows 目錄 junction**，實際指向 `<LEGACY-BACKUP-REPO>\memory`。兩個路徑是同一份實體檔案，不是各自獨立的複本。

## 查證方式

```powershell
(Get-Item '<USER-HOME>\.claude\projects\C--ClaudeCode\memory' -Force).LinkType
# Junction
(Get-Item '<USER-HOME>\.claude\projects\C--ClaudeCode\memory' -Force).Target
# <LEGACY-BACKUP-REPO>\memory
```

## 這解釋了什麼

- 對 `workflow-backup\memory\<某檔案>.md` 的任何編輯，會**立即**反映在 `~/.claude/projects/.../memory/<同檔名>.md`（只要檔名/相對路徑一致），因為根本是同一個 inode。
- `memory-deploy`（`asset.ps1 -Action memory-deploy`，原本獨立的舊 memory 管理工具也有同名 deploy 動作）把 `common/`、`home/` 子資料夾裡的檔案複製到「本機平鋪目錄」時，**目標路徑實際上還是落在 `workflow-backup\memory\` 根目錄底下**（只是透過 junction 用另一個路徑名字寫入），不是複製到真正獨立於 git repo 之外的地方。
- 這也是為什麼 `memory-deploy` 常常在覆寫 `MEMORY.md` 那一步撞到「檔案正被另一個處理序使用」——目前這個 session 本身就是透過 junction 路徑在讀 `MEMORY.md`，跟 deploy 想覆寫的是同一份檔案。
- 撰寫任何會操作這兩個路徑（`workflow-backup\memory\` vs `~/.claude/projects/.../memory\`）的腳本或測試時，**不能假設兩邊是獨立、需要各自驗證的複本**——對其中一邊的驗證，很可能只是透過 junction 讀到了另一邊剛寫入的內容，造成假通過（2026-08-13 執行 execute-item 整併舊 memory 管理工具的任務時，item-003 的驗證腳本就因為路徑假設錯誤，意外經由這個 junction 讀回來源檔本身，得到誤判的 PASS）。

## 補充

- 這是**這台機器目前的實際磁碟配置**，不是設計文件描述的「本機平鋪副本」語意（asset.ps1 的程式碼邏輯仍然假設兩者是獨立位置，各自維護一份索引更新——邏輯本身沒錯，只是在這台機器上兩個目標剛好是同一個實體位置，多做的複製動作在子資料夾攤平（common/home → 根目錄）這件事上仍然有實際效果，不是完全空轉）。
- 若未來要在別台機器 bootstrap 這套 memory 系統，不能預期同樣有這個 junction，程式邏輯要能在「兩邊真的是獨立目錄」的情況下也正常運作（目前的程式碼本來就是這樣寫的，這則 memory只是記錄「在這台機器上」的實際狀態，供之後除錯/驗證時判斷用）。
