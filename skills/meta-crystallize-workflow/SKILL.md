---
name: meta-crystallize-workflow
description: 把重複性工作流程「固化」成互動式 script 的方法論——分辨哪些動作該寫死交給 script、哪些留給 Claude 判斷；設計 script-Claude 互動介面；避開自動化的常見陷阱。當一個流程反覆做、每次都跳一堆 allow dialog、或 Claude 的自由發揮造成 domain drift 時使用。
version: v1.0.0
---

## Loading

When this asset is loaded, before doing any work:

1. Read `README.md` to confirm what "done" looks like.
2. If the current task conflicts with README, stop and clarify with the user before proceeding.

This block runs at load time — it is the self-check that binds every session to README before any action is taken.

---

# meta-crystallize-workflow

## 何時使用

滿足以下**任一**條件的工作流程，考慮走固化（crystallize）路線：

- 這個流程每次要做的動作序列**幾乎完全一樣**（例如 commit 前必做的 pull → status → add → commit → push）
- Claude 每次跑同樣的動作但**用不同寫法**，造成 permission dialog 一直跳（例如新 SKILL 建立時 `Write(skills/A/SKILL.md)`、`Write(skills/B/SKILL.md)`、`Write(skills/C/SKILL.md)` 每次都跳）
- Claude 過去在這個流程上**自由發揮過**，結果偏離預期或漏做步驟
- 這個流程涉及**多個工具、多個檔案的一致變動**（結構性動作），漏一步就會出問題

## 核心概念：兩層分界

**任何工作流程都可以拆成兩層：**

| 層級 | 特徵 | 交給誰 |
|------|------|--------|
| **固化層** | 動作序列固定、規則明確、每次結果應該相同、跳脫會出問題 | Script 硬編碼 |
| **判斷層** | 需要 domain 知識、有 context 依賴、有 trade-off、內容變動大 | Claude 自由思考 |

**關鍵原則：不消滅 Claude 的思考**——Claude 的判斷力是價值，只是把「不需要判斷的重複動作」搬出去。目標是讓 Claude 專注在需要判斷的地方，機械動作不再吃 token 也不再漂移。

## 判斷分界的四個問句

面對一個工作流程步驟，逐條問：

1. **「這步驟每次要做的事情完全一樣嗎？」** → Yes 就是固化候選
2. **「這步驟內容跟情境有關嗎？」** → Yes 就留給 Claude
3. **「Claude 過去跳脫這步驟造成過問題嗎？」** → Yes 就固化
4. **「這步驟是否需要協商/判斷/選擇？」** → Yes 就留給 Claude

**判斷邊界的具體例子**：

| 動作 | 固化 or 判斷 | 理由 |
|------|-------------|------|
| `git add -A` 前先跑 `git status` | 固化 | 序列每次一樣 |
| Commit message 內容 | 判斷 | 每次不同、需 domain 語意 |
| `git commit -m "..."` 這個 shell 呼叫 | 固化 | 給定 message 後動作固定 |
| 要不要 push 到 NAS remote | 判斷 | 有可能不用（例如小改動） |
| Push 前 acquire `.push-owner` lock | 固化 | 協議規定的機械步驟 |
| 這次改動要不要在 `TODO.md` 通知對面 | 判斷 | 需判斷結構性影響 |

## Script-Claude 互動模型

**Script 是主導者**（stateful，記得跑到哪一步、有 checklist），**Claude 是執行者**（提供 domain data、承接 script 指定的 side-effect）。

### 標準互動循環

```
Script prompt: [說明現在要做什麼、缺什麼 input]
    ↓
Claude 提供 input（純資料，不主動決策）
    ↓
Script 執行動作、驗證結果
    ↓
Script 回報：[本步驟結果、下一步是什麼]
    ↓
（循環直到流程結束）
```

### 互動介面實作選項

