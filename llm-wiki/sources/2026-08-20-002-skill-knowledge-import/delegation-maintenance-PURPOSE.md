# PURPOSE

## Curated goal items

本 SKILL 是 delegation 派工架構的**方法論**，內容只放「怎麼做」，不放「有哪些」。變動清單一律另存於 `~/.claude/DELEGATION-INDEX.md`。

四個涵蓋面：

1. **入口 script 建立與強化 SOP**——「這一類 agent-facing verb 入口 script」（`asset.ps1` 為當前唯一實例）的命名、位置、interface、MEMORY resolver template、從零建立、加 verb、修 bug、bump 版本
2. **DELEGATION-INDEX 日常維護 SOP**——新增 / 編輯 / 合併 / 退役 verb / MCP tool / subagent
3. **新機器 bootstrap**——檔案級自足，不假設 `asset.ps1` 已存在；含 `templates/` 子目錄兩份種子範本（INDEX 骨架 + CLAUDE.md `## Delegation` pointer 段）
4. **健康檢查**——INDEX 對 `describe` 交叉比對、`agents/` 目錄比對、`CLAUDE.md` pointer 存在

## 使用者原文（逐字保留）

**v1.0.0 觸發**：設計 DELEGATION-INDEX.md 維護方案（新增/編輯/合併/刪除）。這個裡面我要更新觀念。這個維護方案內容要有：1. 新機器怎麼套用這一整個方案，也就是 TODO 的 [maintenance] delegation-simplify Phase 5/6: build new delegation surface。2. 套用之後裡面運作怎麼維護，就是原本寫的派工員工的（新增/編輯/合併/刪除）方法。

我希望這一份只有方法，列表之類需要一直維護的另存。

會有時間續的問題，部屬的時候不一定會有 asset.ps1。以性質來說 asset-storage-generator 應該可以併到方法論裡面，就可以在部屬的時候把他建出來。

asset-storage-script-generator 的內容併進來，因為原本單一只為了 asset.ps1，併進來可以改敘述變成這一類的 verb 建立方法。

**v1.1.0 觸發**：兩個都存範本放在 delegation-maintenance 底下並明示那是範本，這樣可行嗎。

**v2.0.0 觸發**：幫我用 asset-set 重構 delegation-maintenance。checklist 加上一個檢查項目：檢討過程有沒有 TOKEN 更節省的方法。

**v2.1.0 觸發（2026-08-10）**：
- 「我想把 workflow-orchestrator 變小，delegation-maintenance 拆分成兩個 delegation-enhance 負責看問題，delegation-maintenance 負責動手改」
- 「三段接力：workflow-orchestrator → delegation-enhance → delegation-maintenance。前一階段完成後，才交給下一階段」
- 「delegation-enhance 負責看問題，delegation-maintenance 負責動手改」
- 「merge 判斷由 enhance 負責沒錯」

## 責任分家 — 2026-08-10 (v2.1.0)

### 背景

原 delegation-maintenance §4.3 Merge / §4.4 Retire 章節混合了「什麼時候該 merge / retire」的觸發判斷與「怎麼 merge / retire」的實作步驟。加上使用者要把 workflow-orchestrator 的 Optimize / Capture 責任分家，新開 `delegation-enhance` 承接檢討層——本 SKILL 順勢明確定位為「實作層」。

### 變更

- SKILL.md description：開頭加「the implementation half of the enhance/maintenance pair. Sibling SKILL delegation-enhance decides what to change; this SKILL executes the changes」，末段補「trigger judgment for merge/retire delegated to delegation-enhance」
- SKILL.md：新增 `## Input` 章節（Trigger 之後、§0 之前），明示本 SKILL 為實作層、發現與判斷由 `[[delegation-enhance]]` 負責，並列直接呼叫允許條件（bug fix / bootstrap / straight add）
- SKILL.md §4.3 Merge：開頭補一段「Trigger judgment is delegated to `[[delegation-enhance]]`」，原三條觸發條件維持作為 spec，讓 enhance 評估用
- SKILL.md §4.4 Retire：開頭補一段「Trigger judgment is delegated to `[[delegation-enhance]]`」
- SKILL.md Boundary：`This SKILL does not` 段首條新增「Decide whether a change is worth making — that judgment belongs to `[[delegation-enhance]]`」
- SKILL.md frontmatter `related_skills` 加 `delegation-enhance`
- 版本 v2.0.0 → v2.1.0

### 設計決策

**minor bump（additive change）**：新增 Input 段、補三處 sibling 引用；既有 §2 / §3 / §5 / §6 完全不動，§4 步驟完全不動——本次是「補說明白」不是「重寫」。CHECKLIST 不需更新（原有 Required / Quality 條目仍全數適用）。

**保留 §4.3 / §4.4 的 spec**：原本的觸發啟發式（overlap ≥ 70% / wrapper collapse / composed use）留在原位，作為 enhance 與 maintenance 共享的評估語彙。enhance 判斷時參照這裡；maintenance 執行時對照這裡。不搬去 enhance 是為了避免 spec 從實作層漂走。

**允許使用者直接呼叫 maintenance**：明確 bug fix / bootstrap / straight add 情境下不強制先跑 enhance，避免出現 v1.1.0 → v1.1.1 workflow-delegation 那種「多一層 gateway 反而拖慢工作」的震盪（見 workflow-orchestrator KNOWLEDGE `[[avoid-premature-sub-architecture]]`）。

