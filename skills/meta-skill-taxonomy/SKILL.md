---
name: meta-skill-taxonomy
description: Claude Code 擴充功能統一分類——三個 surface（Chat/Cowork/Code）× Skill/Subagent/Slash command/Hook + Plugin 容器。整理、新增、討論擴充功能時使用。名詞以 Anthropic 官方為準。
version: v1.0.0
---

## Loading

When this asset is loaded, before doing any work:

1. Read `README.md` to confirm what "done" looks like.
2. If the current task conflicts with README, stop and clarify with the user before proceeding.

This block runs at load time — it is the self-check that binds every session to README before any action is taken.

---

## 快速查找（依你的疑問）

| 你想知道 | 跳到 |
|---|---|
| Chat / Cowork / Code 這三個是什麼 | § 1.1 |
| Skill / Subagent / Slash command / Hook 分別是什麼 | § 1.2 |
| Plugin 到底是不是「一種 skill」 | § 1.2 尾段 |
| 哪個 surface 支援哪個功能 | § 2 |
| 檔案實際存哪裡 | § 3 |
| 新增內容我該選哪一種功能 | § 4 |
| Repo 目錄如何對應官方功能 | § 5 |
| Hook 跟 Skill / Memory 的差異 | § 6 |
| 想看官方詳細規格 | § 末 |

---

## 1. 名詞定義

### 1.1 Anthropic 三個部署 surface

Claude Desktop app 內建的運作模式，對應到不同 UI 位置：

| Surface | 官方 UI label | 位置 / 觸發方式 | 用途 |
|---|---|---|---|
| **Chat** | 「Chat」toggle | Claude Desktop → Home 分頁 → 輸入框 toggle 選 Chat | 純對話模式 |
| **Cowork** | 「Cowork」toggle | Claude Desktop → Home 分頁 → 輸入框 toggle 選 Cowork | 協作/agent 模式 |
| **Code** | 「Code」分頁；或 CLI `claude` | Claude Desktop → Code 分頁；或終端機直接跑 `claude` | Claude Code——agentic 編碼工具，可讀寫檔案、跑 shell 指令 |

（舊版 Claude Desktop 是三個平行分頁；現在 Chat + Cowork 合併到 Home，Code 仍是獨立分頁。）

### 1.2 Anthropic 三個擴充功能 + 一個系統層機制 + 一個容器

| 官方名稱 | 是什麼 | 內容格式 |
|---|---|---|
| **Skill**（Agent Skills）| 打包好的指令集，Claude 依情境自動載入 | `SKILL.md`（YAML frontmatter + Markdown 內容）|
| **Subagent** | 隔離 context 的專用子代理人，跑完回傳結果 | 單一 `.md`（frontmatter 定義 name/description/tools）|
| **Slash command** | 使用者輸入 `/name` 觸發的固定命令 | 單一 `.md`（Markdown 內容展開成 prompt）|
| **Hook** | **系統層機制**——事件觸發、無條件執行，不經過 Claude 判斷 | `settings.json` 的 `hooks` 區塊（或 Skill frontmatter 內）|
| **Plugin** | 打包容器，**不是**第四種功能 | 目錄含 `.claude-plugin/plugin.json` manifest，可打包上述三種一起分發 |

**Plugin 的角色**：容器/發布單位。一個 Plugin 內可以同時含 Skill / Subagent / Slash command / Hook / MCP server。安裝 Plugin 就是同時安裝它內含的所有東西。

---

## 2. 支援矩陣：哪個 surface 支援哪個功能

| 功能 | Chat | Cowork | Code |
|---|:---:|:---:|:---:|
| Skill | ✅ | ✅ | ✅ |
| Subagent | ❌ | ❌ | ✅ |
| Slash command | ❌ | ❌ | ✅ |
| Hook | ❌ | ❌ | ✅ |
| Plugin（作為安裝機制）| ❌ | ❌ | ✅ |

**要記住的一件事**：**Skill 是唯一跨三個 surface 都能用的功能**。想做「Chat + Cowork + Code 都用得到」的內容，只能寫成 Skill。

---

## 3. 部署路徑對照

### 3.1 Claude Code 端（依官方 [Create plugins](https://code.claude.com/docs/en/plugins.md) 文件）

| 功能 | Standalone（`~/.claude/`）| Plugin 內 |
|---|---|---|
| Skill | `skills/<name>/SKILL.md` | `<plugin>/skills/<name>/SKILL.md` |
| Subagent | `agents/<name>.md` | `<plugin>/agents/<name>.md` |
| Slash command | `commands/<name>.md` | `<plugin>/commands/<name>.md` |
| Hook | `settings.json` 的 `hooks` 區塊；或 Skill YAML frontmatter | `<plugin>/hooks/hooks.json` |
| MCP server | `settings.json` 的 `mcpServers` | `<plugin>/.mcp.json` |
| Plugin manifest | — | `<plugin>/.claude-plugin/plugin.json` |