| 選項 | 用法 | 適合場景 |
|------|------|---------|
| **命令列參數** | 一次帶完所有必要 input | Claude 有辦法一次提供所有資料 |
| **JSON stdin** | Script 讀 stdin JSON | 結構化短 input、無 CJK |
| **暫存檔中介 (`-BodyFile`)** | Claude 用 Write 工具寫暫存檔、script 讀 | 長 body 或含 CJK 字元（避開 stdin 編碼陷阱） |

**建議**：命令列參數帶動作類型 + 短欄位；長內容或含 CJK 用 `-BodyFile` 暫存檔中介；純短英文 stdin JSON 也可以。避免多輪 STDIN 對話（Claude 端不好處理互動）。

## Script 的邊界

Script 是死板的執行者，**不做 domain 判斷**：

- Script 不決定「這是 fix 還是 feat」（Claude 提供 commit type）
- Script 不決定「這次要不要通知對面」（Claude 判斷後告訴 script 是/否）
- Script 不猜檔案名（Claude 提供）
- Script 遇到未預期狀況**不嘗試恢復**（直接 halt 回報，讓 Claude 判斷）

Script 可以做：
- 驗證輸入格式（例：檔名符不符合 kebab-case）
- 執行已知安全的機械動作（`git add specific-file`, `Write-Content`）
- 檢查前提（目錄存在？前一步結果 OK？）
- 明確回報狀態（現在在 step X、下一步 Y）

## Self-documenting halt 訊息

**Script 每次 halt 時，訊息必須包含 Claude 能直接照做的重試指示**——不能只講「錯了」或「缺 X」，要具體到「Fix: ... Example: ...」。這樣 Claude 不用去查外部文件就能修正，也不用使用者介入解釋。

### 三段式 halt 訊息結構

```
[問題]. [修法]. Example: [具體重試指令]
```

**Ex 1 - 缺參數**：
```
"-Name required. Example: [full command]"
```

**Ex 2 - 型別不合**：
```
"Type mismatch: declared -Type subagent but 'x' exists as type 'skill' at [path]. Fix: rerun with -Type skill. Example: [full command]"
```

**Ex 3 - 選項多**：
```
"Subagents don't have CHANGELOG.md by convention. Choose fallback with -Fallback:
    -Fallback process-log        : append to workflow-backup\process-logs\ops\log.md (recommended)
    -Fallback adjacent-changelog : create CHANGELOG.md next to the .md
    -Fallback none               : skip changelog tracking
    Rerun with -Fallback. Example: [full command] -Fallback process-log"
```

### Why

Script 沒辦法真正跟 Claude 互動（不是 REPL），但**halt 訊息就是 script 對 Claude 講話的介面**。訊息夠好 = Claude 一看就能重試 = 幾乎等同互動；訊息不夠好 = 使用者介入 = script 就沒發揮價值。

## 內容規範也是固化候選（不只是操作）

除了「動作序列」（例如 pull → add → commit → push），**內容層的規範**也適合固化——只要規範是「跨場景通用、可機械檢查」的性質。這樣 Claude 每次建/改內容時不用記所有 checklist，script 會自動驗證。

### 常見的可固化「內容規範」

| 規範類型 | 例 | 檢查方式 |
|---------|-----|---------|
| **命名一致性** | Frontmatter `name:` == 資料夾名 == 檔名 | build 之後 assert 三者相等 |
| **長度界線** | Description 20-300 chars | length check |
| **語法安全** | Frontmatter 描述不含 YAML 敏感字元 | regex 檢查 |
| **敏感內容** | 共用 repo 內 SKILL 不含公司名/IP/密碼 | 關鍵字/pattern 掃描，僅 `shared scope` 檢查 |
| **重複命名** | 同 scope 已存在同名不能新建 | Test-Path |
| **跨 scope 意識** | 同名存在別 scope 應該有意識 | 檢查另一 scope 是否也有 |
| **CHANGELOG 格式** | Non-trivial 條目建議 Why/Changed/Verified 三段 | 長度短或缺關鍵字時 hint 標準格式 |

### 三個檢查層級（halt vs warn vs silent）

