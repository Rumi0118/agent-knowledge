---
title: Backup System
type: entity
tags: [backup, git, github, nas, workflow-backup]
created: 2026-08-20
updated: 2026-08-20
sources:
  - inbox/claude-backup-PURPOSE.md
  - inbox/claude-backup-KNOWLEDGE.md
  - sources/2026-08-22-003-session-20260822-0000-llm-wiki-setup/session-20260822-0000-llm-wiki-setup.md
updated: 2026-08-23
status: active
---

## Overview

`workflow-backup` git repo 的備份系統，負責將 SKILL、memory、TODO.md、process log、work-script 固化工具、**llm-wiki** 等同步到 GitHub + NAS 雙重遠端。

**llm-wiki 整合（2026-08-22）**：`<LEGACY-BACKUP-REPO>\llm-wiki\` 是 wiki 的實體位置，與 memory/、skills/ 同在一個 repo 下，不需要獨立維護遠端。SessionStart hook 在背景做 `git pull --ff-only`（見 [[Session Lifecycle System]]）；wiki 新增/更新後由 claude-backup SKILL 或 wiki-save SKILL 推送。

## 架構

| 元件 | 位置/說明 |
|---|---|
| 本機 repo | `<LEGACY-BACKUP-REPO>\` |
| GitHub 遠端 | `git@github.com:<GITHUB-ACCOUNT>/workflow-backup.git`（私人） |
| NAS 遠端 | `<NAS-WORK-SHARE>\claude-workflow-backup.git`（bare repo） |
| 備份 script | `<WORK-SCRIPT>\scripts\workflow-backup-git\workflow-backup-git.ps1` |
| NAS 鎖定檔 | `<NAS-WORK-SHARE>\.push-owner` |

Memory 目錄是 junction，實際指向 `workflow-backup/memory/`（詳見 [[Home Infrastructure]]）。

## 觸發原則

**Claude 主動判斷後呼叫固化 script**，範圍由 Claude 明確決定（`-Files` 或 `-AllFiles`）。

**永不使用機械式 hook**（PostToolUse 自動觸發）：2026-07-18 曾試過，`git add -A` 誤打包其他並行 session 的半成品，且繞過 NAS 鎖定協議，導致被撤銷。即使 script 已解決這兩個問題，「Claude 判斷 → 呼叫 script」的界線不能跨越。

**觸發時機**：完成一段有意義的改動後（新增/編輯 SKILL、memory、TODO.md、process log、固化腳本等），Claude 主動判斷並自動觸發，不用先問使用者。

## NAS Push 協議（.push-owner 鎖定）

多 session 同時寫入 NAS 的防衝突機制：

1. push NAS 前先讀 `<NAS-WORK-SHARE>\.push-owner`
2. 依 `claimed_at` 判斷是否過期（10 分鐘為門檻）
3. 被佔用時：**跳過 NAS push，GitHub 照常推**，跟使用者說明「NAS 這次跳過」
4. `workflow-backup-git.ps1` 已內建此協議，呼叫 script 即可，不需手動判斷

NAS 連不上時同理：GitHub 推完即視為本次同步完成，不讓流程卡死。

## 備份範圍

`workflow-backup/` 資料夾分類（供判斷某檔案放哪裡）：

| 子目錄 | 內容 |
|---|---|
| `memory/` | memory .md 檔（junction 指向此處） |
| `skills/` | SKILL 備份副本 |
| `plans/` | 計畫文件（.md） |
| `TODO.md` | 任務清單主檔 |
| Process logs 等 | 其他工作記錄 |

**排除**：Git 密碼/Token/SSH 私鑰（不經手，使用者自行管理）

## NAS Bare Repo 修復 SOP

**症狀 1：`unpack-objects abnormal exit`（push 超時或 120s 掛住）**

根因：bare repo `objects/` 下有殘留 `tmp_objdir-incoming-*` 目錄（前次 push 中斷留下）。

診斷與修復：
```powershell
# 1. 確認連線
ping <NAS-IP>

# 2. 找殘留目錄
ls <NAS-WORK-SHARE>\claude-workflow-backup.git\objects\
# 找 tmp_objdir-incoming-XXX 之類的目錄

# 3. 清掉殘留
Remove-Item -Recurse -Force "<NAS-WORK-SHARE>\claude-workflow-backup.git\objects\tmp_objdir-incoming-*"

# 4. 重新 push
git push nas main
```

**症狀 2：`git push nas main` 輸出 "Everything up-to-date"，但 NAS 實際落後**

根因：前次 push 失敗但已提前更新 local tracking ref，導致 git 認為 NAS 已是最新。

驗證與修復：
```bash
# 驗證：比對 NAS 實際 hash
git ls-remote nas main

# 若不一致，重設 tracking ref
git update-ref refs/remotes/nas/main <nas-actual-hash>
git push nas main
```

**GIT_TRACE 診斷**：timeout ≠ 連線失敗；用 `GIT_TRACE=1 git push nas main` 看詳細錯誤，區分「連線失敗」vs「unpack 失敗」。

## 退役/壓縮流程

退役整個 SKILL 或壓縮 `archive/` 子目錄：zip 打包 → commit + push 進 git history → 本地清空。需要還原時：`git checkout <hash> -- archive/skills/` 取回。

## 例外（硬編路徑）

SKILL.md 本身保留此台機器的實際硬編路徑（GitHub remote URL、NAS 路徑、SSH key 名稱），不抽成 MEMORY reference。這是明確記錄的偏離 asset-set § 19 條的例外，已獲使用者 2026-08-13 確認。

## Relationships

- [[Home Infrastructure]] — NAS 連線（<NAS-IP>）、memory 目錄 junction
- [[Memory and Skill System]] — memory 備份與部署的關係
- [[Claude Tool Rules]] — todo 寫完後接 claude-backup 規則

## Notes

- Script 帶 `-Files` 可指定特定檔案 add，帶 `-AllFiles` add 所有已 tracked 的改動，不用 `git add -A`
- NAS push 鎖定過期時間：10 分鐘
