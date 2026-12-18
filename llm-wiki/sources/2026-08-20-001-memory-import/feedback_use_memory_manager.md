---
name: feedback-use-memory-manager
description: "建立/修改/部署 memory MD 時一律走 asset.ps1 -Action memory-*，不直接 Write/Edit；含命名規則與 scope 判斷指引"
metadata:
  type: feedback
---

**動作前檢查**：只要要對 memory MD 檔做**新增、修改、部署、列出**四類動作，第一時間走 `asset.ps1 -Action memory-*`，不要直接 Write/Edit 檔案。

## 呼叫方式

Script 位置：`<WORK-SCRIPT>\asset\asset.ps1`（2026-08-13 起原本獨立的 memory 管理腳本併入本統一入口，見下方「索引」）

**新增 memory**：
```powershell
# 1. 把 body 內容寫到 staging 檔
# 2. 呼叫：
powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\asset\asset.ps1" `
  -Action memory-new `
  -Name "topic-kebab" `
  -Type feedback|workflow|project|reference `
  -Scope common|home `
  -Description "MEMORY.md 索引一行描述" `
  -BodyFile "<WORK-SCRIPT>\asset\_staging\body.md"
```

**修改 memory body**（frontmatter 保留，只換 body）：
```powershell
powershell -ExecutionPolicy Bypass -File "..." `
  -Action memory-edit -Name "topic-kebab" -Type feedback -Scope common `
  -BodyFile "..._staging\body.md"
```

**部署**（workflow-backup → 本機 ~/.claude/projects/.../memory/ 平鋪）：
```powershell
powershell -ExecutionPolicy Bypass -File "..." -Action memory-deploy [-Scope common|home]
```

**列出**：`-Action memory-list [-Scope common|home]`

## 命名規則

- `-Name` = topic only，不含 type prefix（例：`sikulix-game-automation`，不是 `project-sikulix-...`）
- `-Type` = `feedback` / `workflow` / `project` / `reference`
- 實際檔名 = `<type>_<name_underscored>.md`（例：`project_sikulix_game_automation.md`）
- YAML name = `<type>-<name>`（例：`project-sikulix-game-automation`）

## 為什麼一律走 script

**Why:** 直接 Write/Edit memory 會有：(1) 跳 permission dialog（新路徑）；(2) 容易漏更新 MEMORY.md 索引；(3) frontmatter 格式（含 `metadata.type`）容易寫錯；(4) common vs home 路徑判斷每次都要靠記憶。走 script 只需 1 條 auto-allow，MEMORY.md 自動更新，命名和 frontmatter 格式由 script 保證一致。

## How to apply

- 看到「存成 memory」「新增 memory」「更新這條 memory」→ **第一直覺走 script**
- Body 用 `-BodyFile`（CJK 內容一定要，scratchpad/staging 都行）
- Scope 判斷：「這條規則搬到另一台機器還成立嗎？」是 → common；否（含個人持股、本機路徑、個人習慣）→ home
- 新增後記得 deploy（`-Action deploy`），讓本機 `~/.claude/projects/.../memory/` 的平鋪版同步更新
- **不要繞過**：「這次比較急」直接 Write/Edit，MEMORY.md 就漏更新，之後找不到這條 memory

## 邊界

- Script 不支援的操作（例如移動 scope、重命名）→ 手動處理後同步更新 MEMORY.md

## 索引

全部固化 script/hook 清單見 `workflow-backup/skills/meta-crystallize-workflow/SKILL.md` § 應用清單，或 `work-script/README.md`。