- **Halt（fatal）**：內容規則被違反會**產生錯誤產物**（例如 name mismatch 會導致 Skill tool 認不到）→ script 直接停下
- **Warn（advisory）**：內容**看起來可疑**但 script 無法判斷是否真的有問題（例如 shared repo 內含公司名——可能合法可能誤洩）→ script 用結構化訊息把「機械檢查結果」丟給 Claude 判斷、繼續執行
- **Silent（不管）**：判斷層（例如「這 SKILL 該歸哪個 domain」）→ 完全不 script 化

### Warn 訊息的固定結構（強制）

Script 做**機械模式匹配就止步**，不代替 Claude 判斷。Warn 訊息**必須**用下列兩段結構：

```
  [FINDING] <script 機械檢查到的客觀事實>

  [JUDGMENT NEEDED] Claude must decide:
    - Q1（合法情境的具體例子）-> proceed
    - Q2（非法情境的具體例子）-> cancel, options:
        a) <具體修正動作 A>
        b) <具體修正動作 B>
        c) ...

  Continuing execution. Rerun with corrections if judgment says cancel.
```

**設計原則**：
- **禁止軟性語言**：不要 "consider"、"might"、"perhaps"、"you may want to"——直接 `[FINDING]` + `[JUDGMENT NEEDED]`
- **列具體分支**：不是「判斷是否 X」，是「若 A → 動作 X；若 B → 動作 Y」——Claude 有明確思考骨架
- **附合法/非法情境例子**：Script 對每個模式**預先寫好**「什麼情況這是合法的、什麼情況是誤洩」的例子，讓 Claude 判斷有參考點
- **結尾明講「continuing」**：Claude 讀到後知道 script 不會等，需要判斷結果就取消 rerun

**Why 這個結構**：

Script 不能真的跟 Claude 互動（不是 REPL），warn 訊息就是 script 對 Claude 的介面。**軟性語氣的訊息 Claude 會滑過去**、以為是普通提醒；`[FINDING]` + `[JUDGMENT NEEDED]` 結構**強制 Claude 進入判斷模式**——script 不是在提醒 Claude，是在**指定 Claude 思考的問題**。這是「script 做機械層、Claude 做判斷層」的介面明確化，兩層真正解耦。

**未來新加的 warn 一律套此結構**，不管是內容規範、跨 scope duplicate、還是任何其他 script 無法自行判斷的情境。

## Post-action 判斷提醒（強制輸出）

Script 完成主要動作（尤其會有 side effect 如 commit/push、建立/修改檔案）後，**強制輸出「Claude 必須逐條判斷」的後續提醒清單**。

**為什麼強制**：Claude 完成某個動作後容易「感覺結束了」跳到別的事，忘了後續判斷（例如：改了跨機共用內容但沒發 🔴 通知對面、rename 後沒 grep 更新引用、段落完成但沒記 process log）。Script 印出來、Claude 必須看到才能繼續。

**結構**：

```
==========================================
  [POST-ACTION JUDGMENT REMINDERS]
  Script cannot judge these — Claude must:
==========================================

  1. <判斷項目 1>
     <判斷用問句>
     - YES -> <具體動作>
     - NO  -> proceed

  2. <判斷項目 2>
     ...

  If any judgment says YES, do the follow-up work.
```

**Ex（workflow-backup-git.ps1 post-commit）**：
1. 是否需在 TODO.md 通知對面？
2. 有無 rename/delete 影響引用？
3. 是不是段落完成該記 process log？
4. 有無解決/推進 TODO 項？

跟 [FINDING]/[JUDGMENT NEEDED] warn 結構是同一種模式（script 揭露事實 + 明確要求 Claude 判斷），只是觸發時機不同（warn 在 action 前檢查、post-action reminders 在 action 完成後）。

## 常見陷阱（從實戰教訓）

### 陷阱 1：自動化「可靠執行」不等於「安全執行」

2026-07-18 家用機建過 auto-sync `PostToolUse` hook（每次 Write/Edit 自動 commit+push），實測「commit/push 都會執行」——但沒驗證「執行方式是否安全」。事後發現 4 個 gap：`git add -A` 打包了別的 session 半成品、GitHub push 沒走 lock、碎片 commit、悄悄繞過通知協議。

