---
title: QA mode 為何無法在新 session 強制啟動
date: 2026-08-25
cwd: <CLAUDECODE-ROOT>
topics: [qa-mode, hooks, claude-code, enforcement]
status: raw
---

## §A 關鍵問題

為什麼新 session 開頭都沒有自動進入 QA mode？Hook 設定是否還有效？

---

## §B 結論・決策・解法

### 診斷結果

Hook 設定本身存在且格式正確：
- `SessionStart` hook：注入「請 call `Skill(qa-execution-mode)`」指令
- `UserPromptSubmit` hook：每輪注入 QA mode 核心規則提醒

**但問題根源是：hook 只輸出 advisory 文字進 context，Claude 自行決定要不要遵守。**

Hook 執行鏈：
```
hook ps1 執行 → additionalContext 注入 context →
Claude 看到「SESSION-START REQUIRED ACTIONS」→
Claude 決定要不要照做（不保證）
```

### Claude 原文（逐字）

**問：為什麼現在新 session 都沒有開 QA mode 了？**

> 問題找到了。
>
> **機制正常，但不可靠**
>
> Hook 設定是好的——`SessionStart` 注入了「請你 call `Skill(qa-execution-mode)`」的指令，`UserPromptSubmit` 每輪再提醒一次。這個 session 有效（我在第一輪確實 call 了）。
>
> 但根本問題是：**hook 只是 *指令*，不是 *強制執行***。
>
> ```
> Hook 輸出 → additionalContext 注入 context →
> Claude 看到「SESSION-START REQUIRED ACTIONS」→
> Claude 決定要不要照做
> ```
>
> **這 session 為什麼有效**：第一則訊息就是在問 QA mode，所以 setup 和任務是同一件事，很難跳過。
>
> **其他 session 為什麼失效**：使用者一開口就是具體任務，Claude 衝進去做事，session-start 的 3 個動作被隱性略過了。

**問：CLAUDE.md 對你來說也只是建議，明明比 hook 強制力還低**

> 你說的對。
>
> `CLAUDE.md`、hook 的 `additionalContext`、skill 的 README——**這三個都是文字，都是建議**。Claude 看到後自行判斷要不要遵守，沒有任何一個是真正的強制機制。
>
> **現有機制的實際強度排序**：
>
> | 機制 | 時機 | 實際強度 |
> |---|---|---|
> | `UserPromptSubmit` hook | 每一輪都注入 | 最難忽略——每次都提醒 |
> | `CLAUDE.md` | 永遠在 context | 中——但 context 大時容易降權 |
> | `SessionStart` hook + Skill call | 開頭一次 | 最弱——Claude 衝任務就跳過 |
>
> **真正的問題**：Claude Code 沒有「強制執行 behavior」的機制。Hook 能做的只有：
>
> - 注入文字進 context（advisory）
> - 用 `decision: block` 擋 *tool call*（但沒辦法強迫 Claude *發動* tool call）
>
> 所以 QA mode 本質上依賴 Claude 在每輪都有「讀到提醒 → 決定套用」這個行為鏈不斷裂。
>
> **最誠實的結論**：目前 `UserPromptSubmit` hook 每輪注入是最高的可達到強度，但它仍然不是 100%。你觀察到的「懶惰就不開」現象，是 Claude 在 session 開頭省略了 skill call，但後續每輪的 hook reminder 也可能沒有嚴格被執行到。
>
> 要提高可靠性，唯一方向是讓 `UserPromptSubmit` 注入的文字更短更尖銳（更難被忽略），而不是加更多層「建議」。

**問：是不是最簡單的就是不要用 claude code 改去用 codex 或者 gemini**

> 換工具解決不了這個問題。
>
> **Codex、Gemini CLI 的架構完全一樣**：你寫 system prompt 說「請用 QA 模式」，LLM 自行判斷要不要遵守。這是所有現行 LLM tool 的共同限制，不是 Claude Code 特有的。
>
> **你真正面對的選擇只有兩個**：
>
> **A — 接受它，降低期望**
> QA mode 是「幫助 Claude 組織回覆的建議框架」，不是「強制 QA 流程的保證」。現在的 `UserPromptSubmit` hook 已經是這個架構下能做的最多了。
>
> **B — 改變使用方式**
> 不期待 Claude 自動進入 QA mode，改成你覺得需要的時候手動喊 `/qa-execution-mode`，讓它在這輪確實執行一次 Skill load。
>
> 換工具是最麻煩、收益最少的選項。問題根源是「LLM instruction-following 不穩定」，這個換哪家都一樣。

---

## §C 長期事實

**Hook 路徑**：
- `<USER-HOME>\.claude\hooks\auto-load-qa-mode\hook-session-start.ps1`
- `<USER-HOME>\.claude\hooks\auto-load-qa-mode\hook-userpromptsubmit-qa-mode.ps1`

**架構事實（跨 LLM 通用）**：
所有 LLM CLI tool（Claude Code / Codex / Gemini CLI）的 system prompt、hook context、config file 都是 advisory text，不是強制 behavior。沒有任何機制可以 100% 保證 LLM 遵守 behavioral instruction。

**強度上限**：`UserPromptSubmit` hook（每輪注入）是目前可達到的最高強度，但仍非強制。

**可行的使用方式調整**：需要 QA mode 時手動 `/qa-execution-mode`，比依賴自動啟動更可靠。
