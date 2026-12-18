---
title: 拆解 sikulix-runcmd-dependency 專案骨架，分散存入 SKILL/wiki/contract
date: 2026-09-09
cwd: <CLAUDECODE-ROOT>
topics: [sikulix, runcmd, project-dismantle, contract, game-sikulix-index]
status: raw
---

## §A 關鍵問題

使用者判定 `project/repeatable/game-automation/sikulix-runcmd-dependency/` 沒有獨立治理目標，要求拆解，依內容類型（使用方法／流程／踩雷／審核結果）分散存到 SKILL／command／wiki／contract 四處，之後使用者手動刪除整個資料夾。

## §B 結論・決策・解法

- 逐檔核對 6 個骨架檔案：實質內容只集中在 `agent/PROJECT.md`；`INDEX.md`／`requirements-raw.md`／`agent/AGENT.md`／`runtime/RESUME.md`／`runtime/PROCESS_LOG.md` 都是骨架本身的導覽/空白記錄，無獨立內容，判定隨資料夾刪除即可、不需遷移。
- 踩雷知識（RunCMD/RebootRemote 依賴遠端 CMD 視窗）本來就已經完整存在於 wiki `[[Game Automation System]]`「RunCMD 依賴 CMD 視窗」節；本次只補上該節缺少的「適用範圍（2026-09-04 查證）」呼叫者表（`RunCMD`: PokeCard.py/Nikke.py/NikkeArkCap.py/NikkeCheck.py；`RebootRemote`: 再加 GF2.py/NikkeMoneyTest.py）。
- 使用方法/診斷認知寫進 `skills/game-sikulix-index/SKILL.md` 的 Critical Rules 區塊，新增一節（成因＋log 關鍵字＋已知未修狀態），並指回 wiki 頁全文，讓新 session 不需經過已刪除的專案資料夾也能取得診斷線索。
- 「流程存成 command」的部分判定 **accept（不產生）**：逐項核對後，這個缺陷屬「已知但未修」，唯一的「流程」是人工遠端重開 CMD 視窗，不構成可固化的重複性 SOP，本質上就是踩雷知識的應用面，硬做一個 command 只會是空殼。
- 審核結果依 `CONTRACT.md` 正式流程走：開了 `plans/dismantle-sikulix-runcmd-dependency/dismantle-sikulix-runcmd-dependency.md`，Contract + Evidence 兩段，4 個 outcome（O1 稽核 6 檔／O2 wiki 補齊／O3 SKILL 補齊／O4 無死連結）全數 GREEN。
- 順手修正現役 `project/repeatable/game-automation/nikke/agent/PROJECT.md:178` 的活躍交叉引用（原本指向即將刪除的專案路徑），改指向 wiki 頁，避免資料夾刪除後產生死連結。其餘提及本專案路徑的地方（PROCESS_LOG 歷史記錄、`project/one-shot/20260907-apply-claude-skills-workflow` 的 2026-09-08 領域快照、`skills/_inbox/game-automation-ops`）判定為歷史記錄或已停用 parked skill，非導覽指標，比照本專案自身 PROCESS_LOG「歷史事實不回溯修改」的慣例保留不動。

## §D 踩雷

**觸發條件**：判定一個 `project/repeatable/<domain>/<topic>/` 骨架專案「無治理目標」要拆解，機械套用「使用方法→SKILL／流程→command／踩雷→wiki／審核→contract」四分類模板。
**現象**：內容不會均勻落在四類——這個案例的「流程」類完全是空的（該缺陷已知未修，沒有可重複執行的 SOP），若硬要湊一個 command 出來會是空殼、日後沒人會用也沒人會維護。
**修法**：逐檔案核對實際內容再判定去向，而不是先假設四類都各有東西；沒有內容的類別直接在 Contract 的 Evidence 裡記一筆 finding + `disposition: accept`，說明「查過了、確實沒有」，不要為了湊滿分類而製造空洞資產。
