# PURPOSE — todo-manager.ps1

## 動機

`todo-management` SKILL 的 `remote-git` 型 add / complete 流程原本要 Claude 走 5 步：
1. 呼叫 backend `-Action read` 下載 TODO.md → staging
2. Read tool 讀全文（TODO.md 已 ~780 行 / ~25000 token）
3. Edit/Write tool 重寫全文
4. backend `-Action write` 上傳
5. backend `-Action publish` commit + push

= 2× 全文 token 進出 context，只為插入或刪除幾行。TODO.md 越長成本越高。

**本 script 封裝** add / complete / list-open / list-categories 4 個內容動作。Claude 只傳結構化參數不碰全文，token 成本降 ~80%。

## Backend-agnostic 設計

Script **不綁定任何具體 backend**。透過 3 個 pass-through 參數：

- `-BackendScript <path>`：任何實作 `asset-storage-path` 契約 6 動詞（`read / write / publish / list / status / describe`）的 script
- `-BackendArgs @{...}`：Claude 端組出來的 pass-through hashtable（key = backend 參數名去 dash），含連線 identity；script 不解析、直接 splat 給 backend
- `-RemotePath <path>`：TODO.md 在 backend 眼中的相對路徑

換 backend（synology-git-backend → SMB → GitHub）只改 `[[reference-asset-storage-path-todo-remote-backend]]` MEMORY，本 script 與 SKILL 都不動。

## 契約假設（backend 須滿足）

- `read` / `write` 吃 `-RemotePath` + `-LocalFile`
- `publish` 吃 `-MessageFile`
- Baseline guard 屬選配：synology-git-backend 有 sidecar 機制；別 backend 沒有就當作沒有。Script 不依賴此行為，衝突偵測交給 backend。

## 錯誤處理原則

- Backend 任何動作失敗 → script 直接 propagate，不 wrap、不 retry
- Baseline 不符 → backend throw，script 印訊息、exit 非零；由 Claude 決定重跑
- **不對外暴露 `-Force`**：衝突就是重跑，不硬闖

## 設計依據

- v3 計畫（`07-plans/todo-manager-v3-optimization.md`）曾將 syncToolPath 存在 `local.json` + `asset-local-path` SKILL 管理，v4 改由 `asset-storage-path` slug resolve 統一處理，`asset-local-path` SKILL 已刪除。
- 連線 identity 全 caller 傳入的原則沿用 `synology-git-backend v1.0.2` 精神（不依賴 config.json）。
