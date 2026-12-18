---
title: 修好靜默失敗的 SessionStart pull，補上長 session 中途的工作樹漂移偵測
date: 2026-08-30
cwd: <CLAUDECODE-ROOT>
topics: [hooks, repo-freshness, multi-session, contract-workflow]
status: raw
---

## §A 關鍵問題

使用者指出「你一直拿舊資料在跟我討論，別的 session 處理好上傳的東西你都沒有在管」。查證屬實：本 session 從 00:25 跑到 12:28（**12 小時**），期間其他 session 於 01:47 / 04:22 / 04:24 推送，本 session 未曾主動 pull，只在每次 commit 前由 `workflow-backup-git.ps1` 被動觸發 `pull --rebase`。

追根究柢發現**機制早就存在，但它是設計成靜默的**。

相關頁：[[Backup System]]、[[Permission Lifecycle]]、[[Home Infrastructure]]

## §B 結論・決策・解法

**本次三個 commit**

| commit | 內容 |
|---|---|
| `c54f611` | `plans/repo-freshness-hooks` Contract（執行前單獨提交） |
| `4d428b8` | repo-freshness 兩支 hook 上線 ＋ Evidence 段 ＋ hook repo 備份 |
| `9f38b4f` | 魚缸實體提醒收進專案 |

**根因：`hooks/llm-wiki-pull/hook-session-start.ps1` 的四個缺陷**

```powershell
Start-Job -ScriptBlock {
    git -C "...workflow-backup" pull --ff-only --quiet 2>&1 | Out-Null
} | Out-Null
exit 0
```

1. `--ff-only` — 本地與遠端分岔時直接失敗，而分岔正是最需要拉取的情境
2. `Start-Job` 背景執行、script 立即 exit — 不保證在讀檔前完成，**設計上即為 race**
3. `2>&1 | Out-Null` ＋ `exit 0` — 成功與失敗完全無法區分
4. 只在 SessionStart 觸發 — 12 小時的 session 只有第 0 小時受保護

**修法：`hooks/repo-freshness/` 兩支 hook**

- `hook-session-start.ps1`（SessionStart，timeout 20，改為**同步**）：已同步→靜默；落後→回報拉入筆數與變動檔案；分岔→WARNING「你手上的檔案可能是過期的」並指向 `-Action pull`
- `hook-userpromptsubmit-drift.ps1`（UserPromptSubmit，timeout 5）：補上中途覆蓋

**刻意保留 `--ff-only`，不改成 `--rebase --autostash`**——這是本次最重要的設計取捨。工作樹由多個並行 session 共用，session 開場自動 rebase 可能在其他 session 執行中留下衝突狀態。**hook 的職責改為只偵測與回報，修分岔交給 `workflow-backup-git.ps1`**（它有 `--autostash`）。

**Contract 執行結果**：`plans/repo-freshness-hooks/` O1–O4 全部 GREEN。O1 audit 枚舉 3 個 hook 目錄 / 6 筆註冊，7 個 finding（6 fix、1 out-of-scope）。驗證方式為 dogfood——建拋棄式 bare remote ＋ 兩個 clone，製造已同步／落後／分岔三種情境跑實際 hook script，證據在 `plans/repo-freshness-hooks/evidence/`。

**清理決策（2026-08-30）**：四項 leftover 逐一查證封存價值後，**一項都不需要封存**——38 個 flag 全是 5 bytes 空檔；`todo-staging.md` md5 與已提交的 `TODO.md` 相同；`llm-wiki-pull/` md5 與 repo `_retired/` 備份相同；`freshness-test/` 是測試產物且 harness 已存進 evidence。本地全部刪除，**僅保留當日那一個 flag**（hook 用 `analysis-reminded-$TODAY.flag` 判斷「今天提醒過了」，刪掉會導致重複提醒）。

## §C 長期事實

**`hooks/repo-freshness/` 的組成**

| 檔案 | 註冊事件 | timeout |
|---|---|---|
| `hook-session-start.ps1` | SessionStart | 20 |
| `hook-userpromptsubmit-drift.ps1` | UserPromptSubmit | 5 |
| `state/head-<session-id>.txt` | — | 每個 session 各一檔，互不干擾 |

- 漂移偵測**純本地**：`rev-parse` / `rev-list` / `diff`，零網路——同機多 session 共用一個工作樹，peer 的 commit 直接讓本地 HEAD 前進，不需要 fetch
- 兩支都吃 `$env:REPO_FRESHNESS_REPO` 覆寫 repo 路徑。**這不是多餘設計**：共用工作樹上根本無法製造「落後」與「分岔」情境，沒有這個覆寫就無法驗證
- 兩支都必須存成 **UTF-8 with BOM**（PS 5.1 CP950 環境），與 `auto-load-qa-mode` 同一約束
- 注入 context 的格式：`hookSpecificOutput` JSON ＋ `[Console]::Out.Write`，見 `auto-load-qa-mode/hook-session-start.ps1`

