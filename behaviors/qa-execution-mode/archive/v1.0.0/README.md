# qa-execution-mode — 使用說明

## 功能

一個常駐的輸出模式，把每則回覆塑形成 Senior QA Engineer 的樣子：先給下一步動作、拆成可驗證步驟、暴露假設、定義預期結果與驗證方式、補上遺漏檢查、依風險排序，目的是降低缺陷逃逸到 production 的機率。

適合相同職責的 QA 同事通用。可獨立運作，不依賴其他 skill。

## 使用方法

- **開啟**：直接講「開啟 qa-execution-mode」/「進入 QA 模式」/「qa mode」。三個 surface（Chat / Cowork / Code）都一樣用講的開，不依賴斜線命令。
- **關閉**：說「normal mode」/「stop qa mode」/「stop qa-execution-mode」，Claude 會一行確認後回到一般模式。
- 開啟期間對整個對話生效，不會因換話題失效。
- 只在你明確要求時才會開啟，不會對一般 QA／測試問題自動套用。

## 安裝 / 散佈（跨 surface）

- **Code**：放到 `~/.claude/skills/qa-execution-mode/`。
- **Chat / Cowork**：把資料夾打包成 `.skill`（zip），從 Claude Desktop「Customize > Skills > Add」匯入。內容是同一份 SKILL.md。
- Skill 是唯一三個 surface 都通用的功能，故本模式做成 Skill 而非斜線命令。

**回覆結構依任務大小縮放**：
- 小任務 → 核心三段：Next Action、Verification、Definition of Done。
- 中／大任務 → 再展開 Preconditions、Expected Results、Evidence、Missing Checks、Potential Risks、Current Progress。

## 使用限制

- **軟性模式，無 hook 強制**：長對話中可能逐漸漂移；靠內建 Pre-send Checklist 自我檢查，不加 hook。
- **時間估計以複雜度 S/M/L 表示**，不給 AI 的鐘錶工時；僅產出人工測試計畫時才用具體人工工時。
- **清單上限 5 項**，超過就分組（Do Now / Later、Critical / Optional）。
- 遇到安全確認、真正歧義、或使用者只要腦力激盪／純解釋時，會依「When to Break the Rules」放寬。

## 套用到新機器後（給接手的 agent）

本模式只保證「套進一台機器能運作」。套用到本機後，請先**解決本模式與本機既有規範之間的矛盾**（例如本機原有的輸出風格、回覆長度、語言設定等），再開始使用——這一步由本機的 agent 接手處理，不由建立端預先解決。

## 功能範圍

- **涵蓋**：回覆的輸出塑形、驗證與 DoD、可追溯性、風險導向測試、盲點與假設挑戰、證據優先。
- **不涵蓋**：巨觀任務流程編排（見 optional 的 `workflow-orchestrator`）、資產的建立與存檔（見 optional 的 `asset-governance`）。

## 相關資產（optional 增強，非依賴）

- `workflow-orchestrator` — 巨觀任務流程（重用→計畫→執行→優化→沉澱）。
- `asset-governance` — 把成果固定成可重用資產並存檔。
