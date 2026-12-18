---
name: feedback-permission-path-format-windows
description: "Claude Code 權限規則(Read/Edit/Write)裡的檔案路徑必須用 Windows 原生反斜線格式,不能用 Git Bash 的 //c/... 或 /c/... 寫法"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: df343a13-144d-4729-ae6c-1128f55894f4
---

`settings.json` / `settings.local.json` 裡 `Read(path)` / `Edit(path)` / `Write(path)` 這類**檔案路徑**權限規則,路徑必須寫成 Windows 原生格式(反斜線,JSON 內用 `\\` 跳脫),例如:

```
"Read(<USER-HOME>\\.claude\\projects\\C--ClaudeCode\\memory\\**)"
```

不能寫成 Git Bash / MSYS 的掛載點格式,例如 `//c/Users/...` 或 `/c/Users/...`。

**Why:** Read/Edit/Write 的路徑比對是 Claude Code 在 Windows 原生程式碼層比對「實際解析出的絕對路徑」(例如 `<USER-HOME>\...\xxx.md`),不會經過 Git Bash 的路徑轉換。`//` 開頭在 Git Bash 裡其實是刻意跳過自動路徑轉換的寫法,寫進規則裡只會變成一段對不上任何實際路徑的字面字串。結果是:規則「看起來加了」、UI 上也不會報錯、但永遠不會生效——每次都還是會跳出權限提示,而且重開 App、開新對話都沒用,因為問題不是快取,是規則本身從一開始就沒對上。

這個坑第一次是在 2026-07-19 修 [Stock-query tool build progress](../home/project_stock_query_tool.md) 的 memory 讀取權限時發現的:`settings.local.json` 裡 memory/skills/process-logs 三組共 9 條規則都誤寫成 `//c/...` 格式,已改成反斜線格式修正。

**How to apply:**
- 新增任何 `Read(...)` / `Edit(...)` / `Write(...)` 這種**帶檔案路徑**的權限規則時,一律用 `C:\\...\\**` 反斜線格式,不要用 Bash 工具裡常見的 `/c/...` 或 Unix 風格路徑。
- 注意跟 `Bash(...)` / `PowerShell(...)` 規則區分:那些是比對「命令字串」本身(例如 `Bash(git -C \"<CLAUDECODE-ROOT>\\...\" status)`),路徑格式要跟著命令實際怎麼下(可能是 bash 風格),邏輯不一樣,不要混淆。
- 加完規則後,若還是在同一個問題上跳出權限提示,先懷疑「規則路徑格式錯」而不是「快取沒刷新」——重開 App/開新對話對這類問題沒有用。
- 可疑時用 PowerShell `ConvertFrom-Json` 驗證 JSON 語法沒壞掉,並直接檢查路徑字串是否為原生 Windows 格式。

相關: [Check taxonomy before Skill/Subagent/Plugin work](../common/feedback_skill_taxonomy_check.md) 的姊妹坑,都是「規則寫進去了但沒生效」的隱形陷阱類型。