**教訓**：script 要固化的是**動作**，不是**判斷**。「這件事要不要做/範圍多大/要不要通知對面」永遠是判斷層。

### 陷阱 2：Script 把「Claude 該判斷的」硬包進去

若 script 內含「如果 X 則 Y、否則 Z」的決策樹（決策條件不是機械的），這條 script 就違反了固化原則——它其實在做判斷，只是把判斷從 Claude 搬到 script 硬編碼裡，反而更難改。

**判斷 script 有沒有做 domain 判斷的問法**：把 script 讀給不懂這件事的人聽，他能不能照文字執行？如果需要「這裡要看情境」的解釋才行，那就是 script 越界了。

### 陷阱 3：Script 想涵蓋全部 edge case

Script 遇到未預期狀況時的正確反應是 **halt + 回報**，不是「嘗試修復」或「用預設值繼續」。修復是 Claude 該做的判斷。

**具體做法**：script 每個關鍵動作後 assert 結果，assert 失敗直接 `throw` + 明確錯誤訊息，讓 Claude 看到後判斷下一步。

### 陷阱 4：PowerShell 腳本編碼問題（Windows）

PowerShell `.ps1` 腳本內含**中文字元**時，用 `powershell -File script.ps1` 執行會有編碼解析失敗（`powershell -Command` 也可能中招）。

**避開方式**：script 內部訊息一律用純英文；如果要輸出給 Claude 看的訊息含中文，用 `chcp 65001` 或直接輸出到檔案讓 Claude Read。

### 陷阱 5：Script 版本管理（2026-07-19 更新政策）

**Script 副本要進 workflow-backup 供跨機參考**——位於 `workflow-backup/work-script/<name>/`（見該資料夾的 README）。之前的政策是「不進 repo」，改成「進 repo 當參考副本」的原因：另一台機器讀到 memory / SKILL 講述某個 script 存在，若沒實際看到原始碼會不知道實裝細節、無法對等建置。附上 script 讓對方能理解 + copy 過去改路徑用。

