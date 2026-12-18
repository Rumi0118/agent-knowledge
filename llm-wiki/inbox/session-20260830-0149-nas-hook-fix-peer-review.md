---
title: NAS CONTRACT gate 修復執行，與跨 session QA 覆核流程
date: 2026-08-30
cwd: <CLAUDECODE-ROOT>
topics: [contract-gate, git-hook, peer-review, verification, workflow-backup]
status: raw
---

> 承接 `session-20260830-0030-scheduler-semaphore-relocation.md`。
> awk range 的根因與修法內容記在那份的 §D，本篇不重複，只記**執行結果**與**覆核流程**。

## §A 關鍵問題

修好 NAS bare repo 的 CONTRACT gate（規則 5），把積壓的 push 補上；
過程中經歷三輪跨 session QA 覆核，雙方各抓到對方一個實質錯誤。

## §B 結論・決策・解法

### 執行結果（2026-08-30 01:44 完成）

- hook 由 147 → 172 行，`sh -n` 通過。
- NAS `d7196a7 → da1d404`（9 筆），最終三端一致於 `1108a10`（origin / nas / 本機 HEAD，落後皆 0）。
- 最後那筆 commit 是**通過修好的 hook 推上去的**，等於在 production 再驗一次。
- 備份兩處：NAS 同目錄 `update.bak-20260830`、`settings/nas-hooks-backup/update.bak-20260830`（5,727 bytes）。
  **hook 不受任何 git 版控**（bare repo 的 hooks/ 不會被 push），`settings/` 那份是唯一離線還原點。

### 承重測試（sandbox 真 repo，非推導）

八案 A/C/D/F/G/I/H1/H2 全綠，其中四條雙向承重：

    C  標準標題+內文竄改、無前綴      -> REFUSE（Contract 在 Evidence 存在後被修改）
    I  同 C 但有 contract-amend:       -> PASS
    H1 非標準標題+只動 Evidence       -> REFUSE（Contract 標題格式無法驗證）
    H2 同 H1 但有 contract-amend:      -> PASS

C 與 H1 驗「還擋得住」，I 與 H2 驗「恢復路徑沒被弄壞」。只測其中一個方向不算數。

### 跨 session QA 覆核的實際產出

peer session `claudecode-07`（QA 模式）三輪覆核，雙方各自獨立實跑驗證，不互相採信結論。

**對方抓到我三件事（全部成立，全部採納）**

1. 我的驗證步驟有利益衝突——原本只測「阻擋消失了沒」，把 hook 換成 `exit 0` 也能通過。
2. fail-open 比我估的嚴重——我寫「不會誤擋只會漏抓」，但漏抓的是**內文竄改**。
3. 備份不能只放 NAS——hook 不受版控，NAS 掛了兩份一起沒。

**我抓到對方兩件事**

1. 對方的 BLOCKER 不成立：他們說 `plans/skill-registry-migration-plan.md` 會被新程式碼硬擋，
   但 hook 的 `case "$FILE" in plans/*/*.md)` 要求路徑有**兩個** `/`，平鋪檔進不去（見 §D）。
2. 對方把 fail-open 歸因給我的 `$` 錨點，實測**他們自己那行 awk 也一樣放行**——
   擋住破口的是 `LOOSE_C/STRICT_C` 那組 fail-closed 分支，不是 awk。
   歸因講精確才不會有人之後只抄 awk 那行。

**流程上有效的部分**：雙方都獨立重跑對方的測試而非採信結論，四次交換裡有三次翻案。
覆核不構成授權——動 A 級 gate 仍等使用者明確點頭才執行。

## §C 長期事實

- **規則 5 的管轄範圍**：hook 用 `case "$FILE" in plans/*/*.md)`，只涵蓋
  `plans/<dir>/<file>.md`。平鋪在 `plans/` 根下的 8 份舊格式檔**完全不受管轄**。
  `plans/a/b/c.md` 這種三層也會匹配。
- **`plans/` 目前有 10 份 .md**：2 份目錄形式（受管轄）、8 份平鋪（不受管轄）。
  TAXONOMY 已規定採目錄形式，那 8 份是遷移候補；遷移那天非標準 Contract 標題會變硬擋，已列 TODO。
- **hook 的執行環境**：`Z:` 是檔案系統路徑不是 SSH remote，git 對本機路徑 remote 是在本機跑
  `receive-pack`，所以 hook 用的是**這台 Windows 的工具鏈**（bash 5.3.15 / GNU grep 3.0 / GNU Awk 5.4.0），
  POSIX 字元類都支援。改成跨機 SSH push 就要重驗。
- **hook 全程唯讀**（只有 rev-list / show / diff-tree / log / echo / exit），可安全複製到 scratchpad 試跑。

## §D 踩雷

### 在 bare repo 跑 hook 測試會拿到假 PASS

- **觸發**：想在 push 之前驗證修好的 hook，直覺是「到 bare repo 目錄下跑」。
- **現象**：bare repo 還沒有那批 commit 的 git object（push 正是被擋住的那批），
  `git rev-list "$OLDREV".."$NEWREV"` 回空 → 所有 `for COMMIT` 迴圈不執行 → `exit 0`。
  看起來全綠，其實一條規則都沒跑到。
- **修法**：**從本機 repo `<LEGACY-BACKUP-REPO>` 跑**，物件內容相同，是忠實模擬。
  唯一不忠實處是規則 1 的 `git show "HEAD:$PLAN_MD"` 會取到本機 HEAD——需個別確認該規則在本次範圍內不觸發。

### 用 `plans/*/*.md` 盤點檔案會漏掉平鋪檔

- **觸發**：要盤點哪些 plan 會受規則 5 影響，用 `for f in plans/*/*.md` 掃。
- **現象**：只掃到 2 份，實際 `plans/` 底下有 10 份 .md。我據此對外宣稱「現存兩份 plan」，是錯的。
  巧合的是這個 glob 恰好與 hook 的 `case` 樣式相同，所以「受規則 5 管轄的檔案」結論反而對——
  **方法錯、結論對**，這種情況最危險，因為不會被結果打臉。
- **修法**：盤點檔案用 `find plans -name '*.md'` 或 `git ls-tree -r --name-only <rev> -- plans/`，
  不要用單層 glob。要判斷「某樣式會匹配哪些檔案」，直接拿該樣式對全清單實跑，不要憑讀。

### 只測正向案例等於沒測守門員

- **觸發**：改完 A 級 gate，計畫「跑一次原本被擋的 push，預期通過」。
- **現象**：這只證明「阻擋消失了」，把 hook 整個換成 `exit 0` 也能通過同一個測試。
- **修法**：改守門員的驗收必須**同時**包含「必須被擋」與「必須放行」兩種案例。
  本次是 C/H1（必擋）與 I/H2（必放行）四條並列，缺一不可。
