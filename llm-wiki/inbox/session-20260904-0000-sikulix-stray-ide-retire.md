---
title: 退役 project/longterm/sikulix-stray-ide-process，改指向既有 wiki 頁
date: 2026-09-04
cwd: <CLAUDECODE-ROOT>
topics: [workflow-backup, taxonomy, project-classification, sikulix, permission-lifecycle]
status: raw
---

## §A 關鍵問題

使用者質疑 `project/longterm/sikulix-stray-ide-process/` 這個資料夾「看起來不適合專案記錄」，需要判斷是否該退役、如何處理。

## §B 結論・決策・解法

- 判定：這個資料夾內容是「空白 SikuliX IDE 搶焦點」已知瑕疵的偵測特徵 + 排查指令，屬**單一靜態事實**，不是持續推進的專案——`runtime/RESUME.md` 自己就寫「已知瑕疵，未修復」「尚無排定的修復計畫」，不符合 `TAXONOMY.md` 對 `project/longterm/` 的定義。
- 內容已完整（且更詳細）存在 `[[Game Automation System]]`（`llm-wiki/wiki/game-automation-system.md`）的「已知問題 → 空白 SikuliX IDE 搶焦點」節，屬重複記錄。
- 使用者選擇：**直接刪除整個 project 資料夾**（而非搬進 `knowledge/`）。
- 同步修正 2 處引用，改指向 wiki 頁面而非已刪除的 project 路徑：
  - `project/longterm/sikulix-game-automation/runtime/RESUME.md:66`
  - `skills/game-sikulix-run-validate/SKILL.md`（原本指向 `game-sikulix-index` SKILL 裡的 `project-sikulix-stray-ide-process` 段落）
- commit `a59ea15`「retire project/longterm/sikulix-stray-ide-process, superseded by wiki」，8 files changed, 2 insertions(+), 149 deletions(-)。只 push origin，未 push nas（使用者只要求 commit）。

## §C 長期事實

- `TAXONOMY.md` 的 boundary 規則：「單一事實、清單、參考資料不屬於 `project/`——那些應進 `knowledge/` 或 `llm-wiki/`」。`project/longterm/` 的定義是「持續存在、隨世界變動更新、沒有結束日的個人專案（例：魚缸、健身、陽台多肉）」，重點是**有持續進度**，不是單純存放一則事實。
- 判準可複用：遇到「這個 project 資料夾怪怪的」情境，先看 `runtime/RESUME.md` 有沒有在動（有沒有下一步、近期有沒有新 session log）；如果內容其實是靜態事實/診斷指令，且已有更完整的 wiki 頁面涵蓋，就是退役候選。

## §D 踩雷

`rm -rf` 刪除 `workflow-backup` repo 內的資料夾 → 被 `permission-lifecycle` hook 擋下（訊息：`[permission-lifecycle] BLOCKED -- rm -rf is destructive. List paths and ask the user to run manually.`）→ 修法：改列出完整路徑，請使用者自己用 PowerShell 執行 `Remove-Item -Recurse -Force <path>`，Claude 不能代為執行這類破壞性刪除；刪除完成後才由 Claude 接手 `git add`（只加真正改到的路徑）+ commit。