Standalone 的 Skill 呼叫名稱為 `/skill-name`；Plugin 內的 Skill 為 `/plugin-name:skill-name`（強制加 namespace 避免衝突）。

### 3.2 Claude Desktop 端（Chat / Cowork）

Skill 在 Desktop 端以 `.skill` 副檔名的檔案匯入（實際上是 zip 起來的資料夾，內含 `<skill-name>/SKILL.md`）：

- 匯入位置：Claude Desktop → Customize > Skills → Add
- 匯入後由 Desktop 內部管理（綁 Anthropic 帳號同步），檔案系統上沒有明顯路徑
- **內容格式（SKILL.md）跟 Claude Code 一致**——兩邊是同一個 Skill 功能，不同部署管道

---

## 4. 決策程序：新增內容該選哪個功能

**Step 1：內容性質是哪一種？（優先判斷）**

| 內容性質 | 選 |
|---|---|
| 知識/規則/規範/查詢流程/操作習慣（讓 Claude 自己遵循）| **Skill** |
| 獨立任務執行（派子 Claude 隔離 context 去跑、回傳結果）| **Subagent** |
| 使用者用 `/name` 主動觸發的固定命令 | **Slash command** |
| 在特定**事件點**自動執行（不靠 Claude 判斷）| **Hook** |

**Step 2：Surface 需求（如果 Step 1 選 Skill）**

| Surface 需求 | 部署方式 |
|---|---|
| 只在 Code 用 | Skill（standalone 在 `~/.claude/skills/<name>/SKILL.md`）|
| Chat + Cowork + Code 都要用 | Skill（打包成 `.skill` zip，由 Claude Desktop 從 Customize > Skills 匯入）|

Step 1 選 Subagent / Slash command / Hook 的都只能在 Code 用，surface 不用問。

**Step 3：要跨專案分享/版本化管理？**
- 是 → 上述功能**打包成 Plugin**（不是第四種選擇，是套在上面的分發機制）
- 否 → Standalone 即可

## 常見誤區

**「內容只在 Code 用 = 該用 Subagent」——錯誤**

Subagent 的關鍵**不是 surface 限制**，是「隔離 context 執行任務」。像「攝影機 API 合法值查表」這種知識性內容即使只在 Code 用，性質也是 Skill（Claude 讀了進 context 用來判斷），不是 Subagent（開新 context 跑任務）。

判斷方法：問「這份內容是給 Claude 讀進主 context 使用（→ Skill），還是派子 Claude 開新 context 跑任務（→ Subagent）？」——不是「這份內容在哪個 surface 用」。

---

## 5. Repo 目錄對照

Repo 目錄結構完全對齊 § 3 的官方部署路徑。

### 5.1 備份 repo（`workflow-backup`）

| 目錄 | 內容格式 | 說明 |
|---|---|---|
| `skills/<name>/SKILL.md` | Skill 定義（Standalone 格式）| 透過 Junction 自動同步到 `~/.claude/skills/` |

**目前沒有進 `workflow-backup` 的 Subagent 或 Slash command**：`~/.claude/commands` 和 `~/.claude/agents` 不是 Junction，是各自獨立的實體資料夾，內容沒有對應放進 repo 備份（見 `claude-backup` SKILL）。

---

## 6. Hook 詳解與比較

### 6.1 三層機制比較

| | Memory | Skill | Hook |
|---|---|---|---|
| **本質** | Claude 的背景知識 | Claude 的工作 SOP | 系統自動執行的動作 |
| **觸發方式** | Claude 讀取、自己套用 | Claude 被呼叫時載入 | **事件驅動，無條件執行** |
| **執行者** | Claude（判斷） | Claude（照 SOP 做） | **機器（不經過 Claude 判斷）** |
| **可靠度** | 靠 Claude 記得用 | 靠 Claude 記得呼叫 | **機制層保證，一定跑** |
| **格式** | Markdown 文件 | Markdown 文件 | Shell command / HTTP / MCP tool / Prompt / Agent |

**關鍵差異**：Memory 和 Skill 都是「給 Claude 看的文件」，Claude 可能漏掉或跳脫。Hook 是「給系統看的指令」，**Claude 沒有辦法跳過它**。

### 6.2 事件分類（官方完整清單）

