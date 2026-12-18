---
title: workflow-backup update hook 規則5 awk range 誤判：診斷、修法與跨 session 覆核
date: 2026-08-30
cwd: <CLAUDECODE-ROOT>
topics: [backup-system, git-hook, awk, contract-gate, cross-session-review]
status: raw
---

## §A 關鍵問題

`git push nas main` 曾被 NAS bare repo 的 `update` hook 規則 5（Contract 在 Evidence 存在後被修改）擋住，積壓 9 筆 commit 推不上去（已於 2026-08-30 01:44 修復，見 §B 末）。本 session 負責覆核另一個 session（`claudecode-2e`，標題「Game scheduler 專案確認」）提出的診斷與修法是否成立、以及「改 hook 規則」是否算繞過守門機制。

## §B 結論・決策・解法

- **診斷成立**：`<NAS-WORK-SHARE>\claude-workflow-backup.git\hooks\update` 第 94-95 行用 `awk '/^## Contract/,/^## /'` 抽 Contract 段。`## Contract` 這行同時符合起始與結束樣式，awk range 在同一行結束 → 抽出的只有標題行本身。以 GNU Awk 5.4.0 獨立重現，`PREV` 1 行 vs `CUR` 2 行 → 誤判。
- **比誤判更嚴重的發現**：這條規則從上線起**從未真正比對過 Contract 內文**。只要不動標題，Contract 內容怎麼改 hook 都抓不到（舊邏輯 C 案 = PASS）。修好它是「收緊」不是「放寬」。
- **不算繞過**：規則 5 本來就有官方豁免通道 —— commit message 以 `contract-amend:` 開頭即放行。它從來不是硬鎖，是「要改可以但要宣告」。
- **採用的修法**（`awk` 抽取 + 兩個 fail-closed 分支 + `AMEND` 前置）：
  ```sh
  case "$MSG" in contract-amend:*) AMEND=1 ;; *) AMEND=0 ;; esac
  LOOSE_C=$(echo "$CONTENT" | grep -c '^## Contract')
  STRICT_C=$(echo "$CONTENT" | grep -c '^## Contract[[:space:]]*$')
  STRICT_P=$(echo "$PREV_CONTENT" | grep -c '^## Contract[[:space:]]*$')
  if [ "$AMEND" -eq 0 ]; then
    if [ "$LOOSE_C" -gt 0 ] && [ "$STRICT_C" -eq 0 ]; then ... exit 1; fi   # 標題格式無法驗證
    if [ "$STRICT_C" -gt 1 ] || [ "$STRICT_P" -gt 1 ]; then ... exit 1; fi  # 多個 Contract 標題
  fi
  PREV_CONTRACT=$(echo "$PREV_CONTENT" | awk '/^## Contract[[:space:]]*$/{f=1;next} /^## /{f=0} f')
  CUR_CONTRACT=$( echo "$CONTENT"      | awk '/^## Contract[[:space:]]*$/{f=1;next} /^## /{f=0} f')
  ```
  單純換 awk 抽取**不足以**補洞：非標準標題會讓兩邊都抽成空字串 → 相等 → 竄改放行。擋住它的是 `LOOSE_C`/`STRICT_C` 那組 fail-closed 分支，不是 awk 本身。
- **`AMEND` 必須放在兩個 fail-closed 分支之前**：否則標題格式問題變成無恢復路徑的硬鎖，而修法（改標題）本身又會撞到內容變更那條規則。
- **端到端 dry run（唯讀，未套用）**：現行 hook → `REFUSE` 規則 5、exit 1（完整重現阻擋）；修補版 → exit 0。修補檔 `sh -n` 通過，147 → 169 行。
- **A–I 測試矩陣 sandbox 實跑全綠**：A(加 `## Contract 修訂紀錄` 內文未動)=PASS、C(內文竄改無前綴)=REFUSE、I(同 C 有 `contract-amend:`)=PASS、D(只動 Evidence)=PASS、F(標題尾隨空白)=PASS、G(兩個標準標題)=REFUSE、H'(非標準標題無前綴)=REFUSE、H''(同 H' 有前綴)=PASS。四條承重測試 C/I/H'/H'' 全部符合預期。
- **待推送範圍是 9 筆不是 6 筆**：`d7196a7..da1d404`，含 `cc44f92` … `da1d404`。
- **這次 push 只觸發一次規則 5 判定**：路徑匹配的兩個檔中，`plans/game-script-semaphore-restore/game-script-semaphore-restore.md`（`1915298`）是新建檔、無父版本 → 整段跳過；真正被評估的只有 `plans/game-scheduler-project-init/game-scheduler-project-init.md`（`cc44f92`）。
- **其餘規則對本次 push 均無影響**：範圍內無 `plans/*/evidence/*` 路徑（規則 1 不觸發）；root 目錄只有 `TODO.md`(skip) / `llm-wiki` / `plans` / `project`，全在 `ALLOWED_ROOT` 內。
- **降級為 TODO**：8 份平鋪 plan 的 Contract 標題正規化，是「遷移成目錄形式」的前置，不是本次 push 的前置。
- **結果（2026-08-30 01:44，由 `claudecode-2e` 取得使用者授權後執行）**：修法已部署。原版備份留在 `hooks/update.bak-20260830`（5727 bytes）；新版 7331 bytes、`sh -n` 通過。部署版與本 session 驗證過的 `update.patched` 僅差 3 行註解（記錄「擋住 fail-open 的是那兩個 `if` 分支、不是 awk」），行為相同。積壓已推完，關鍵 commit `1108a10 hook: 修好 NAS CONTRACT gate 的 Contract 段抽取（規則 5 從未真正生效）`。事後三端 `rev-parse` 一致（local / origin / nas 皆 `ffa594e`）。
- **跨 session 覆核的修正軌跡（四輪）**：R1 指出驗證步驟有利益衝突、且修法本身仍 fail-open → R2 補 `AMEND` 前置，但誤判 `plans/skill-registry-migration-plan.md` 會被硬擋 → R3 對方以 `case "$FILE" in plans/*/*.md)` 樣式駁回該 BLOCKER（正確），同時承認自己的檔案盤點方法錯 → R4 撤回 BLOCKER，補完端到端 dry run 與 A–I 矩陣。雙方各錯一次、各修正一次，最終方案兼採兩邊的發現。
- 相關頁：[[backup-system]]、[[session-lifecycle-system]]

