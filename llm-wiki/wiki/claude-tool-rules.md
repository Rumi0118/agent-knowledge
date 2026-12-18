---
title: Claude Tool Rules
type: summary
tags: [tools, rules, claude, powershell, permissions, memory]
created: 2026-08-20
updated: 2026-08-23T23:00
sources:
  - inbox/feedback_reply_language_chinese.md
  - inbox/feedback_bash_tool_for_scripts.md
  - inbox/feedback_bash_vs_powershell_tool_dollar_vars.md
  - inbox/feedback_permission_path_format_windows.md
  - inbox/feedback_work_script_convention.md
  - inbox/feedback_test_before_delivery.md
  - inbox/feedback_use_memory_manager.md
  - inbox/feedback_use_skill_manager.md
  - inbox/feedback_retired_folder_fallback.md
  - inbox/feedback_feedback_ps1_encoding_utf8bom.md
  - inbox/feedback_work_script_docs_chinese.md
  - inbox/feedback_todo_edit_triggers_backup_push.md
  - inbox/feedback_batch_edits.md
  - inbox/feedback_auto_allow_management.md
  - inbox/feedback_auto_allow_scripts.md
status: active
---

## Thesis

Claude 在這台 Windows 10 家用機上操作的工具選擇、路徑格式、語言、檔案管理等具體規範。

## 語言規則

**Claude 自己的回覆**一律繁體中文，不能整段跳成英文。

**例外**（不在此規則範圍）：
- `.ps1` 內部的英文字串（PowerShell 5.1 中文 ps1 編碼有地雷，刻意留英文）
- 程式碼/變數名/commit message 等技術產物
- 使用者要求引用的英文原文

**work-script 工具文件**（README/USAGE/CHANGELOG）一律繁中。

## 工具選擇規則

| 情境 | 用什麼工具 |
|---|---|
| 呼叫固化 `.ps1` script | **PowerShell 工具** |
| git / ssh / ls 等 POSIX 指令 | **Bash 工具** |
| 指令含 `$env:`/`$_`/backtick 逃逸等 PS 語法 | **PowerShell 工具**（Bash 會提前誤解析） |

**Why**：PowerShell 工具才能命中 `PowerShell(powershell -ExecutionPolicy Bypass -File "<CLAUDECODE-ROOT>\\...")` 格式的 auto-allow 規則；Bash 工具處理 PS 語法時會誤解析 `$` 符號。

## 權限路徑格式（Windows）

`settings.json`/`settings.local.json` 裡 `Read(...)`/`Edit(...)`/`Write(...)` 的**檔案路徑**必須用 Windows 反斜線格式：

```json
"Read(<USER-HOME>\\.claude\\projects\\C--ClaudeCode\\memory\\**)"
```

**不能用** Git Bash 格式（`//c/Users/...` 或 `/c/Users/...`）。

**Why**：Claude Code 在 Windows 原生程式碼層比對路徑，不會做 Git Bash 路徑轉換；`//` 開頭的規則寫入後看起來正常，但永遠不生效，重開 App 也沒用（問題是規則本身，不是快取）。

注意：`Bash(...)`/`PowerShell(...)` 規則比對的是命令字串，路徑格式跟命令本身一致即可，不適用此規則。

## PowerShell 5.1 中文編碼

`.ps1` 檔案若包含中文或 emoji，必須用 **UTF-8 BOM** 編碼儲存，否則 PowerShell 5.1 Big5 環境下 parse 失敗。

**Write tool 寫入 .ps1 一律不含 BOM**，含中文字必用 PowerShell 工具寫入：

```powershell
Set-Content -Path "your_script.ps1" -Value $content -Encoding UTF8
```

或 `Out-File -Encoding utf8`、VS Code「以 BOM 儲存 UTF-8」皆可。**絕對不要**用 Write tool 直接建含中文的 ps1。

**實際踩雷記錄（2026-08-23）**：hook 腳本用 Write tool 寫入，看起來存檔成功，但 PS 5.1 執行時中文字全爛，改用 `Set-Content -Encoding UTF8` 後正常。

## work-script 存放規範

獨立交付物（Script/App/工具）一律放在：`<WORK-SCRIPT>\<ProjectName>\`，每個專案一個子資料夾。

**例外子分類**（固化工具集）：
- Claude 主動呼叫的固化腳本 → `work-script\scripts\<name>\`
- harness 被動觸發的 hook → `work-script\hooks\<name>\`

暫時 scratch/debug 腳本放 session scratchpad，不放 work-script。

## 記憶體管理（memory-manager）

memory MD 的新增/修改/部署**一律走 `asset.ps1 -Action memory-*`**，不直接 Write/Edit 檔案。

```powershell
# 新增
powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\asset\asset.ps1" `
  -Action memory-new -Name "topic-kebab" -Type feedback|workflow|project|reference `
  -Scope common|home -Description "一行描述" -BodyFile "..._staging\body.md"

# 修改 body
  -Action memory-edit -Name "topic-kebab" ...

# 部署（workflow-backup → 本機平鋪）
  -Action memory-deploy [-Scope common|home]
```

**Scope 判斷**：搬到另一台機器還成立？是 → common；否（本機路徑、個人習慣、持股等）→ home。

## 交付前測試

Script/常駐程式/GUI 工具交付前，必須實際啟動驗證。Checklist：
1. 語法驗證通過（ParseInput 或執行無 error）
2. 實際啟動並確認 process 存活（`HasExited = $false`）
3. 至少一個可觀察副作用（log 寫入、tray icon 出現、輸出正確）

「語法沒問題所以應該可以」不算完成。

## CimInstance CommandLine 自我匹配陷阱

