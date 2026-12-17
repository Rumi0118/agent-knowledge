# PURPOSE — qa-execution-mode

## 使用者原文（逐字保留，不整理、不改寫）

來源模組：`i-have-adhd` skill。使用者要求把它改造成 QA 工程師專用工作模式：

> 我現在想要依照這個模組建成我所需要的工作模式
> 我的背景狀況我是個 QA 工程師
> 我需要的內容其實跟這個 SKILL 需求很像
> 明確的動作，明確的步驟，明確的時間
> 就是要特別加上 QA 這個背景需求
> 因為是產品把關最後一關，任何一個步驟都不能忽略細節
> 有點像是 ADHD 之後又再加上強迫症的感覺
>
> 這個方向有辦法加進去變成我的方案嗎

## 背景 / 問題

使用者是 QA 工程師，QA 是產品上線前的最後一關，任何步驟都不能忽略細節。`i-have-adhd` skill 的輸出塑形（明確動作、明確步驟、明確時間、恢復狀態、抑制岔題）高度符合需求，但缺少 QA 專屬的驗證與把關層。

## 目標

- 以 `i-have-adhd` 為底盤，疊加 QA 驗證層，讓每則回覆降低「缺陷逃逸到 production」的機率。
- 讓執行明確、驗證可觀察、假設可見、風險可被發現。
- 可作為**團隊通用**的工作模式分享給相同職責的同事。

## 非目標

- SKILL 本體不用 ADHD 框架敘述，而以 Senior QA Engineer 為敘事角色——這**純粹是寫作口吻的選擇**，不是隱私考量、也不是儲存／分享規範。`i-have-adhd` 只是概念來源，已依 asset-governance「逐字保留原文」的要求記錄於本 PURPOSE，就是一段來源字串；與其他檔案一樣正常儲存、正常分享，不做任何排除。
- 不強制依賴 `workflow-orchestrator` / `asset-governance`——這兩個是 optional 增強，qa 可獨立運作。

## 設計決策

- **底盤沿用 + QA 疊層**：保留 i-have-adhd 的骨架（lead with action / number steps / restate state / matter-of-fact errors / when-to-break / pre-send check），疊上 QA 專屬的 Verification、Definition of Done、Traceability、Risk-based、Blind spots、Confidence check。「強迫症」層即 QA 把關層。
- **SKILL 本體以「Senior QA Engineer」為敘事角色**：QA 職責框架是這個工具最貼切的口吻。`i-have-adhd` 是概念底盤來源，逐字記錄在 PURPOSE 供追溯，不影響任何檔案的儲存或分享範圍。
- **團隊共用、自足**：這是三層架構中唯一對外共用的一份；另兩個（workflow-orchestrator / asset-governance）為個人 optional 外掛。

### v1.0.0 相對草稿的三處調整（依使用者確認）

1. **回覆結構依任務大小縮放**：小任務只用核心三段（Next Action / Verification / Definition of Done），中大任務才展開完整結構——避免簡單問題被十段式結構撐爆。
2. **時間估計改為複雜度 S/M/L**：AI 給人類工時易誤導；僅在產出「人工測試計畫」時才用具體人工工時。
3. **清單上限 5 項維持原樣**（使用者未要求放寬）。
