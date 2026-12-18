---
title: /close 掃描 — 3 條 maintenance TODO + 計畫檔刪除
date: 2026-08-23
cwd: <LEGACY-BACKUP-REPO>
topics: [close, todo-management, plans, maintenance]
status: raw
---

## §A 關鍵問題

/close 掃描本 session，加入 3 條 maintenance TODO，刪除已完成的計畫檔。

---

## §B 結論・決策・解法

**3 條 [maintenance] TODO 新增（commit `cb893fd`，2026-08-23，GitHub + NAS 均已推送）**

1. **wiki-save SKILL Step 4 缺 NAS push 驗證**：push 後加 `git ls-remote nas main` 交叉確認 NAS 實際 ref，不一致時用 `git update-ref refs/remotes/nas/main <hash>` 重設，CHANGELOG.md bump v1.1.0
2. **llm-wiki ingest SOP 強制 lint**：在 `<LEGACY-BACKUP-REPO>\llm-wiki\.claude\CLAUDE.md` Ingest SOP 第 3 步後加「必須立即執行 Lint」note，防止孤兒頁（本次 wiki-save-skill.md 孤兒事故根因）
3. **NAS bare repo 修復 SOP 固化**：加到 `[[Backup System]]` wiki 頁 `## NAS Bare Repo 修復 SOP`；inbox 已有 `session-20260823-0000-wiki-ingest-nas-push-repair.md`，下次 ingest 時一併處理

**計畫檔刪除：**
- `<USER-HOME>\.claude\plans\virtual-shimmying-lamport.md` 已刪除
- 內容：「將 Memory + Skill Knowledge 匯入 LLM Wiki」計畫
- 已完成：56 memory files → sources/2026-08-20-001/，36 skill files → sources/2026-08-20-002/

---

## §C 長期事實

**Claude Code plans 目錄（本機）**：`<USER-HOME>\.claude\plans\`
- plan-mode 產生的臨時計畫存在這裡
- **不在** workflow-backup git repo — 刪除不需 git commit，只需 `rm`
- 與 `workflow-backup/plans/`（長期設計文件，git 備份）是**不同的兩個目錄**

**workflow-backup/plans/**：長期計畫文件，GitHub 自動備份，刪除或歸檔需 git commit（見 memory `reference-plans-folder`）
