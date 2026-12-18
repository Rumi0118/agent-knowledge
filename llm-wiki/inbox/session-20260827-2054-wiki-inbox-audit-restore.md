---
title: wiki inbox 刪除稽核與遺失原文救援
date: 2026-08-27
cwd: <CLAUDECODE-ROOT>
topics: [llm-wiki, git-recovery, data-integrity, ingest-pipeline]
status: raw
---

## §A 關鍵問題

`llm-wiki/inbox/` 只剩 `.gitkeep`，需要判定原文是「被 ingest 正常搬走」還是「被刪掉遺失」，遺失的要從 git history 救回。

---

## §B 結論・決策・解法

**1. 稽核結果：87 個曾被刪除，86 個安全、1 個真遺失**

- 稽核範圍：git 全歷史中所有從 `llm-wiki/inbox/` 刪除的檔案，共 87 個
- 比對方法：取刪除 commit 的父版本 blob hash，與 `sources/` 下同名檔案的 `git hash-object` 對比
- 結果：86 個 byte-identical 存在於 `sources/`（＝ ingest 流程的正常搬移，非遺失）、0 個內容不一致、**1 個完全無歸檔**

**2. 唯一遺失檔：`session-20260822-0010-sikulix-arch-log-ctrl.md`**

- 刪除 commit：`6da7eab`（2026-08-23 22:33:26 +0800）
- commit 訊息：`wiki: remove sikulix-arch-log-ctrl (superseded by game-scheduler interface)`
- `sources/` 無任何備份；`wiki/log.md` grep 不到對應的 `[INGEST]` 行
- 判定：這份筆記**從未走過 ingest**，是被人工判定「已被 game-scheduler 介面取代」直接刪除，內容沒有進入任何 wiki 頁面

**3. 決策：還原到 `inbox/` 而非 `sources/`**

- 理由：`sources/` 的語意是「已入庫的原文歸檔」，把從未 ingest 的檔案放進去等於謊報 pipeline 狀態，會讓後續 lint / 稽核誤判
- 放回 `inbox/` 才符合它真實的 pipeline 位置，也符合「inbox 原文不應被刪除」的規則

**4. 還原驗證（已通過）**

- 指令：`git show '6da7eab^:llm-wiki/inbox/session-20260822-0010-sikulix-arch-log-ctrl.md' > <目標路徑>`
- blob hash：`561ade84f48ac4f4461fa0b647b697f29e725390`
- 還原後 `git hash-object` 相同，4845 bytes，逐位元組一致，無編碼損壞

**5. 本次刻意不做的事**

- 不 ingest 這份還原的筆記：內容為 2026-08-22 的 SikuliX 架構／log 陷阱，部分可能已被 `[[game-automation-system]]` 覆蓋；且它用 `Get-WmiObject`，與 `[[claude-tool-rules]]` 記載的 `Get-CimInstance` 自我匹配注意事項可能存在新舊落差，ingest 前需先做事實比對
- 不補強流程機制（禁止直刪 inbox 的硬規則）：使用者明確指示「先把原文救回來就好，機制不完整後面再處理」

---

## §C 長期事實

| 項目 | 值 |
|---|---|
| inbox 原文的正確歸宿 | `llm-wiki/sources/<YYYY-MM-DD>-<NNN>-<slug>/`，由 `SCHEMA.md` 的 `[INGEST] ... archived: sources/<dir>/` 格式定義 |
| wiki 三層結構 | `<LEGACY-BACKUP-REPO>\llm-wiki\{inbox,sources,wiki}\` |
| 截至 2026-08-27 規模 | `sources/` 092 個歸檔目錄、`wiki/` 24 頁 |
| 稽核用指令 | `git log --diff-filter=D --name-only -- llm-wiki/inbox/` 列出刪除；`git rev-parse <commit>^:<path>` 取 blob hash 比對 |

**inbox 檔案刪除的判定準則**：`sources/` 有同名且 hash 相同的檔案 → 正常搬移；否則 → 真遺失，需從 git history 救回。

---

## §D 踩雷

**「inbox 是空的」被誤讀成資料遺失**
觸發條件：查 `llm-wiki/inbox/` 只看到 `.gitkeep`
現象：直覺認為原文被刪光
修法：inbox 空是 ingest 完成的正常狀態；要下遺失結論前，先用 `git log --diff-filter=D` 列出刪除清單，再逐檔對 `sources/` 做 hash 比對

**判定 superseded 就直接刪 inbox，繞過歸檔**
觸發條件：認為某份筆記內容已被新系統取代，直接 `git rm` 掉 inbox 檔案
現象：`sources/` 沒有備份、`wiki/log.md` 沒有 `[INGEST]` 紀錄，事後只能靠 git history 救；若 repo 被重建就永久遺失
修法：inbox 檔案只能搬到 `sources/`，不得直接刪除（機制硬規則待補）

**救回的檔案放錯位置**
觸發條件：直覺把從 git 救回的原文丟進 `sources/`
現象：`sources/` 語意是「已入庫」，會讓後續稽核誤以為該檔已 ingest，內容其實從未進 wiki
修法：依實際 pipeline 狀態決定——未 ingest 的還原到 `inbox/`，已 ingest 的才放 `sources/`

**檔名比對不足以證明內容完好**
觸發條件：看到 `sources/` 有同名檔就認定原文已保存
現象：無法排除內容在搬移過程被截斷或改寫
修法：用 `git rev-parse <commit>^:<path>` 取原始 blob hash，與 `git hash-object <現存檔>` 對比，hash 相同才算證據充分