| 類別 | 事件 |
|---|---|
| Session | `SessionStart`、`SessionEnd`、`Setup` |
| 使用者輸入 | `UserPromptSubmit`、`UserPromptExpansion` |
| 工具執行 | `PreToolUse`、`PostToolUse`、`PostToolUseFailure`、`PostToolBatch`、`PermissionRequest`、`PermissionDenied` |
| Subagent | `SubagentStart`、`SubagentStop`、`TeammateIdle` |
| Task | `TaskCreated`、`TaskCompleted` |
| 系統 | `Stop`、`StopFailure`、`ConfigChange`、`CwdChanged`、`FileChanged`、`InstructionsLoaded` |
| Context | `PreCompact`、`PostCompact` |
| 顯示 | `MessageDisplay`、`Notification` |
| Worktree | `WorktreeCreate`、`WorktreeRemove` |

**這台機器目前用到的事件**：
- `SessionStart` → here-local-hook（讀信箱）+ permissions-audit-hook（計規則數）
- `PreToolUse` → bash-metachar-hook（偵測複合指令）
- `Stop` → here-local-hook（清理 session 登記）

### 6.3 Hook 類型（官方 5 種）

| 類型 | 說明 | 適用情境 |
|---|---|---|
| `command` | 執行 shell 指令，stdin 收 JSON | 最常用；本機 script 全用這個 |
| `http` | POST JSON 到 HTTP endpoint | 需要外部服務驗證時 |
| `mcp_tool` | 呼叫已連接的 MCP server 工具 | 在 hook 內呼叫 MCP 工具 |
| `prompt` | 送 prompt 給 Claude 做 yes/no 判斷 | 語意層面的審核（比 command 慢）|
| `agent` | 開子 agent 用工具驗證 | 複雜驗證邏輯（實驗性）|

### 6.4 PreToolUse 的三種輸出模式

| 輸出 | 效果 |
|---|---|
| `{ "systemMessage": "..." }` | 顯示訊息給 Claude 看，**指令仍執行** |
| `{ "hookSpecificOutput": { "permissionDecision": "deny" } }` | **強制拒絕**，指令不執行 |
| `{ "hookSpecificOutput": { "permissionDecision": "allow", "updatedInput": {...} } }` | 允許但**修改指令內容**再執行 |
| `{}` 或 exit 0 無輸出 | 靜默通過 |

**注意**：`permissionDecision` 有四個值：`allow` / `deny` / `ask`（重新問使用者）/ `defer`（交給下一個 hook）

### 6.5 在 Skill frontmatter 內定義 Hook

Hook 不只能放在 settings.json——也可以直接寫在 Skill 的 YAML frontmatter，scope 限該 Skill 啟用期間：

```yaml
---
name: secure-ops
description: Operations with security checks
hooks:
  PreToolUse:
    - matcher: "Bash"
      hooks:
        - type: command
          command: "./scripts/security-check.sh"
          once: true   # 每 session 只跑一次
---
```

### 6.6 `if` 欄位：個別 hook 的細粒度過濾

除了 matcher（工具名稱），每個 hook 還可以加 `if` 欄位，用 permission rule pattern 再過濾一次：

```json
{
  "matcher": "Bash",
  "hooks": [
    {
      "type": "command",
      "if": "Bash(rm *)",
      "command": "./check-rm.sh"
    }
  ]
}
```

只有在符合 `Bash(rm *)` pattern 的指令時才跑 `check-rm.sh`，其他 Bash 指令不觸發。

---

## 官方文件參照

- [Extend Claude Code（功能總覽）](https://code.claude.com/docs/en/features-overview.md)
- [Skills（Agent Skills）](https://code.claude.com/docs/en/skills.md)
- [Subagents](https://code.claude.com/docs/en/sub-agents.md)
- [Slash commands](https://code.claude.com/docs/en/commands.md)
- [Hooks（完整規格）](https://code.claude.com/docs/en/hooks)
- [Create plugins](https://code.claude.com/docs/en/plugins.md)
- [Plugins reference（完整規格）](https://code.claude.com/docs/en/plugins-reference.md)

## 更新這份 SKILL 的時機

- Anthropic 新增或改名 surface / 功能時（以官方公告為準）

---

*舊名 `meta-skill-taxonomy` 仍有效（Skill 工具呼叫不受影響），`meta-` 前綴在此系統代表「關於 Claude 擴充生態的 meta 知識」命名慣例。*

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `README.md` — understand the intended outcome.
2. Check the personal LLM wiki for any prior caveat matching the current task.
3. Use the capabilities listed in this SKILL to reach the outcome.
4. Self-review against `README.md`'s goal-form bullets before declaring done.
5. If a new error or caveat surfaces that future runs should avoid, record it via `/wiki-save` to the personal LLM wiki instead of an asset-local file.
6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
7. Deliver only when the goal bullets are satisfied.
