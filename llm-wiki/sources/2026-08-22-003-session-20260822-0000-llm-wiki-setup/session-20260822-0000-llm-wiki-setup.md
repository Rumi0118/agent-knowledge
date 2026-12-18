---
title: LLM Wiki 建立、整合進 workflow-backup、SessionStart pull hook、wiki-save SKILL
date: 2026-08-22
cwd: <CLAUDECODE-ROOT>
topics: [llm-wiki, workflow-backup, session-hook, wiki-save]
status: raw
---

## §A 關鍵問題

如何把散落在 memory 和 skill knowledge 裡的個人知識整理成可查閱的 LLM wiki，並讓它每次 session 自動同步？

## §B 結論・決策・解法

- LLM wiki 整合進 `<LEGACY-BACKUP-REPO>\llm-wiki\`，共用 GitHub + NAS 雙遠端（origin / nas）
- 初版 14 頁 wiki，兩批 ingest：56 memory files + 36 skill knowledge files；commit `c7d75cc`（2026-08-22）
- `<USER-HOME>\.claude\CLAUDE.md`（全局，本 session 新建）加規則：提到個人情境先讀 `<LEGACY-BACKUP-REPO>\llm-wiki\wiki\index.md` 再回答，wiki 查不到要明說，不要用通用知識猜配置
- SessionStart hook 加入第 4 個：`<USER-HOME>\.claude\hooks\llm-wiki-pull\hook-session-start.ps1`，`Start-Job` 非阻塞背景 `git pull --ff-only`，5 秒 timeout
- `wiki-save` SKILL 建立：`<USER-HOME>\.claude\skills\wiki-save\SKILL.md`，觸發 `/wiki-save` 後濃縮對話 → 寫 inbox/ → git add inbox/ → commit → push origin + nas，不跑 ingest

## §C 長期事實

- wiki 三層架構：`inbox/`（原始 drop zone）→ `sources/YYYY-MM-DD-NNN-slug/`（歸檔，不可改）→ `wiki/`（Claude 維護，可 Update）
- 全局 CLAUDE.md：`<USER-HOME>\.claude\CLAUDE.md`（本 session 前不存在）
- SessionStart hooks 目前 4 個（settings.json）：
  1. permission-lifecycle audit check
  2. memory-index-size check
  3. auto-load-qa-mode SKILL
  4. llm-wiki-pull（新，背景 git pull）
- wiki 的 Claude 操作 SOP 在 `workflow-backup\llm-wiki\.claude\CLAUDE.md`（Karpathy 三層架構 SOP）
- SCHEMA.md 在 wiki root，定義 frontmatter 格式、page types、wikilink 規則
- wiki 目前頁面清單見 [[index.md]]（14 頁：9 entity / 2 concept / 2 summary / 1 stub）

## §D 踩雷

- `~/my-wiki` 寫進 CLAUDE.md → Claude 不知道路徑對應哪個目錄（Windows 無法解析 ~ 為相對路徑）→ 改成完整 Windows 絕對路徑 `<LEGACY-BACKUP-REPO>\llm-wiki\wiki\index.md`
- `todo-management-PURPOSE.md` 在 sources/2026-08-20-002-skill-knowledge-import/ 是亂碼（Big5 encoding，CP950 與 UTF-8 衝突）→ 歸檔但未 ingest；對應 wiki page 改從 KNOWLEDGE.md 取資料
