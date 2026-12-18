---
title: 用 commit trailer 做 session 歸屬，以及「審核者與被審者互相糾錯」的實作
date: 2026-08-30
cwd: <CLAUDECODE-ROOT>
topics: [hooks, repo-freshness, subagent-review, contract-workflow, powershell]
status: raw
---

## §A 關鍵問題

`repo-freshness` drift hook（見 `session-20260830-1228-repo-freshness-hooks.md`）上線當日 3 次真實觸發**全部誤報**：把本 session 自己透過 `workflow-backup-git.ps1` 做的 commit 報成「其他 session 推進」。偵測正確、歸屬錯誤。

使用者要求：**建 subagent 審核我的修法 → 依缺漏修正 → 再審 → 達成共識才執行**，並設停損「來回超過 5 次停下等裁決」。實際 2 回合達成共識。

相關頁：[[Backup System]]、[[Home Infrastructure]]

## §B 結論・決策・解法

**本次 5 個 commit**

| commit | 內容 |
|---|---|
| `aa78140` | `plans/repo-freshness-attribution` Contract（執行前單獨提交） |
| `5eba3cc` | **`contract-amend:`** O2 verification 排除註解行 |
| `10f3d0b` | 實作：trailer 歸屬 ＋ heartbeat ＋ Evidence |
| `30f968a` | 清理誤入的 gitlink |
| （承上）| 前一份 plan `plans/repo-freshness-hooks/` 已結案，依 CONTRACT.md 規則 7 不得回頭修改，故另開新 plan |

**被否決的原方案，以及否決的理由**

原構想是「讓 `workflow-backup-git.ps1` 把自己的 commit SHA 記進 hook 的外部 state 檔」。審核者以實測否決，關鍵是我方**完全沒想到**的一點：

> 共用工作樹上，`pull --rebase` 重播的是**所有本地未推的 commit**，包含**別的 session 尚未推成功的**。

因此 **peer 的 rebase 會改寫我方的 SHA**。我方原本只考慮「自己的 rebase 改自己的 SHA」。且 script 有 **4 條**會動 HEAD 的路徑，原構想只涵蓋 1 條——其中 NAS lock 內的 `pull nas main --rebase` 就在記錄點**之後**執行，同一次執行內即作廢剛寫下的 SHA。

**採用的方案**：歸屬寫進 commit message trailer `X-Claude-Session: <session-id>`。rebase 會改 SHA 但**保證保留 message**。副作用是耦合歸零——script 端只需要它**已經有的** `$SessionId`（NAS lock 在用），不需要任何 hook 路徑或 state 格式知識；沒有該 hook 的機器上那行只是無作用的 trailer。

**本方反過來抓到審核者的一個錯**：他判定「空 sid → grep 比不中 → 全部報成 peer → 安全方向」。實際相反——`--fixed-strings` 是子字串比對，空 sid 的 needle `"X-Claude-Session: "` 會命中**每一筆帶 trailer 的 commit**（含 peer 的），`--invert-grep` 再全部排除 → **peer commit 被靜默吞掉＝漏報**（危險方向）。他實測後承認判斷有誤。修法為顯式分支，不依賴 grep 的行為。

**驗收 6 情境全 PASS**（`plans/repo-freshness-attribution/evidence/acceptance-matrix.md`），載重的兩項為「只有自己的 commit → 靜默」與「空 sid → 全部回報」。

**當日稍晚取得真陽性驗證**：`30f968a -> 13d1281` 期間另一 session 推了 3 筆（152 檔的目錄遷移收尾），hook 以新版措辭正確回報，且**未把本方的 `30f968a` 算進去**。前 3 次誤報、第 4 次真陽性。

## §C 長期事實

**Trailer 格式**：`X-Claude-Session: <完整 session id>`，由 `workflow-backup-git.ps1` 在 `commit-push` 時附加，緊接 `Co-Authored-By` 之後。採全長不截斷——錨定 `$` 後前綴歧義已消失，且全長可直接對到 `~/.claude/projects/C--ClaudeCode/<id>.jsonl` 追查 transcript。

**hook 端的比對指令**（PS 5.1 實測可用）：

    git -C $repo -c core.quotePath=false log "$prev..$cur" --invert-grep --grep="^X-Claude-Session: $rawSid$" --format='%h %s'

- `$rawSid` **不可 sanitize**——sanitize 版（`-replace '[^A-Za-z0-9_-]','_'`）只用於 state 檔名，變數名相近極易誤用
- 單一 guard `if ($rawSid -and $rawSid -match '^[A-Za-z0-9_-]+$')` 同時涵蓋空值／含 regex 元字元／格式異常，全部 fail-open

**subagent 繼承父 session 的 `CLAUDE_CODE_SESSION_ID`**（審核者實測），故 subagent 代跑 `commit-push` 會正確歸屬到父 session。這是未寫在任何地方的隱含依賴，harness 改版即靜默失效（安全方向）。兩邊皆已加註解。

**`contract-amend:` 的首次實際使用**：O2 verification 原寫成對整份 script grep `repo-freshness` 命中須為 0，實作後命中 1 筆——是一句說明 trailer 用途的**註解**。outcome statement 要求的是「不得取得 hook **路徑知識**」，verification 卻去 grep **名稱**，是 mis-specified 的 proxy。修正方向是**讓檢查對應 statement，不是讓程式碼遷就壞檢查**，故限縮到可執行行並補上反向案例（涵蓋範圍反而擴大），以 `contract-amend:` 前綴留痕。

