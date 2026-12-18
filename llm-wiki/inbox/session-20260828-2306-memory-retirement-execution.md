---
title: memory 資料夾退場執行與退場後的連鎖問題
date: 2026-08-28
cwd: <CLAUDECODE-ROOT>
topics: [memory-retirement, workflow-backup, asset-script, permission-lifecycle, session-concurrency]
status: raw
---

## §A 關鍵問題

把 `workflow-backup/memory/` 的內容全部保存到 llm-wiki、確認零遺失後，壓縮封存並刪除整個資料夾，連同所有相依項一起退場。承接同一天稍早的 `session-20260827-2058-memory-full-archive.md`（該檔是 55 份逐字內容的載體，本檔記錄執行過程與後續發現）。

## §B 結論・決策・解法

- 使用者 2026-08-27 三項決策：(1) inbox 採全量逐字 dump，不只補差異 (2) memory 走完整退場，相依項一起收尾 (3) 26 份 feedback/workflow 行為規範的強制力替代機制本次不處理、之後另議
- 執行日期以 git author date 為準：主要工作在 2026-08-27 21:00–21:16（commit `7212b3f`、`b1cbac4`、`ea2fffc`、`ee8ee52`），收尾與 `/close` 在 2026-08-28 20:55（commit `6c15662`）
- 零遺失驗證（刪除前的放行條件）：
  - inbox 內嵌 55 份逐份抽出後與原檔 diff → 55/55 相同、0 mismatch
  - `archive/memory/memory-20260827.zip` 解壓後逐份 SHA256 → 100/100 相同、0 mismatch
  - 全盤點 100 份歸類：55 逐字入 inbox + 40 純副本（母本已收）+ 5 stale 副本（與 wiki source 逐字相同、較新母本已收）= 100/100 有著落
- 相依項收尾內容：`asset.ps1` v1.3.0 移除 memory-new/edit/deploy/list 與 7 個專屬參數（`-Name`/`-Type`/`-Scope`/`-Description`/`-BodyFile`/`-AutoEscapeYaml`/`-DryRun`，保留 `-MemoryFile`）；`settings/DELEGATION-INDEX.md` 移除 4 列 verb；`skills/claude-backup/SKILL.md` 6 處改為退場註記；`~/.claude/settings.json` 移除 memory-index-size SessionStart hook 與 3 條指向已刪路徑的 allow rule；junction 移除；hook 本體與 7 支相依測試移入 `work-script/_retired/memory-retirement-2026-08-27/`
- `~/.claude/settings.json` 的 allow rule 變動一律要同步到 `settings/global-permissions-allowlist.json`（該檔是唯一入 git 的備份，本次 107→103 條，`_comment` 的 count 與日期也要一起改）

## §C 長期事實

- memory 資料夾實際結構是三層（本次退場前的最後狀態，共 100 檔）：`common/` 38 份母本 + `home/` 14 份母本 + 根目錄 47 份 `memory-deploy` 產出的扁平副本 + `MEMORY.md` 索引。副本可能比母本舊（本次有 5 份是 stale）
- 退場後的兩個保存點：知識面在 `llm-wiki/inbox/session-20260827-2058-memory-full-archive.md`（55 份逐字，含索引），原始檔在 `archive/memory/memory-20260827.zip`（100 份）
- `archive/` 的分類慣例是 `archive/<category>/<name>-<date>.zip`（先例：`archive/work-script/compress-game-logs-launch-20260820-20260820.zip`）
- 退役資產的收容慣例是 `work-script/_retired/<name>-<date>/`（先例：`work-script/_retired/memory-manager-2026-08-13/`）
- `<WORK-SCRIPT>` 本身是指向 `<LEGACY-BACKUP-REPO>\work-script` 的 junction，所以 `settings.json` 裡寫 `<WORK-SCRIPT>\...` 的 hook 路徑與 repo 內的檔案是同一份
- `settings/global-permissions-allowlist.json` 的 JSON key 是 `permissions_allow`（底線），不是 `permissions.allow` — 用 `$j.permissions.allow.Count` 會靜靜回 0
- `asset.ps1` 保留的 `Get-MemoryDir` / `Read-MemoryForSlug` / `Resolve-StoragePath` 靠讀 `reference_asset_storage_path_*.md` 解析 chatgpt-ask / gemini-ask / geminiweb-ask 的後端 script 路徑，但這類檔案在 memory 的 100 份裡一份都沒有、機器上也搜不到 → `asset.ps1 -Action describe` 的 `domain_defaults` 早已是空的 `{}`。屬既有問題，非本次退場造成
- 相關頁：[[memory-and-skill-system]]、[[backup-system]]、[[permission-lifecycle]]、[[todo-management-system]]

