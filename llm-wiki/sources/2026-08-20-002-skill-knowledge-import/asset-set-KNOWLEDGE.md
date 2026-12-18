# Knowledge

累積 agent 在建立 / 稽核 asset 時實際踩到的錯誤與注意事項。每一項有 slug、標題與內文；`SKILL.md` 的 INDEX 段會用 slug 對應這裡的條目。

## 使用格式

```
### <slug>: <一句話標題>

**觸發情境**：什麼時候會遇到
**問題**：具體症狀
**處理**：怎麼繞 / 怎麼修 / 怎麼避免
```

## 條目

### verbatim-preserved-intact: 使用者原話段必須完整保留、不得修改刪減

**觸發情境**：更新 asset、或結構遷移舊格式 asset 到新格式時
**問題**：CHECKLIST 原文寫「append、未覆蓋」，被誤解成「只要不整段丟就可以重寫措辭／整理／刪減冗餘」；曾發生結構遷移時原話被改寫、部分段落被刪的事故
**處理**：使用者原話段是 verbatim quote — 逐字保留，包含冗餘與口語都不動。要調整目的敘述請動「整理版目的」段，不要動原話。新增內容只能 append 到段尾

### cjk-in-check-necessary-for-lang-match: 某些 check 為 match user-language 內容必須含少量 CJK

**觸發情境**：寫 check script 需要 match 使用者語言 heading 或字串（例如檢查 README.md 是否含某段使用者語言 heading）
**問題**：asset-set 規範「附掛 script 純英文」是為了避開 PowerShell 5.1 CP950 encoding pitfall；但這類 bilingual check 必須含 CJK literal 才能 match，會自 fail attached-scripts-english
**處理**：兩層機制並用：
1. attached-scripts-english check 掃 script 時，用 `\p{IsCJKUnifiedIdeographs}` 等 unicode block escape（純 ASCII pattern 但 match 到 CJK），避免 check 自己含 CJK literal
2. Whitelist 機制：check 檔頭加 `# lang-content-required` marker，attached-scripts-english 讀到就跳過該檔（承認 CJK unavoidable）。這些檔改用 UTF-8 BOM 儲存避開 encoding pitfall

### verbatim-override-per-user-directive: USER-PROMPT.md 可依使用者當次明確授權做 batch rename

**觸發情境**：使用者要求對 asset-set 做結構性 rename（例如 v0.7.0：`PURPOSE.md` → `README.md`），並明確授權將 USER-PROMPT.md 內同名字串一併換掉；含歷史語意反向保留（如「不需要 README」翻成「不需要 PURPOSE」）
**問題**：`verbatim-preserved-intact` 規則「不改動、不刪減、不改寫措辭」與使用者明確授權的 rename 衝突；機械式套 verbatim → spec 與 history 出現字面不一致
**處理**：只在使用者「當次、明確、逐項」授權時，才對 USER-PROMPT.md 做批次替換；替換範圍與時間必須 append 進 KNOWLEDGE.md（本次：v0.7.0 rename `PURPOSE.md`→`README.md`，2026-08-13）。無授權時嚴守 verbatim。歷史語意反向保留（例如 ban 語句翻轉）另作單點例外，不做批次

### ps1-cjk-literal-recurring-drift: PowerShell script 內嵌 CJK literal 反覆失守，audit / check script 尤其易犯

**觸發情境**：AI 為 audit / verify / check 目的寫 PowerShell script；script 需要 match user-language 內容（`README.md` / `USER-PROMPT.md` 常帶 CJK）；naïve 反射是把 CJK 直接內嵌為 script 字串或 regex pattern
**問題**：PowerShell 5.1 讀 `.ps1` 無 BOM 時用系統 codepage（TW Windows = CP950），CJK bytes 被誤解——常見表現為 regex parser 誤把「久」/「本」等後續 bytes 當成 `{x,y}` quantifier → ParseError；或整段字串誤譯導致 match 永遠 false。已在 2026-08-13 e06 audit script、以及更早的 `attached-scripts-english` check 上發生
**處理**（預設策略，寫任何 `.ps1` 之前先套用）：
1. **預設用 unicode escape**，不內嵌 CJK literal。regex pattern 用 `\uXXXX` 表 codepoint（例：U+6C38 U+4E45 對應「永久」，pattern 寫成反斜線 u 加十六進位碼點串）；掃 CJK 存在時用 `\p{IsCJKUnifiedIdeographs}` unicode block class
2. **例外走 whitelist**：檔頭 `# lang-content-required` marker + 檔案存為 UTF-8 BOM；`attached-scripts-english` check 讀到 marker 就跳過
3. **scope 認知**：規則精神涵蓋所有 AI 寫的 PowerShell script，不只 `script/hooks/tests`；`~/.claude/executions/**/checks/*.ps1` 這種 execution-context artifact 也適用
**歷史**：三處明文（README bullet 27、SKILL.md line 163 Language rule、KNOWLEDGE `cjk-in-check-necessary-for-lang-match`）+ `tests/coverage-self/attached-resources-shape.ps1` 有 attached-scripts-english check——多重冗餘仍反覆 drift。本條為觀察期紀錄；若下次仍犯即升級為硬 contract（PreToolUse hook 掃 `.ps1` write payload + `# lang-content-required` marker 判斷）

### kind-orthogonal-to-class: asset 有兩維 taxonomy — class（部署位置）+ kind（內容形狀）

**觸發情境**：擴充 asset-set 支援知識型／專案型 asset 時，思考「這種 asset 屬於什麼 class」
**問題**：直覺會想「加新 class 到 class table (例如 knowledge-asset)」，但這樣讓 class table 混雜兩種概念：既有 class 是「部署位置分類」（skill 放 skills/、command 放 commands/），塞 knowledge 進去就變「部署位置 + 內容形狀」混雜語意。之後若同一份 knowledge 內容想放 different location，class 系統就 conflict
**處理**：kind 跟 class 是兩維正交概念。class 決定 canonical location + deploy target；kind 決定 required files + verify subset。實作上 kind 由 README.md frontmatter `kind:` 宣告（無 = functional）；asset-verify dispatcher 用 kind 過濾 check（每支 check 頭有 `# applies-to-kinds` metadata）。class table 只加「新的部署位置需求」（例如 knowledge class 需要 `~/.claude/knowledge/` canonical location），不塞 kind 概念進去