## §C 長期事實

- `update` hook 位置 `<NAS-WORK-SHARE>\claude-workflow-backup.git\hooks\update`，147 行，`#!/bin/sh`，**不在任何 git 版控裡**（bare repo 的 `hooks/` 不會被 push），改壞沒有還原點。
- hook 結構：`refs/heads/main` 以外直接 exit 0；`OLDREV` 全零（首個 commit）豁免；規則 I-1-1（Contract 先於 Evidence，只對 `plans/*/evidence/*` 觸發）；規則 I-1-5（Contract 段變更需 `contract-amend:` 前綴）；TAXONOMY 未宣告 root 目錄檢查。任一 `exit 1` 終止整支 hook，後續檢查不會跑。
- 規則 5 的檔案篩選是 `case "$FILE" in plans/*/*.md)` —— 需要**至少兩個 `/`**。平鋪在 `plans/` 根下的 `.md` 完全不受規則 5 管轄。
- `ALLOWED_ROOT` = `skills memory knowledge plans agents process-logs settings work-script llm-wiki archive desktop-tools commands project`。
- **`Z:` 是檔案系統路徑不是 SSH remote**，沒有 NAS 端執行環境。git 對本機路徑 remote 是在本機跑 `receive-pack`，所以 hook 用的是**這台 Windows 的工具鏈**：`/bin/sh` = bash 5.3.15(1)、GNU grep 3.0、GNU Awk 5.4.0，三者都支援 POSIX 字元類 `[[:space:]]`。若日後改成跨機 SSH push，工具鏈換人需重驗。
- `plans/` 下共 10 份 `.md`，其中 8 份是平鋪舊格式，只有 `game-scheduler-project-init/` 與 `game-script-semaphore-restore/` 是 TAXONOMY 現行規定的目錄形式（`plans/<name>/<name>.md`）。
- `plans/skill-registry-migration-plan.md:248` 標題為 `## Contract        ← 執行前寫定，之後不得修改`（非標準）。目前無害，但遷移成目錄形式的那天會落入規則 5 並被 fail-closed 分支擋下。
- hook 全程唯讀（只有 `git rev-list` / `show` / `diff-tree` / `log` + `echo` + `exit`），可安全試跑而不影響 repo。

## §D 踩雷

- **awk range 同行起訖** → `/^## Contract/,/^## /` 的起始行本身就符合結束樣式，range 只涵蓋那一行，抽出來的是「所有 `## Contract` 開頭的標題行」而非區塊內容 → 改用旗標式 `'/^## Contract[[:space:]]*$/{f=1;next} /^## /{f=0} f'`。
- **`case` 樣式裡的 `/` 是字面字元、`*` 會吃掉 `/`** → 只看標題格式就斷定 `plans/skill-registry-migration-plan.md` 會被新程式碼硬擋，忽略它根本不匹配 `plans/*/*.md` → 判斷檔案會不會進入某條規則時，先用 hook 原樣的 `case` 對真實路徑實跑一次再下結論。
- **在 bare repo 跑 pre-push dry run 會拿到假 PASS** → NAS bare repo 尚未收到 `d7196a7..da1d404` 的 git object，`git rev-list` 回空 → `$COMMITS` 空 → 所有迴圈不執行 → `exit 0` → 看起來全過但什麼都沒測 → **從本機 repo `<LEGACY-BACKUP-REPO>` 跑**，物件內容相同，對規則 2–5 與 TAXONOMY 是忠實模擬（規則 1 的 `git show HEAD:` 會解析到不同 HEAD，需個別確認範圍內無 `plans/*/evidence/*`）。
- **用 `for f in plans/*/*.md` 盤點檔案會漏檔** → 該 glob 只掃兩層深，漏掉 8 份平鋪在 `plans/` 根下的 `.md`，導致「plans 只有兩份」的錯誤結論 → 盤點改用 `git ls-tree -r --name-only <ref> -- plans/`。
- **改守門員時拿「要放行的那筆」當驗證案例＝利益衝突** → 「跑一次看有沒有過」測的是「阻擋消失了沒」，把 hook 換成 `exit 0` 也能通過 → 驗證矩陣必須包含**必須被擋**的負向案例（本次的 C 與 H'），以及**必須放行**的豁免案例（I 與 H''），雙向承重才算數。
- **hook 內 `git show "$COMMIT^:$FILE"` 取不到內容時整條規則靜默跳過** → cwd 不對或物件不存在 → `PREV_CONTENT` 空 → `if [ -n "$PREV_CONTENT" ]` 不成立 → 空跑通過。這也是新建檔不受規則 5 影響的機制（設計如此），但同時是假 PASS 的來源之一。
