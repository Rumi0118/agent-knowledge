# todo-manager.ps1

Backend-agnostic TODO.md 內容操作 script。封裝 `add` / `complete` / `list-open` / `list-categories` 4 個動作，Claude 只傳參數不碰全文。

## 前置

- 一個實作 asset-storage-path 契約的 backend script（`read / write / publish` 3 動詞至少要有）
- Backend 的連線 identity（各 backend 不同：SSH host/port/key、UNC path、URL/token…）

## 呼叫模板

**共通參數**：`-BackendScript`、`-BackendArgs @{...}`、`-RemotePath`。連線 identity 全放在 `-BackendArgs` **hashtable** 裡（key = backend 的參數名去掉 dash prefix）。

### list-categories

```powershell
todo-manager.ps1 -Action list-categories `
    -BackendScript <path> -BackendArgs @{...} -RemotePath <TODO.md 相對路徑>
```

輸出：每行一個現存分類名（例：`Skill`、`maintenance`…）。

### list-open

```powershell
todo-manager.ps1 -Action list-open `
    -BackendScript <path> -BackendArgs @{...} -RemotePath <path>
```

輸出：按 `## [XXX]` 分組列出所有 `- [ ]` 項目，跨群連續編號，末尾 `共 N 筆未完成`。

### add

```powershell
todo-manager.ps1 -Action add `
    -BackendScript <path> -BackendArgs @{...} -RemotePath <path> `
    -Category <分類> -Summary "<摘要>" -Model <haiku|sonnet|opus> `
    -BodyFile <原文暫存檔> `
    -CommitMessageFile <commit msg 檔>
```

- `-Summary`：≤ 30 字繁中，全形冒號句號
- `-Model`：預設 `sonnet`
- `-BodyFile`：原文純檔案內容，會被 verbatim 縮排 2 格插入 `原文：` 區塊
- 目標 `## [Category]` heading 存在 → 插該 heading 底下最上方
- 不存在 → 在 `# TODO` 底下新建 heading 再插入
- 不傳 `-CommitMessageFile` → 只上傳，不 publish（供 dry-run）

### complete

```powershell
todo-manager.ps1 -Action complete `
    -BackendScript <path> -BackendArgs @{...} -RemotePath <path> `
    -Match "<關鍵字>" `
    -CommitMessageFile <commit msg 檔>
```

- 對每個 `- [ ]` 標題行做子字串比對
- 0 筆 → exit 1、印 `no item matches`
- 2+ 筆 → exit 1、列出所有匹配讓 Claude 回頭問使用者
- 1 筆 → 刪標題行 + 其下所有 2-space 縮排行；若該分類下已空 → 一併刪 heading

## Backend 呼叫實例

**synology-git-backend**（GitLab via Jenkins SSH）：

```powershell
$backendArgs = @{
  RemoteHost = "<NAS-HOST>"
  Port = "23231"
  SshUser = "root"
  SshKey = "$HOME\.ssh\id_ed25519"
  RemoteRoot = "<NAS-HOME>/claude-skills"
}
todo-manager.ps1 -Action list-open `
  -BackendScript "<USER-HOME>\.claude\tools\synology-git-backend\synology-git-backend.ps1" `
  -BackendArgs $backendArgs `
  -RemotePath "TODO.md"
```

**SMB backend**（假想）：

```powershell
$backendArgs = @{ UncRoot = "\\host\share\claude-skills" }
# 其他呼叫相同
```

## 契約要求

Backend script 對這幾個動詞的 CLI 必須：

| 動詞 | 必要參數 |
|---|---|
| `read` | `-RemotePath` + `-LocalFile` |
| `write` | `-RemotePath` + `-LocalFile` |
| `publish` | `-MessageFile` |

外加 `BackendArgs` 陣列會被 splat 進去，backend 各自解讀（連線 identity）。

## 錯誤處理

- Backend 任何動作失敗 → script 直接 propagate error（exit 非零）
- Baseline 不符（synology-git-backend 特性）→ backend throw，script 印訊息，重跑即可
- **無 `-Force`**：不硬闖 baseline

## 版本

見 `CHANGELOG.md`。