**規則**：
- Script 本體副本**必須**進 `workflow-backup/work-script/<name>/`
- 執行仍以每台機器的 `<WORK-SCRIPT>\<name>\` 為準
- 每次 script 有實質改動，執行機負責同步這份副本
- 兩機可有 machine-specific 分歧（例如額外 log 位置），實際運行以本機為準

**這條政策取代**「script 不進 workflow-backup」的舊規則。

### 陷阱 6：STDIN JSON 含 CJK 字元透過 bash echo 傳給 PowerShell 會壞掉

用 `echo '{"body":"..."}' | powershell -File script.ps1` 傳 STDIN JSON 時，若 JSON body 含 CJK 中文字元，bash echo 到 PowerShell STDIN 之間編碼轉換失敗、JSON parse 出來變亂碼。

**發現時機**：2026-07-19 skill-manager.ps1 用自己的 add-changelog 加中文 entry，寫進 CHANGELOG.md 之後全是亂碼。

**解法（已實裝）**：script 加 `-BodyFile <path>` 參數，Claude 用 Write 工具把 body 內容寫到指定暫存路徑（例如 `_staging/body.md`），script 從檔案讀取（避開 stdin pipe 編碼）。auto-allow 加一條允許寫該暫存目錄。**當前 skill-manager.ps1 已支援**，長 body 或含 CJK 內容一律走 `-BodyFile`。

### 陷阱 7：PowerShell 5.1 實裝地雷合集

寫 crystallized script 時常踩的 PowerShell 5.1 特有問題：

**(a) `$Args` 跟自動變數衝突**：`param([string[]]$Args)` 定義完，`& git @Args` 不會 splat——因為 `$Args` 是 PowerShell 保留的自動變數。**Fix**：換名字，用 `$GitArgs`、`$CmdArgs` 之類。

**(b) `2>&1` on native cmd 假錯誤**：native exe 用 `2>&1` 會把 stderr 每行包成 `ErrorRecord` (NativeCommandError)，`$?` 變 false 即使 exit code 為 0（git 印 CRLF warning 到 stderr 就中招）。**Fix**：native exe 不要用 `2>&1`，讓 stderr 自然輸出，只檢查 `$LASTEXITCODE`。

**(c) 遺留 `.git/index.lock`**：script 失敗途中留下 lock 檔，下次執行就 halt。**Fix**：script 加入 pre-flight 檢查 + 自動清（如果過期）；否則使用者手動 `rm`。

**(d) 尾端 `$` + surrogate-pair emoji + capturing group = 0 匹配**：`"(?m)^## ($EMOJI_RED|$EMOJI_YELLOW) [^\r\n]+$"` 這種 pattern 在 PS 5.1 `[regex]::Matches` 對 UTF-16 surrogate pair emoji（🔴 / 🟡）+ 尾端 `$` 錨定會產生 0 matches。**Fix**：移除尾端 `$`，用 `[^\r\n]+` 作行末代理。發現時機：work-sync list-open 撈不到 START_HERE.md 訊息（2026-07-19）。

**(e) `$var:` 被誤解為 PowerShell drive prefix**：`"...$Scope: $file..."` 這種字串中變數後接 `:` 會噴 `InvalidVariableReferenceWithDrive`。**Fix**：改用 `${Scope}:` 明確界定變數名。

**(f) `.ps1` 檔含 CJK 字元 → 需 UTF-8 BOM 才能被 `-File` 正確解析**：script 內部訊息一律純英文（見 § 陷阱 4），但如果 script 需要 pattern match 或輸出含 CJK（例如 mailbox script 產生的中文表頭）、又想維持 `powershell -File script.ps1` 直接執行，**存檔要用 UTF-8 with BOM**（不是 without BOM）。**Fix 方式**：Write 完 script 後跑 `[System.IO.File]::WriteAllText($path, $content, [System.Text.UTF8Encoding]::new($true))` 補 BOM。

**(g) `[regex]::Escape` 對 surrogate pair 有必要**：alternation 中的 emoji 不 escape 會導致 `($red|$yellow)` 匹配異常。統一 `[regex]::Escape(<emoji>)` 存成常數再用。

### 陷阱 8：多重寫入同一檔案的 read-modify-write 順序陷阱

Script 有多個「寫」步驟時，若前面步驟捕捉了 `$content`、後面 write 用這個 `$content` 建 payload → 中間如果有其他修改（含呼叫 helper function 讀寫檔）→ **後面的寫會覆蓋中間修改**。

**發現時機**：work-sync `Do-Archive` local scope 順序錯亂：`Write $updatedSource` → `Update-IndexTable` (read → 移 row → write) → `local 分支用 stale $updatedSource 建 finalContent 寫回` → 最後這個寫覆蓋了 Update-IndexTable 的成果。symptom 是 index row 沒被移掉。

**Fix**：
- 一律 **write-then-modify-in-place**：先把 archive 相關的操作寫完，最後才 call read-modify-write 的 helper（那個 helper 讀的是「現行檔案的最終版本」，不是 stale 的 in-memory content）
- 或者：讓 script 只做**一次 write**，把所有 modification 建構在單一 `$finalContent` 裡

**規則**：script 每次 `Write-*` 之後，後續**不再引用**寫之前捕捉的 in-memory content——要用就重新讀。

### 陷阱 9：markdown 解析 pattern 要區分 boundary H2 vs body-internal H2

如果 crystallized script 要**解析或掃描 markdown 訊息 section**（例如 mailbox 型），naive 的 `## ` 邊界 pattern 會被**訊息 body 內合法的 `##` 副標題**截斷。

**發現時機**：work-sync `check-protocol` 用 `(?ms)^(## $EMOJI ...\r?\n.*?)(?=^## |\z)` 找 message section 檢查是否含 `**需要對方做什麼**`——但真實訊息 body 也用 `##` 做內部 markdown 副標題，`.*?` 非貪婪匹配在第一個 body-internal `##` 就停下、body 尾端的 `**需要對方做什麼**` 沒被 include 到 section 裡，false-positive 說「MISSING」。

