---
name: meta-create-skill
description: 建立新 SKILL 的 SOP——分類判斷、扁平命名慣例、SKILL.md/CHANGELOG.md 模板、位置選擇原則、建立後驗證。使用者要求「把這個存成 SKILL」時使用。
version: v1.0.0
---

## Loading

When this asset is loaded, before doing any work:

1. Read `README.md` to confirm what "done" looks like.
2. If the current task conflicts with README, stop and clarify with the user before proceeding.

This block runs at load time — it is the self-check that binds every session to README before any action is taken.

---

# meta-create-skill：建立新 SKILL

分類概念（Skill / Subagent / Slash command / Plugin）見 `[[meta-skill-taxonomy]]`；寫作內容規範見 `[[meta-skill-writing-guide]]`。

---

## 適用範圍/觸發條件

使用者要求「把這個存成 SKILL」或類似指示時觸發。

## 執行流程（SOP）

1. **判斷類型**：依 `[[meta-skill-taxonomy]]` § 4 決策程序判斷是 Skill / Subagent / Slash command。
2. **判斷分類**：內容屬於哪個主題（例如 `meta`、`ops`、`weather`、`synocam`）。不確定時先問使用者，不要自己猜。
3. **位置固定為扁平結構：`~/.claude/skills/<category>-<skill-name>/`**（例如 `ops-dual-remote-git-backup`）。**不可以**用巢狀資料夾（例如 `ops/dual-remote-git-backup`）——Claude Code 的 SKILL 掃描機制只認 `~/.claude/skills/<name>/SKILL.md` 這一層深度，多一層分類資料夾會導致該 SKILL 完全無法被系統找到、無法被 `Skill` 工具呼叫（2026-07-17 實測發現，見本 SKILL 的 CHANGELOG）。
4. 建立 `SKILL.md`，固定用這個模板：
   - YAML frontmatter：`name`（必須跟資料夾名稱完全一致）、`description`（決定觸發時機，要寫清楚）
   - 適用範圍/觸發條件
   - 執行流程（SOP）：明確步驟，不要用模糊語言，讓之後可以直接照做不用重新推導
   - 邊界與禁止事項：明確寫「不要做 X」，通常源自過去犯過的錯誤
5. 建立 `CHANGELOG.md`，記錄本次建立的日期與原因。
6. **先把分類 + SKILL.md 草稿內容給使用者看**，確認後才實際建立檔案（依 `workflow_confirm_before_execute` 規則）。
7. **建立後務必驗證**：用 `Skill` 工具實際呼叫一次剛建立的 SKILL 名稱，確認系統真的認得到，不要只假設檔案存在就等於可用。
8. 建立完成後，提醒是否要 commit + push 備份（見 `claude-backup` skill）。

---

## 新增位置選擇原則

加內容到既有 skill 前（不是建新 skill 時），先確認**哪個 skill 最適合放這個資訊**，不能只選當下在用的那個。

做法：

- 列出候選 skill（通常 1–2 個），說明各自的理由
- 若明顯只有一個合適位置，直接加並說明為什麼選這個位置
- 若兩個 skill 都適合，考慮主要的放一個、另一個加 `[[skill-name]]` 引用

**常見錯誤**：把內容加到「當下正在用的 skill」，而不是「最適合的 skill」。例如連線安全性設計原則放進 `synocam-test-workflow`，但實際上更適合放在 `synocam-test-writing`（撰寫規範）。

---

## 邊界與禁止事項

- 不要把「犯過的錯」另開一個章節放，要直接改寫進 SOP 本身變成規則或禁止事項；CHANGELOG 只負責記錄「為什麼改」，不重複放實際規則內容。
- 不要自己決定分類，遇到不確定的情況要先問使用者。
- 不要省略 `CHANGELOG.md`，每個 SKILL 都必須有一份。
- **不要用巢狀資料夾分類**（`<category>/<name>/`），一律用扁平結構 `<category>-<name>/`，分類靠檔名前綴辨識，需要時也可在 frontmatter 加 `category:` 欄位輔助標記（純 metadata，不影響掃描）。
- 建立新 SKILL 後不要跳過驗證步驟就直接告訴使用者「完成了」——必須實際呼叫確認過才算數。

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `README.md` — understand the intended outcome.
2. Check the personal LLM wiki for any prior caveat matching the current task.
3. Use the capabilities listed in this SKILL to reach the outcome.
4. Self-review against `README.md`'s goal-form bullets before declaring done.
5. If a new error or caveat surfaces that future runs should avoid, record it via `/wiki-save` to the personal LLM wiki instead of an asset-local file.
6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
7. Deliver only when the goal bullets are satisfied.
