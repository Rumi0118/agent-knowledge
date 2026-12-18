---
title: 固化 script 被 SKILL 繞過——教裸 git 指令的 asset 稽核
date: 2026-08-30
cwd: <CLAUDECODE-ROOT>
topics: [asset-governance, git-workflow, workflow-backup, skill-drift]
status: raw
---

## §A 關鍵問題

跑 `/wiki-save` 時照 SKILL Step 4 逐條下裸 git 指令，`pull --rebase` 因其他並行 session 的 dirty working tree 而無法執行，`push nas` 又繞過了 `.push-owner` 鎖協議。追根究柢發現：**這些問題早就被固化 script 解掉了，是 SKILL 自己教 Claude 繞過它。** 遂稽核所有含裸 git 指令的 asset。

相關頁：[[Backup System]]、[[Memory and Skill System]]、[[Wiki Save Skill]]、[[Todo Management System]]

## §B 結論・決策・解法

**Commit `3d01836`**（8 files changed, 109 insertions, 22 deletions），origin + NAS 雙遠端已同步。

**稽核 8 個含 `git push` / `git pull` 字樣的 asset，真問題只有 2 個**：

| Asset | 判定 | 處置 |
|---|---|---|
| `skills/wiki-save/SKILL.md` | 真問題 | Step 4 改呼叫 script；新增 `KNOWLEDGE.md`；CHANGELOG v1.1.0 |
| `skills/todo-management/{SKILL,KNOWLEDGE}.md` | 同病不同 repo | 加 `--autostash`＋精準路徑 staging；換掉手動 stash 解法 |
| `skills/claude-backup/SKILL.md` | 誤讀風險 | 「Full flow, illustrated」code block 加防呆標註 |
| `skills/permission-lifecycle/` ×2 | **誤報** | 那是強制推送類指令的 deny 清單，不是操作教學 |
| `skills/game-log-bridge/README.md` | **誤報** | 只是提及另一個 asset 的名稱 |
| `skills/todo-google-tasks-sync/README.md` | **誤報** | 一次性 setup 描述 |

**驗證方式（dogfood）**：改完 SKILL 後，用新 Step 4 規定的方式（呼叫 script）提交這批修改本身。script 輸出印出 `Applied autostash. Created autostash: de50f63`，即為修正生效的直接證據——那正是裸指令做不到的事。script 另外還做了兩件手動流程會漏掉的事：依 `.push-owner` 協議取鎖／釋鎖，以及 push 後更新 NAS worktree。

**`workflow-backup-git.ps1` v2.0.5**：`Co-Authored-By` fallback 由硬寫的模型名改為 model-agnostic 的 `Claude`。script 無從得知呼叫它的是哪個模型，硬寫必然靜默過期（原本釘在一個早已不是呼叫者的模型名）。呼叫端要精確模型名就自己在 `-MessageFile` 帶 trailer——script 只在訊息缺 `Co-Authored-By:` 時才補。

## §C 長期事實

**`workflow-backup` repo 的唯一合法 git 通道**是 `<WORK-SCRIPT>\scripts\workflow-backup-git\workflow-backup-git.ps1`。任何 SKILL 裡出現指向本 repo 的裸 `git push` / `git pull` 就是 bug。

script 已內建、手寫時容易漏掉的四件事：

1. `-Files` 精準 staging（未指定 `-Files`／`-AllFiles` 會直接 halt，不會誤打包其他 session 的半成品）
2. `pull --rebase --autostash`
3. `.push-owner` 鎖：讀鎖 → 取鎖 → fetch → push → `finally` 釋鎖
4. push 後更新 NAS worktree

**兩個 junction（改一份即生效，不存在「本機版 vs 備份副本」分岔）**：

| 路徑 | Target |
|---|---|
| `<WORK-SCRIPT>` | `<LEGACY-BACKUP-REPO>\work-script` |
| `<USER-HOME>\.claude\skills` | `<LEGACY-BACKUP-REPO>\skills` |

以 `Get-Item <path> -Force` 的 `LinkType` 確認（2026-08-30 實測皆為 `Junction`）。