**heartbeat 的存在理由**（審核者提出、本方原本歸類為可延後）：修復前每次 commit 後都出聲，那是誤報，但同時是一個**意外的 heartbeat**；修復後正常狀態是靜默，而靜默與「hook 已死」在觀測上無法區分。**這不是「沒做健康檢查」，是本次改動移除了原有的 heartbeat**，屬同批必須補回的觀測性回歸。實作為 SessionStart 檢查 `state/head-*.txt` 最新 mtime，逾 7 天發 WARNING。

## §D 踩雷

**1. 拿會變的東西當識別碼**

觸發條件：想在外部檔案記下「哪些 commit 是我做的」。
現象：SHA 被 rebase 改寫後永久對不上；且在共用工作樹上，**改寫者可能是別的 session**——`pull --rebase` 重播所有本地未推的 commit，不只你的。push 失敗時該筆誤報成為持久狀態。
修法：識別碼要放在**跟著內容走**的地方。commit message 是 rebase 保證保留的，SHA 不是。

**2. `cat-file -e` 判斷「歷史是否被改寫」是死碼**

觸發條件：想偵測 `$prev` 是否已被 rebase 掉。
現象：rebase 後舊 commit object **仍在 object DB**（被 reflog 錨定，預設 90 天不 gc），`cat-file -e` 回 exit 0 → 判定「歷史完好」→ 走進正常分支，吐出一個膨脹的 commit 數。該分支現實中幾乎永不觸發。
修法：用 `merge-base --is-ancestor $prev $cur` 判**可達性**而非物件存在性。exit 1（非祖先）與 128（物件已 gc）都應走「已改寫」分支。

**3. `--fixed-strings` 空 needle 造成漏報**

觸發條件：`--grep="PREFIX: $var"` 而 `$var` 為空。
現象：needle 退化成 `"PREFIX: "`，子字串比對命中**所有帶該 prefix 的 commit**，`--invert-grep` 再把它們全部藏起來 → 該報的反而消失。
修法：空值走顯式分支，不依賴 grep 的行為；並改用錨定 regex（`^...$`）取得縱深防禦——即使日後有人重構掉顯式分支，錨定版本仍 fail-open。

**4. 無錨定的冪等 guard 被「訊息內文」騙過**

觸發條件：`$msg -notmatch 'X-Claude-Session:'` 作為「是否已加過 trailer」的判斷。
現象：commit message 若**引用**到該字面（部署本功能的那筆 commit、CHANGELOG、wiki 說明都會），guard 誤判為已存在而跳過 → 該筆拿不到真正的 trailer。諷刺地會發生在功能上線的第一筆 commit。
修法：`-notmatch '(?m)^X-Claude-Session:'`，`(?m)` 讓 `^` 逐行錨定。

**5. 測試看起來過了，但測錯東西**

觸發條件：驗收 harness 把所有 commit 在跑測試**之前**一次建好。
現象：情境「只有 peer commit」的 HEAD 已包含自己的 commit，與情境「混合」輸出**完全相同**——該情境從未真正被測到，但兩者都顯示 PASS。
修法：情境間需要不同 HEAD 時，明確 `git checkout <該情境的 HEAD>`。更根本的：**負向案例（該靜默時是否真的靜默）必須獨立於正向案例被設計**，否則一個什麼都不做的實作也會通過。

**6. 拋棄式測試 repo 建在受追蹤目錄下 → 被當 gitlink 提交**

觸發條件：harness 用 `Join-Path $PSScriptRoot 'xxx'` 建測試 repo，而 `$PSScriptRoot` 位於 `plans/*/evidence/`。
現象：`git add` 該目錄時 git 印 `adding embedded git repository` 警告並以 **mode 160000**（gitlink）提交 → 一個指向不存在遠端的壞 submodule 參照。
修法：測試 repo 一律建在 `$env:TEMP`。清除用 `git rm --cached <path>` 再刪本地目錄。

**7. PS1 檔沒有 UTF-8 BOM，CJK 內容在 PS 5.1 下解析破裂**

觸發條件：用非 PowerShell 的工具寫含中文的 `.ps1`（預設 UTF-8 無 BOM）。
現象：PS 5.1 以 CP950 讀取 → 中文變亂碼 → **字串引號邊界破裂** → `The '<' operator is reserved for future use` 之類與真正錯因無關的 parse error。
修法：寫完一律以 `[System.Text.UTF8Encoding]::new($true)` 重寫加 BOM，再 `[ScriptBlock]::Create()` 做語法檢查。
※ 本次是**在自己寫的 hook 註解裡已載明這條規則的情況下**，寫測試 script 時忘了套用。規則寫下來不等於會被執行。

**8. SessionStart hook 呼叫兩次 `Send-Context` 會吐出兩個串接 JSON**

觸發條件：一次執行內有兩則訊息要回報（heartbeat ＋ pull 結果）。
現象：兩個 `hookSpecificOutput` JSON 直接串在 stdout，無法當成單一 hook 結果解析。
修法：訊息收集進 list，最後單次輸出；並加冪等旗標，避免 `catch` 區塊重複送出。

## §E 方法論觀察（本次工作形態）

使用者指定的流程：**建 subagent 審核 → 依缺漏修正 → 再審 → 共識才執行**，停損 5 回合。實測 2 回合達成，效果：

- 審核者抓到本方 2 個 Blocker、3 個 Major，其中 Blocker 1 是本方**根本沒有的視角**
- 本方抓到審核者 1 個方向標反的判斷（§D-3）
- **雙向糾錯是這個流程的價值所在**，不是單向審查

配套紀律：**審核者的載重論斷必須獨立複驗，不照單全收**。本次對 7 條載重論斷各跑一次實測（沙盒 `verify2`、`verify3`），全部成立才採納——包含「我自己昨天寫的程式碼是死碼」這種不利於己的結論。