## §D 踩雷

- 觸發條件：以為「2026-08-26 全量 ingest 60 份 memory」等於「memory 全部內容都在 wiki」→ 現象：逐檔比對後發現 1 份 MISSING（`home/feedback_ankulua_hidden_window.md`）、2 份根目錄孤兒（`feedback_skill_edits_via_asset_governance.md`、`workflow_process_log.md`，在 common/home 都沒有母本）、`MEMORY.md` 索引從未被 ingest，共 4 項若直接刪就會遺失 → 修法：刪除前一定要逐檔 diff（`memory/<scope>/<檔名>` vs `llm-wiki/sources/*/memory-<scope>-<檔名>`），且根目錄扁平檔要反查是否有母本，不能只比對 common/ 與 home/

- 觸發條件：同時開著多個 Claude Code session 對同一個 repo 工作，本 session `git add` 好之後另一個 session 執行了 `git commit` → 現象：本 session 的 commit 回報「no changes added to commit」，但 `git status` 顯示 ahead by 1；100 筆 memory 刪除與 zip 新增被包進別的 session 的 commit `a6ce1a9 wiki-save: contract-registry-migration` → 修法：內容不會遺失（驗證 tree 正確即可），但 commit 訊息的可追溯性會壞掉；不要為此改寫別人的 commit。要避免的話得縮短 stage 到 commit 的間隔，或分 worktree 作業

- 觸發條件：在 Bash tool 裡用 `for v in Name Type; do grep "\$$v" file; done` 想組出 `$Name`、`$Type` → 現象：`$$` 被 bash 展開成當前 PID，pattern 變成 `\<pid>v`，grep 報 `Invalid back reference` → 修法：改成單引號拼接 `grep -nE '\$'"$v"'[^A-Za-z0-9_]'`

- 觸發條件：memory 退場後載入 `todo-management` SKILL → 現象：SKILL 第一步「Sync Target Setup」要求先讀 MEMORY `reference_todo_sync_target.md`，該檔已隨資料夾刪除，前置步驟直接斷掉（本次靠 session context 裡殘留的 MEMORY.md 索引才知道是 local-folder 指向 `workflow-backup/TODO.md`）→ 修法：所有 SKILL 裡「先讀 MEMORY xxx」型的前置步驟都要改寫成直接寫入 SKILL 或指向 knowledge asset。已開 TODO 盤點，目前只確認 todo-management 這一支

- 觸發條件：memory 退場後跑 `/close` → 現象：close 命令的 Intent 2 仍寫「memoize as user / feedback / project / reference memory」，但這四種 memory 的落腳處已經不存在，整個 memoization 通道失效 → 修法：close 資產的 Intent 2 描述需改寫成指向 SKILL 的 KNOWLEDGE.md 或 llm-wiki；這是資產維護，不是新增第五個 intent

- 觸發條件：SessionStart 的 permission-lifecycle hook 回報 Signal B → 現象：hook 說 allow rule 總數 424、watermark 115、delta 309，但本 session 實測 `~/.claude/settings.json` 的 `permissions.allow` 只有 112 條、`global-permissions-allowlist.json` 103 條 → 修法：跑 audit 前先釐清 hook 的計數口徑（可能跨多個 settings 來源或含 deny/ask），不要直接拿 424 當基準