在 Claude Code session 裡用 `Get-CimInstance Win32_Process | Where-Object { $_.CommandLine -like '*<script>.ps1*' }` 查特定程序時，查詢結果可能包含**當前 session 自己的 PID**（false positive）。

**原因**：Claude Code 執行 PowerShell 的方式是把整段程式碼作為 `CommandLine` 傳給 powershell.exe，filter 字串本身出現在 `-Command "..."` 參數裡，所以 `-like` 也會匹配自己。

**修法**：補 `$_.ProcessId -ne $PID` 排除當前 process：
```powershell
Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" |
    Where-Object { $_.CommandLine -like '*game-scheduler.ps1*' -and $_.ProcessId -ne $PID }
```

## settings.json 編輯陷阱（Edit tool 縮排比對失敗）

`settings.json` 縮排為 2 spaces。Edit tool 提供的 `old_string` 有細微 whitespace 差異時，比對失敗（match 失敗不產生錯誤，直接無效）。

**修法**：用 PowerShell `ConvertFrom-Json` → 修改物件 → `ConvertTo-Json` 回寫，繞過縮排比對：
```powershell
$s = Get-Content ~/.claude/settings.json -Raw | ConvertFrom-Json
# 修改 $s 物件
$s | ConvertTo-Json -Depth 10 | Set-Content ~/.claude/settings.json -Encoding UTF8
```

## Read-Host -AsSecureString 在部分終端機主機下會失敗

`Read-Host -AsSecureString`（遮罩密碼輸入）依賴傳統`conhost.exe`的console API。在 Windows Terminal／VS Code 內建終端機等非傳統console host環境下，遮罩輸入建立出來的`SecureString`物件內部可能是空的或損毀的——外觀上輸入正常，但後續`ConvertFrom-SecureString`做DPAPI加密時會丟`ConvertFrom-SecureString : 無法處理引數，因為"SecureString"引數的值無效`。**不是使用者輸入錯誤，是終端機主機相容性問題**（2026-09-02於`creditcard-statement-sync`專案的`set-bank-password.ps1`實測踩到）。

**修法**：改用一般`Read-Host`（不加`-AsSecureString`，畫面會顯示輸入字元）取得明碼字串，再用`ConvertTo-SecureString -String $plain -AsPlainText -Force`轉換成SecureString，繞開遮罩輸入這段有問題的路徑，後續DPAPI加密流程不變。代價是密碼輸入當下會顯示在畫面上，不再遮罩——寫互動式密碼輸入腳本時，這是已知的權衡，UI提示文字應該提醒使用者注意旁邊沒人看畫面。

## rm -rf 被擋時的替代方案

`permission-lifecycle` hook 硬擋 `rm -rf`（`[permission-lifecycle] BLOCKED -- rm -rf is destructive`）時，**不要重試同一條被擋的指令**，改用 `mv`/`Move-Item` 移到 `<WORK-SCRIPT>\_retired\<name>-<YYYY-MM-DD>\`（保留原名＋日期後綴避免撞名）。`mv` 不在硬擋範圍。

**第一直覺是改用 `_retired`，不是「請使用者手動跑 rm -rf」**——後者是繞不開真正刪除需求時的次選，不是預設路徑。

**git 的處理**：若該資料夾原本被 workflow-backup 追蹤，`mv` 出去後 git 會把原路徑標記為 `D`，照常 commit/push 即可。但 `_retired` 底下的實體檔案**不需要也不應該進 git**——它是本機 side-channel 保存，不是給另一台機器同步的。

**邊界**：`_retired` 不用額外分類，資料夾名稱含日期本身就是索引；這條只管整個資料夾/多檔案的退役，單檔非遞迴 `rm -f` 本來就不會被擋。`_retired` 是本機暫存性質，不保證永久存在。

## 已知的本機 vs 備份副本分岔（未解決）

2026-07-21 盤點發現兩個工具的本機執行版與 `workflow-backup/work-script/` 參考副本已經**功能性分岔**，不只是文件差異：

| 工具 | 本機 | workflow-backup 副本 |
|---|---|---|
| `todo-manager` | v1.4（單一 GitHub TODO.md，**有** edit action） | v2.0（GitHub+GitLab 雙 repo，**缺** edit action） |
| `workflow-backup-git` | — | 多一個 `pull` action |

**尚未人工核對決定往哪個方向補齊。** 動到這兩支之前先確認在改哪一份。

## 批次操作設定

settings.local.json 改完要**重開 Claude Desktop session** 才生效，改設定不會讓當前 session 立即拿到新規則。

## 多處修改用 Edit 不用 Write

同一檔案要改多處時，用**多次 Edit** 分開處理，每次一個小改動；不要整合成一次 Write。

**Why**：整合成一次 Write 需要額外時間組合內容，使用者無法接受這段等待。多次 Edit 雖然要多次確認，但每次都是即時的，整體體驗更好。

**例外**：section 重排（整塊內容物理搬移）無法用 Edit 完成，這種情況才用 Write。

## 自建產物的 auto-allow

Claude 完全自建的檔案/腳本在**建立當下**就主動加對應 permission 規則，別等使用者反覆按 Allow。`Bash(...)` 與 `PowerShell(...)` 是**分開的 namespace**，會被兩種工具operate 的產物兩條都要加。完整規則與 blanket-allow precedent 見 [[Permission Lifecycle]]。

## Relationships

- [[Claude Workflow Rules]] — 高層工作流程規則
- [[Memory and Skill System]] — memory/skill 管理詳細架構
- [[Permission Lifecycle]] — auto-allow 規則的完整生命週期（新增評估、寫法偏好、wildcard target spec）
- [[Home Infrastructure]] — 這台機器的 settings.local.json auto-allow 設定

## Sources

全部規則來源於 memory 的 feedback_* 類型檔案（2026-07-17 ~ 2026-08-20 各次對話結晶）。