**hook 的 repo 備份落點（本次確立）**：`work-script/hooks/<name>/`，退役者進 `work-script/hooks/_retired/<name>-<YYYY-MM-DD>/`。稽核前三支 live hook 只有 `permission-lifecycle` 有備份（在 `skills/permission-lifecycle/`），`auto-load-qa-mode` 與 `llm-wiki-pull` **從未進過 repo**，刪除即永久消失，已一併補齊。

**CONTRACT 流程的實作經驗**：Enforcement 規則 1 要求 `## Contract` commit 早於任何觸及 `targets` 的 commit ⇒ **Contract 必須自己單獨一個 commit**（本次為 `c54f611`），不能跟實作一起提交。

**落點原則（2026-08-30 使用者裁示）**：魚缸的實體世界動作收在 `project/longterm/fishtank/runtime/RESUME.md` §5（R1–R4），**不進全域 `TODO.md`**；全域／跨專案維護待辦才進 `TODO.md`。

## §D 踩雷

**1. 漂移 hook 把「自己的 commit」報成「其他 session 推進」**

觸發條件：hook 上線後、同一個 session 內自己跑了 commit，下一次發話。
現象：2026-08-30 12:28 首次真實觸發即誤報——訊息說「工作樹已被**其他 session** 推進 1 筆（`4d428b8` → `9f38b4f`）」，但 `9f38b4f` 正是本 session 自己剛提交的。偵測正確（HEAD 確實動了），**歸因錯誤**。
**副作用是誤報而非漏報**，屬安全方向的失效，但會累積成雜訊而被忽略——這正是原本那支 hook 之所以沒人發現壞掉的同一種病。

> **⚠ 更正（2026-08-30 稍晚）**：本節原本記的修法方向是「讓 `workflow-backup-git.ps1` commit 後更新 `state/head-<session-id>.txt`」。**那個方案是錯的，已被否決，不要照做。** 兩個致命缺陷：
>
> 1. **把 state 蓋成 rebase 後的 HEAD 會吞掉 peer commit。** 該 script 的流程含 `pull --rebase`，會一併拉進其他 session 的 commit；蓋掉 state 等於連那些真正該通報的 commit 一起消音 → **漏報**，失效方向從安全翻到危險。
> 2. **改記「自己的 commit SHA」也不行。** 在共用工作樹上，`pull --rebase` 重播的是**所有本地未推的 commit**，包含**別的 session 尚未推成功的**。所以 **peer 的 rebase 會改寫我的 SHA**，記在任何 commit 物件之外的 SHA 都可能被「不是你的 session」作廢。實測重現。
>
> **實際採用的修法**：歸屬寫進 **commit message trailer** `X-Claude-Session: <id>`——rebase 會改 SHA 但**保證保留 message**。hook 端用 `git log --invert-grep --grep='^X-Claude-Session: <id>$'` 扣除自己的 commit。詳見 `plans/repo-freshness-attribution/`。
>
> 教訓一句話：**SHA 是 git 會改的東西，不能拿會變的東西當識別碼。**

**2. PS 5.1 對 native 指令加 `2>&1` 會讓成功的呼叫看起來失敗**

觸發條件：`& script.ps1 ... 2>&1 | Select-Object -Last 30`，想截斷冗長輸出。
現象：git 的 LF/CRLF warning 走 stderr，被 `2>&1` 包成 `ErrorRecord` → `NativeCommandError` → 整個呼叫中斷。`git add` 已完成、commit 未執行，處於半完成狀態。
修法：**不要重導向 native 指令的 stderr**，改用 `| Select-String -Pattern ...` 過濾 stdout。這條早已寫在 `work-script/scripts/workflow-backup-git/README.md` §備註，是**我沒讀就下手**。

**3. permission-lifecycle hook 會對「順帶出現的字元」誤判（同日兩次）**

觸發條件：Bash／PowerShell 指令字串裡出現破壞性 pattern 的字面，但那不是要執行的指令。
現象：(a) commit 訊息裡描述 deny 清單時打出強制推送指令的字面 → BLOCKED；(b) PowerShell 裡的數學式 `))/1KB,1` 被當成 `Remove-Item` 的路徑參數 → 「system path is blocked」。
修法：改寫措辭或拆開運算式避開字面。**兩次都是誤判但 hook 行為正確**——它掃的是指令字串，本來就分不出那是要執行的指令還是順帶出現的字元。不要為了這種誤判去放寬 pattern。

**4. 專案內同一件事有兩處記載 → 必然分岔**

觸發條件：`INDEX.md` §現在的重點 與 `RESUME.md` 各記了一次「2尺缸溢流濾網需改造」。
現象：該項於 2026-08-30 取消，RESUME 更新了、INDEX 沒有。新 session 讀 INDEX（依 `INDEX.md` §讀取順序，那是第一份要讀的）會拿到已作廢的資訊。
修法：交叉引用而非複製。本次改寫 RESUME §5 時，R1／R2 只放一行摘要＋期限，詳情指向同頁第 6、7 項，不重貼內容。
