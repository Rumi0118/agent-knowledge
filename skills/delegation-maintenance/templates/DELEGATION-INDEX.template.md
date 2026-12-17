<!--
  DELEGATION-INDEX.template.md
  Ships with delegation-maintenance SKILL. Purpose: seed a fresh machine's
  ~/.claude/DELEGATION-INDEX.md. Copy this file to ~/.claude/DELEGATION-INDEX.md
  during bootstrap (see delegation-maintenance §3.2), then let health check
  (§5) reconcile the Script verbs table against `asset.ps1 -Action describe`.

  Rows below marked "snapshot" reflect the current sole-instance state at
  the time this template was authored. They are seed data — the live truth
  is always the entry script's describe output.
-->

# Delegation Index

派工前先讀本檔——所有可派後端清單。**觀念、cost hierarchy、bootstrap、新增/編輯/合併/退役 SOP → 見 [[delegation-maintenance]] SKILL。**

即時來源：`asset.ps1 -Action describe`（本檔為 human-readable snapshot；drift 時以 describe 為準）。

---

## Script verbs (asset.ps1)

執行方式：`& "<local-root>\asset\asset.ps1" -Action <verb> [<params>]`（本機路徑依 MEMORY slug `asset-script` 而定；示例 `<WORK-SCRIPT>\asset\asset.ps1`）

<!-- snapshot: rows below are from the source machine at template publish time. Reconcile via §5 health check after bootstrap. -->

| Verb | Backend | 用途 |
|---|---|---|
| `git-read` | ssh + git show | 從 remote repo 讀檔 |
| `git-write` | ssh + scp | 寫檔到 remote repo（staged） |
| `git-list` | ssh + ls | 列 remote repo 目錄 |
| `git-status` | ssh + git status | Remote repo 狀態 |
| `git-publish` | ssh + git commit/push | Commit + push staged changes |
| `git-push-files` | scp + commit | 一次推多檔（map file） |
| `todo-add` | file + git-publish | 新增 TODO 項目 |
| `todo-complete` | file + git-publish | 標記 TODO 完成 |
| `todo-append-body` | file + git-publish | 對既存 TODO append body |
| `todo-list-categories` | file | 列 TODO 分類 |
| `todo-list-open` | file | 列開放中 TODO |
| `memory-read` | file | 讀單一 MEMORY 檔 |
| `memory-write` | file | 寫 MEMORY 檔 |
| `memory-list` | file | 讀 MEMORY.md index |
| `memory-find` | grep | 搜 MEMORY 內容 |
| `memory-update-index` | file | 更新 MEMORY.md 中某 slug 的行 |
| `chatgpt-ask` | Chrome + ChatGPT | 一次性 prompt → 拿 answer（無 session） |

---

## MCP tools

**目前僅 built-in**（Claude Code 內建 Read / Write / Bash / Grep / Glob / Agent / Task* 等）。

需要 wrapper SKILL 的 MCP tools（如 poka:* 家族）由該 SKILL 各自登記；本 INDEX 不重複列。

---

## Custom subagents

`~/.claude/agents/` 預設**空**。

**加時 SOP 見 [[delegation-maintenance]] §4.1「Add a subagent」**——先問 built-in 有無吃得下、必要才建 `~/.claude/agents/<name>.md`。

---

## Built-in subagents（session 起始即可用）

| Name | 用途 |
|---|---|
| `Explore` | 唯讀搜尋 / 探索（跨檔案 grep + read、輸出摘要不污染主 context） |
| `general-purpose` | 多步研究、多工具、複合任務 |
| `Plan` | 架構規劃（規劃階段用） |
| `claude-code-guide` | 回答 Claude Code CLI / SDK / API 相關問題 |
| `statusline-setup` | 設定 status line（少用） |
| `claude` | 兜底 catch-all |
