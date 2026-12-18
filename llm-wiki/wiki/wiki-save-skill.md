---
title: Wiki Save Skill
type: entity
tags: [wiki, skill, workflow, inbox]
created: 2026-08-22
updated: 2026-08-22
sources:
  - sources/2026-08-22-003-session-20260822-0000-llm-wiki-setup/session-20260822-0000-llm-wiki-setup.md
status: active
---

## Overview

SKILL `wiki-save`：在 `/wiki-save` 或「存進 wiki」時，把本對話濃縮成四段摘要筆記，寫進 llm-wiki 的 `inbox/`，然後 git commit + push。不跑 ingest（留給使用者批次決定時機）。

**位置**：`<USER-HOME>\.claude\skills\wiki-save\SKILL.md`

## 四段摘要格式

| 段落 | 內容 | 格式規則 |
|---|---|---|
| §A 關鍵問題 | 本次對話解決什麼問題 | 一句話 |
| §B 結論・決策・解法 | 可查的結論 | 帶 commit hash、路徑、數字；相對日期改絕對日期 |
| §C 長期事實 | 配置事實、路徑、版本 | 同上 |
| §D 踩雷 | 格式：觸發條件 → 現象 → 修法 | 無踩雷時省略整段 |

**品質規則**：密碼/token 不入檔；通用知識不記；wiki 已有的用 `[[頁名]]` 指過去；無實質內容 → 回「無重點可存」，不建檔。

## 檔名與 Frontmatter

- 檔名：`session-<YYYYMMDD-HHMM>-<topic>.md`（topic = 2–4 英文小寫單字，連字號）
- 路徑：`<LEGACY-BACKUP-REPO>\llm-wiki\inbox\`

Frontmatter 欄位：`title` / `date` / `cwd` / `topics` / `status: raw`

## Git 操作

```
git add llm-wiki/inbox/<新檔名>
git commit -m "wiki-save: <topic> (<YYYY-MM-DD>)"
git pull --rebase origin main   # 若有未 staged 改動則跳過，直接 push
git push origin main
git push nas main               # 失敗不阻塞
```

**明確禁止**：不自動跑 ingest。

## Relationships

- [[Backup System]] — llm-wiki 在 workflow-backup repo 內，commit 後推 GitHub + NAS
- [[Memory and Skill System]] — wiki-save 是 SKILL，遵循同樣的 SKILL 建立規範
