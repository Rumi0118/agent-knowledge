# PURPOSE — delegation-enhance

## 目標

派工與工作流程的**檢討層**。對一段已完成的工作做一次 audit，找出：

- 有沒有重複派工可以固化
- 有沒有 cost mismatch（大砲打小鳥 / 應派沒派）
- 有沒有值得自動化的重複動作
- 有沒有值得沉澱的知識
- 有沒有既有資產可以擴充 / 合併 / 退役
- 結果和預期有沒有落差、原因是什麼

只輸出「問題 → 原因 → 建議怎麼改」三段，**不動手改**。實作動作交棒給 `[[delegation-maintenance]]` 或 `[[asset-set]]` 等下游 SKILL。

## 非目標

- 不動 `asset.ps1`
- 不動 `~/.claude/DELEGATION-INDEX.md`
- 不動任何 SKILL / 腳本內容
- 不為新工作做規劃或派工決策（那是 `[[workflow-orchestrator]]`）
- 不自動觸發（由使用者或 work-mode 決定何時呼叫）

## 使用者原文（逐字保留）

**v1.0.0 觸發（2026-08-10）**

- 「我想把 workflow-orchestrator 變小，delegation-maintenance 拆分成兩個 delegation-enhance 負責看問題，delegation-maintenance 負責動手改」
- 「因為這是個人使用，不需要把它設計成一套很完整的企業級 workflow platform」
- 「三段接力：workflow-orchestrator → delegation-enhance → delegation-maintenance。前一階段完成後，才交給下一階段。不要互相嵌套」
- 「delegation-enhance：只管『做完後，有沒有值得改善』。它不是 workflow 的一部分，也不是每個任務都一定要跑。它比較像有需要時才叫來做一次 review」
- 「它看的是：這次有沒有重複工作？有沒有不必要的 delegation？backend 選擇是否合理？有沒有值得做成 verb？有沒有值得 automation？現有 delegation asset 有沒有問題？有沒有需要新增 / 修改 / 合併 / retire？」
- 「然後只產生：問題 ↓ 原因 ↓ 建議怎麼改。它不要直接改。這個界線很重要」
- 「不要做成太正式的『系統』：Proposal / Approval / phase management / metadata 都先不要，除非未來真的遇到管理上的痛點」
- 「Optimize / Capture 完全交出去給 delegation-enhance」
- 「用我的名字」（拍板命名 `delegation-enhance`）
- 「呼叫不自動，我之後會用 work mode 處理這個順序」
- 「merge 判斷由 enhance 負責沒錯」

## 設計決策

### 1. 命名對稱 `delegation-enhance` / `delegation-maintenance`

`delegation-maintenance` 是實作層（動手改 asset.ps1 / INDEX / SKILL）；本 SKILL 是判斷層（看有沒有值得改）。前綴一致清楚 signal「兩份是同一個域的姐妹 SKILL」，方便將來被 work-mode 順序串接。

### 2. Gated 觸發，不自動載入

使用者原文明示「呼叫不自動，我之後會用 work mode 處理這個順序」。description 走「明確要求才開」語意（與 workflow-orchestrator / qa-execution-mode 同款）。不進任何其他 SKILL 的 Lifecycle。

### 3. 六個檢視面向來源

- 面向 1 / 6 抄自 workflow-orchestrator v1.2.0 的 Delegation Branch Wrap-up 段（Repeated delegation、Result vs expectation gap）
- 面向 2 綜合自 delegation-maintenance §1 Cost hierarchy
- 面向 3 / 5 抄自 workflow-orchestrator v1.2.0 Rules 4/5/7（Detect Repetitive / Recommend Automation / Improve Existing Assets）
- 面向 4 抄自 workflow-orchestrator v1.2.0 Rule 6（Capture Reusable Knowledge）

六面向合起來取代原本散在兩份 SKILL 內的檢討條目。

### 4. 明確的「不動手」邊界

Boundary 是本 SKILL 的核心價值。若允許本 SKILL 自己改，就會退化回 v1.2.0 的 workflow-orchestrator 萬能 SKILL 型態，使用者已明示避免。所有 recommendation 一律指名交棒對象（`[[delegation-maintenance]]` §4.x / `[[asset-set]]` / 其他）。

### 5. 固定輸出格式 `問題 → 原因 → 建議怎麼改`

三段格式使用者原文親自畫出。維持一致格式讓下游 SKILL（或人）可以機械式接手實作，也讓 audit trail 可讀。

### 6. 不做重量級 governance

使用者原文明示：「不需要 proposal repository / formal ticket / approval workflow / improvement database / phase management / 一堆新的 metadata」。本 SKILL 只做 review + 輸出，不建管理檔案；改善狀態追蹤走 TODO 或 memory 即可。

### 7. Merge / retire 觸發判斷由本 SKILL 負責

原本 `delegation-maintenance` §4.3 / §4.4 混合了「什麼時候該 merge / retire」的判斷條件與「怎麼 merge / retire」的實作步驟。本次拆分讓判斷條件的**觸發**移到本 SKILL 的面向 5，delegation-maintenance 那邊的 spec 保留但補一句「觸發由 delegation-enhance 判斷」。