**script 版本沿革的兩個關鍵點**：`v2.0.4`（2026-08-03）為了並行 session 的 unstaged 改動加上 `--autostash`；`v2.0.3` 起 `-SessionId` 自動從 `$env:CLAUDE_CODE_SESSION_ID` 讀，呼叫時不必手動帶。

## §D 踩雷

**1. 固化 script 存在，但 SKILL 文字仍教裸指令 → 修好的東西被寫回去**

觸發條件：SKILL 作者直接把當時手邊可用的 git 指令抄進 SOP，沒去查是否已有固化路徑。
現象：`workflow-backup-git.ps1` 於 **2026-08-03（v2.0.4）** 為了「多個並行 session 累積 unstaged 改動時 `pull --rebase` 會直接失敗」而加上 `--autostash`；`wiki-save` v1.0.0 卻在 **19 天後的 2026-08-22** 寫成，重新引入了沒有 autostash 的裸 `pull --rebase`。同一個病因、同一份 repo，被修好又被寫回去。
修法：**固化的效力取決於所有入口都指向它。** 新增或修改任何 SKILL 的操作步驟前，先查該領域是否已有固化 script；有就呼叫它，不要重抄指令。該 script 的 README 甚至早就記載了同類前例——`pull` action 的由來是「沒有固化 pull 路徑前 Claude 曾誤用裸 `git pull`」。這是第二次從另一道門重演。

**2. 手動 stash 三步驟 vs `--autostash`：不是等價的兩種寫法**

觸發條件：`pull --rebase` 遇到 dirty working tree 中止，改用 `git stash push -u` → `pull --rebase` → `git stash pop` 繞過。
現象：看似等價，但**三個步驟之間若中斷**（連線斷、session 結束、中途報錯），變更會靜默卡在 stash 裡，沒有任何提示。`todo-management/KNOWLEDGE.md` 原本記的就是這套手動解法。
修法：一律用 `--autostash`，stash/pop 由 git 在同一個操作內收尾。
**不要混淆兩件事**：`--autostash` 解決的是「dirty tree 擋住 rebase 啟動」，不是「內容衝突」。真的有內容衝突時，`--autostash` 一樣會停下來要人處理。

**3. permission-lifecycle hook 會對「文件內容」誤判**

觸發條件：commit 訊息（或任何 Bash 指令字串）裡**描述**破壞性指令，例如在說明 deny 清單時打出強制推送指令的字面。
現象：`PreToolUse` hook 掃指令字串命中破壞性 pattern，整個 Bash 呼叫被 BLOCKED。hook 會先剝除引號內容再比對，但 heredoc 內容不在剝除範圍。
修法：改寫措辭避開字面（例如寫「強制推送類指令」而非指令本身）。**這是誤判但 hook 行為正確**——它掃的是指令字串，本來就分不出那是要執行的指令還是要寫入的文字。不要為了這種誤判去放寬 pattern。

**4. 多 session 共用 working tree：別人的 push 會連帶推走你的 commit**

觸發條件：`workflow-backup` 同時有多個 Claude Code session 各自 commit 到 main。
現象：commit 4 筆後預期 `ahead 4`，實際 `ahead 2`——另一個 session 期間跑了 push，把先前兩筆一併推上 GitHub。
修法：不要用「我沒 push 過」推論「我的 commit 還在本地」。要確認就跑 `git log --oneline origin/main..main`。非破壞性，但會讓「未 push」的假設失準。

## §E 待辦（給下次）

兩則 `TODO.md` 項目因本次變更而失準，**尚未修改**（TODO.md 依規範須走 `todo-management` SKILL）：

1. **「wiki-save SKILL Step 4 缺 NAS push 驗證步驟」** —— 該項開的藥方是「在 Step 4 的 push 後加 `git ls-remote nas main` 交叉驗證」，但 Step 4 已無裸指令，照做等於把裸指令請回來。底層問題（NAS push 假陽性 `Everything up-to-date`）可能已被 script 的 push 前 `fetch nas` 解決，**但未實測驗證**。需改寫，不是打勾結案。
2. **「todo-manager 與 workflow-backup-git 本機版與備份副本功能性分岔」** —— 就 `workflow-backup-git` 而言已確認過期（junction，同一份檔案，不可能分岔）。同項目裡的 `todo-manager` 部分未查證，可能仍成立。