**Fix**：end-marker 要**明確識別 boundary H2 的特徵**，不是任何 `##`。例如：
- 「下一個 emoji-date H2」（`^## <emoji> \d{4}-\d{2}-\d{2}`）
- 「已知的非訊息 anchor」（`^## Step ` 之類）
- EOF

```
(?ms)^(## <emoji-pattern> \d{4}-\d{2}-\d{2}[^\r\n]+\r?\n.*?)(?=^## <emoji-pattern> \d{4}-\d{2}-\d{2}|^## Step |\z)
```

**規則**：解析 markdown 之前先想「訊息 body 會不會用 `##`？」→ 會的話 end-marker 不能只是 `##`。

### 陷阱 10：透過 Bash 工具（Git Bash）呼叫含 CJK 主控台輸出的 PowerShell script 會亂碼

Windows PowerShell 5.1（`powershell.exe`）沒有附加真正 console（被 Bash/Git Bash 的管線捕捉重導向）時，預設用系統 ANSI/OEM codepage 編碼 stdout；Git Bash 終端機（MinTTY/MSYS）預期收到 UTF-8 位元組，兩邊編碼認知不一致，CJK 字元的多位元組序列被錯誤拆解顯示，變成亂碼。**不是資料或邏輯 bug**——檔案寫入內容全程正確，純粹是印到主控台這一步的編碼落差。

**發現時機**：2026-07-19，`todo-manager.ps1` 的 `list-open` 透過 Bash 工具呼叫時 9 條項目全部亂碼；改用 PowerShell 工具呼叫同一支 script、同一個 action，輸出完全正常——藉此鎖定是 Bash 呼叫路徑的問題，不是 script 本身邏輯或檔案編碼壞掉。

**Fix**：script 最前面（`$ErrorActionPreference = 'Stop'` 之後）加：
```powershell
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8
```
這樣不管從哪個殼呼叫（PowerShell 工具、Bash 工具、CMD），主控台輸出的 CJK 內容都用 UTF-8 位元組序列，跟 Bash/Git Bash 終端機的預期一致。

**適用範圍**：任何 crystallized script 只要主控台輸出（`Write-Output`/`Write-Host`）含 CJK 內容、且可能被 Bash 工具呼叫，就該加這兩行。這是 PowerShell 5.1 console 編碼機制的通病，不是特定 script 的獨有問題——目前只在 `todo-manager.ps1` 套用過（該 script 已於 2026-07-24 刪除，該功能已退役），其餘既有 script（`skill-manager.ps1`／`workflow-backup-git.ps1`）若之後也在 Bash 呼叫路徑上遇到同樣症狀，直接比照套用即可，不需重新排查根因。

## 結構化模板

一個 crystallized workflow script 的建議結構：

```powershell
param(
    [Parameter(Mandatory)][string]$Action,
    [Parameter(Mandatory)][string]$Name,
    [string]$BodyFile  # for long/CJK content
)

$ErrorActionPreference = 'Stop'

# Prerequisite validation
if (-not (Test-Path $EXPECTED_ROOT)) {
    throw "Prerequisite missing: $EXPECTED_ROOT does not exist"
}

# Input validation with halt-with-example
if ($Name -notmatch '^[a-z][a-z0-9-]*$') {
    throw "Name must be kebab-case. Got: $Name. Example: [full command]"
}

# Fixed action sequence
switch ($Action) {
    'new-skill' {
        # 1. mechanical checks (assert-*)
        # 2. warn-level content checks (structured [FINDING]/[JUDGMENT NEEDED])
        # 3. execute
        # 4. report status + next step
    }
}
```

## 權限設計

**目標**：Claude 只需 1 條 auto-allow 規則就能操作被固化的整個流程；hook 類完全不需要額外 auto-allow（harness 被動觸發，不經過 Claude 的工具呼叫）。

