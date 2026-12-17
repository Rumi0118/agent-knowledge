# Knowledge

Agent 在執行 todo-management 任務時累積的常見錯誤與注意事項。每一項有 slug 可供 SKILL.md KNOWLEDGE INDEX 對應。

## 使用格式

```
### <slug>: <一句話標題>

**觸發情境**：什麼時候會遇到
**問題**：具體症狀
**處理**：怎麼繞 / 怎麼修 / 怎麼避免
```

## 條目

### feedback-delete-no-archive: 刪除 TODO 不需要封存

**觸發情境**：刪除一筆 TODO 項目時
**問題**：可能誤以為要把已刪除的項目移到封存區或 archive 段落保留
**處理**：直接從 TODO.md 刪除，不需要任何封存動作。git history 的 commit + diff 已是完整的審計軌跡，用 `git log TODO.md` 可查。

### feedback-backend-publish-pull-rebase-dirty-file: Backend publish 在 dirty file 狀態下失敗

**觸發情境**：用 synology-git-backend `-Action publish` 推送 TODO.md 時，遠端已有新 commit 尚未 pull
**問題**：`SSH step failed (exit 128): pull --rebase` 錯誤。pull --rebase 遇到 dirty working tree 而中止。

**處理（2026-08-30 修正）**：改用 `git pull --rebase --autostash`。git 會自動 stash → rebase → pop，一個 flag 取代下方原本的手動三步驟。

~~舊解法（手動 stash dance，已不建議）~~：
1. ~~ssh 進遠端，執行 `git stash push -u`~~
2. ~~執行 `git pull --rebase`~~
3. ~~執行 `git stash pop`~~
4. ~~重新執行 publish action~~

保留紀錄是因為**手動版有 autostash 沒有的失敗模式**：三個步驟之間若中斷（連線斷、session 結束），變更會卡在 stash 裡，而且不會有任何提示。`--autostash` 的 stash/pop 由 git 自己在同一個操作內收尾。

若 rebase 過程真的有內容衝突，`--autostash` 一樣會停下來要求手動解決——autostash 解決的是「dirty tree 擋住 rebase 啟動」，不是「內容衝突」。兩者不要混淆。

**同類事故**：`workflow-backup` repo 也踩過同一顆雷（2026-08-30，`wiki-save` SKILL Step 4 的裸 `git pull --rebase` 沒帶 autostash）。該 repo 的固化 script `workflow-backup-git.ps1` 早已內建 `--autostash`，是 SKILL 繞過了它。**規則：任何多方共用 working tree 的 repo，pull --rebase 一律帶 --autostash。**

### no-direct-edit-todo-md: 永遠透過 staging 修改 TODO.md

**觸發情境**：任何對 TODO.md 的新增、更新、刪除操作
**問題**：直接用 Write/Edit tool 修改 TODO.md 容易跳過 sync 步驟，且在 remote-git 場景下根本無法直接寫入
**處理**：永遠把 TODO.md 內容先讀入 staging（session scratchpad 的 `todo-staging.md`），修改 staging，再透過 script 或 backend 推送到目標位置。

### script-path-via-memory-slug: script 路徑必須從 MEMORY slug 取得，不得硬編

**觸發情境**：呼叫 asset script 執行 todo-add / todo-complete 等 action 時
**問題**：若把 script 絕對路徑硬編在 SKILL.md 或直接輸出給 Claude，路徑移動後 SKILL 失效；Claude 需要多次 read/edit/write 才能找到正確版本
**處理**：每次執行前先從 MEMORY `[[reference-asset-storage-path-asset-script]]` 解析出 slug，再透過 asset-storage-path SKILL step A 取得實際路徑，賦值給 `$script`，再呼叫。

### backend-errors-no-propagate: Backend 錯誤不會自動傳遞給 Claude

**觸發情境**：呼叫 synology-git-backend 或 asset script 後，判斷操作是否成功
**問題**：backend 拋出錯誤後，script 以非零 exit code 結束，但 Claude 不會自動看到錯誤訊息
**處理**：呼叫 script 後明確檢查 `$LASTEXITCODE`，必要時讀取 script 的 stderr 輸出。不要用 `-Force` 略過錯誤。

### todo-domain-default-unregistered: todo domain default slug 未在 asset-script MEMORY 登記

**觸發情境**：呼叫 `asset.ps1 -Action todo-list-open`（或任何 todo-* action）且未傳 `-Slug` 時
**問題**：`No default slug for domain 'todo' in asset-script MEMORY '## Domain Defaults' section. Pass -Slug explicitly.` 錯誤。asset.ps1 無法自動解析 todo domain 的目標 slug。
**處理**：
1. 在 `reference_asset_storage_path_asset-script.md` 的 `## Domain Defaults` 區段加入 `todo: todo-management-remote`（此區段若不存在則先新增）
2. 確認 `reference_asset_storage_path_todo-management-remote.md` 存在，內含 synology-git backend 連線資訊與 Remote Path: TODO.md
3. 確認兩份 MEMORY 都在 `~/.claude/projects/*/memory/` 下

### backend-agnostic-abstraction-not-yet-in-script-steward: script-steward 目前無 backend pass-through

**觸發情境**：未來要為 todo-* verbs 接第二個 backend（例：SMB、GitHub）而非 synology-git 時
**問題**：舊 `todo-manager.ps1 v4.0` 曾以 `-BackendScript <path>` + `-BackendArgs @{...}` hashtable 做 backend-agnostic pass-through；退役後這個抽象未消化進 script-steward，script-steward 直接綁 MEMORY slug 解析走 synology-git-backend。加新 backend 需在 script-steward 補回 pass-through 機制或另 domain 一組 slug。
**處理**：不算 blocker。真的要接第二 backend 時：優先方案是在 script-steward 加類似 `-BackendScript` / `-BackendArgs` 的 pass-through；或在 `reference-asset-storage-path-script-steward-script` MEMORY 的 `## Domain Defaults` 補新 domain 對應到新 slug（例：`todo-github: todo-github-remote`），再新增對應 MEMORY reference 描述新 backend 連線資訊。
