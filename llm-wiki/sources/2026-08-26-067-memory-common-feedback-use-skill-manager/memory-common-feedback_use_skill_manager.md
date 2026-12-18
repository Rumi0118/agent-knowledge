---
name: feedback-use-skill-manager
description: "建立/修改/部署/刪除 SKILL、Subagent、Slash command 時，一律走 skill-manager.ps1 統一 script，不要直接 Write/Edit 檔案。"
metadata:
  type: feedback
---

**動作前檢查**：只要要對 SKILL / Subagent / Slash command 做**新增、修改、部署、刪除、加 CHANGELOG** 五類動作，第一時間先走 `skill-manager.ps1`，不要直接 Write/Edit 檔案。

## 呼叫方式

Script 位置：`<WORK-SCRIPT>\scripts\skill-manager\skill-manager.ps1`（2026-07-21 起搬進 `scripts\` 子目錄）

**新增 SKILL**：
```bash
echo '{"body":"[SKILL body markdown, without frontmatter — script builds frontmatter from -Name/-Description]"}' | \
  powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\scripts\skill-manager\skill-manager.ps1" \
  -Action new-skill -Name my-skill -Description "one-line description" -Scope shared
```

**新增 Subagent / Slash command**：把 `new-skill` 換成 `new-subagent` / `new-command`，`-Scope shared` 或 `local` 依需求。

**修改**（-Action edit-skill / edit-subagent / edit-command）：body 是完整新內容；帶 `-Description` 會重建 frontmatter。

**加 CHANGELOG 條目**（只支援 skill）：
```bash
echo '{"entry":"[changelog entry, will be prepended after # Changelog header]"}' | \
  powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\scripts\skill-manager\skill-manager.ps1" \
  -Action add-changelog -Type skill -Name my-skill
```

**部署**（workflow-backup → 本機 ~/.claude/）：
```bash
powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\scripts\skill-manager\skill-manager.ps1" \
  -Action deploy -Type skill -Name my-skill
```

**其他 action**：`delete`（單 scope 移除）、`list -Type skill|subagent|command`（列出）

## 為什麼一律走 script

**Why:** 直接 Write/Edit 每個新 SKILL 都跳 permission dialog（新路徑、新目錄、新檔），加 wildcard 又太寬帶來安全風險（見 [[feedback_auto_allow_management]] § 規則 8）。走 script 只需要 1 條 auto-allow：`PowerShell(powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\scripts\skill-manager\skill-manager.ps1" *)`；script 內部固化了命名驗證、frontmatter 建構、CHANGELOG 初始化、跨檔案一致性等，Claude 不會漏做步驟或漂移實作。這是 [[meta-crystallize-workflow]] 方法論的第一個應用。

## How to apply

- 看到「建個 SKILL」「改一下這個 SKILL」「新的 subagent」「slash command 加一下」「這個 CHANGELOG 要更新」→ **第一直覺反射動用 script**，不要開 Write/Edit
- Body 內容 Claude 準備好之後包成 JSON 從 stdin 給 script（不要嘗試把長內容塞 cmdline 參數）
- Script 錯誤訊息回報什麼就照著改（例：命名不符 kebab-case → 換名字），不要繞過檢查直接寫檔
- **不要重蹈覆轍**：若發現 script 少某個 action，先問使用者要不要加 action 進 script，不要「這次先直接 Write，之後再補進 script」——那條「之後」永遠不會到
- **[[meta-create-skill]] 的 SOP 內容**還是要照走（分類判斷、扁平命名、內容規範等），但**執行步驟改成呼叫 script**——SOP 是判斷層、script 是固化層

## 邊界

- 若 script 本身有 bug、或某 action 尚未支援，**halt 通報使用者**而不是繞過去直接寫檔——「繞過去」等於在**新增下一個技術債**
- 不要為了「這次比較急」而繞過 script——「這次比較急」是 script 存在的原因之一（省時），繞過等於自己浪費時間

## 索引

全部固化 script/hook 清單見 `workflow-backup/skills/meta-crystallize-workflow/SKILL.md` § 應用清單，或 `work-script/README.md`。