**做法（`scripts/`，Claude 主動呼叫）**：
- Script 存 `<WORK-SCRIPT>\scripts\<project>\<script>.ps1`
- 加規則 `PowerShell(powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\scripts\<project>\<script>.ps1" *)`
- 若 script 需要從檔案讀 body（CJK content），額外加該暫存路徑的 Write/Edit 規則（例：`Write(<WORK-SCRIPT>\scripts\<project>\_staging\*)`）
- Script 本身可以做任何檔案操作（因為 script 是固化過的，內部動作已審核）

**做法（`hooks/`，harness 被動觸發）**：
- Script 存 `<WORK-SCRIPT>\hooks\<project>\<script>.ps1`
- 在 `~/.claude/settings.json` 的 `hooks.SessionStart`／`hooks.Stop`／`hooks.PreToolUse` 區塊填 `command` 指向該 script
- 不需要額外的 PowerShell/Bash auto-allow 規則——hook 不是 Claude 用工具呼叫的，是 harness 在事件發生時自己執行
- 例外：若這支 hook 同時也支援 Claude 手動重跑（例如 `machine-identity-hook` 有時需要 Claude 主動重新確認機器身分），才額外加 auto-allow 規則

（2026-07-21 更新：`work-script/` 依「Claude 主動呼叫」vs「harness 被動觸發」分成 `scripts/`／`hooks/` 兩個子目錄，本機執行路徑跟 workflow-backup 備份副本結構一致，上面的路徑模板已反映新結構。）

## 應用清單（本方法論已套用）

**scripts/**（Claude 主動呼叫的固化工具）

| 應用 | Script 位置 | 涵蓋範圍 |
|------|-------------|---------|
| SKILL / Subagent / Slash command 管理 | `work-script/scripts/skill-manager/` | 建/改/CHANGELOG/部署/刪除、內容規範檢查、staging 檔中介 |
| memory MD 生命週期管理 | `work-script/scripts/memory-manager/` | new-memory/edit-memory/deploy/list、common+home 雙 scope |
| TODO.md 存取流程 | ~~`work-script/scripts/todo-manager/`~~（2026-07-24 刪除） | 該功能已退役（2026-12-18），不在本表範圍 |
| workflow-backup git commit-push | `work-script/scripts/workflow-backup-git/` | commit-push/status/push、post-commit judgment reminders、`.push-owner` NAS lock |

**hooks/**（Claude Code harness 被動觸發，不需要 auto-allow）

| 應用 | Script 位置 | 觸發時機 | 涵蓋範圍 |
|------|-------------|---------|---------|
| auto-allow 規則累積提醒 + 危險指令攔截 + 重複無規則指令偵測 | `work-script/hooks/permission-lifecycle-hook/` | SessionStart + PreToolUse + UserPromptSubmit | 三支 hook 合一，見 § 規則 7（`feedback_auto_allow_management`） |
| ~~workflow-backup 未 commit/push 提醒~~ | `work-script/hooks/workflow-backup-sync-hook/` | SessionStart + Stop | 2026-07-29 刪除：改為完全依賴 Claude 主動判斷後呼叫 `workflow-backup-git.ps1 commit-push`，見 `claude-backup` SKILL.md |

**索引**：另有一份目錄層級的索引 `work-script/README.md`（本機根目錄 + workflow-backup 副本同步內容），列出上述每一項的一行用途說明並連到各自 README。

新應用套用此方法論時記得：(1) 回頭補 § 常見陷阱（用實際踩到的坑迭代方法論）；(2) 同步 script 副本到 `workflow-backup/work-script/scripts|hooks/<name>/`（見陷阱 5）；(3) 補這個應用清單表格 + `work-script/README.md` 兩處索引，不要漏收。

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `README.md` — understand the intended outcome.
2. Check the personal LLM wiki for any prior caveat matching the current task.
3. Use the capabilities listed in this SKILL to reach the outcome.
4. Self-review against `README.md`'s goal-form bullets before declaring done.
5. If a new error or caveat surfaces that future runs should avoid, record it via `/wiki-save` to the personal LLM wiki instead of an asset-local file.
6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
7. Deliver only when the goal bullets are satisfied.
