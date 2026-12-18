# Knowledge

累積 Gemini CLI 部署與操作時的坑與注意事項。

## 格式

```
### <slug>: <一句話標題>

**觸發情境**：什麼時候會遇到
**問題**：具體症狀
**處理**：怎麼繞 / 怎麼修 / 怎麼避免
```

## 條目

### gemini-not-on-path: gemini 命令不在 PATH

**觸發情境**：執行 `gemini --version` 或 `ask-gemini.ps1` 時，PowerShell 報 `The term 'gemini' is not recognized as the name of a cmdlet`。

**問題**：`@google/gemini-cli` 尚未安裝，或 npm global bin 目錄不在 `$env:PATH`。

**處理**：執行 [[install-gemini-cli-with-api-key]] SKILL 的安裝步驟（`npm install -g @google/gemini-cli`）；安裝後重新開 PowerShell session 讓 PATH 生效，再用 `gemini --version` 確認有版本號輸出。若 PATH 已含 npm global bin 但仍找不到，確認 Node.js 版本 >= 18。

### workspace-access-denied: Path not in workspace

**觸發情境**：對 `ask-gemini.ps1` 傳入一個路徑請 Gemini 讀取，stderr 出現 `Error executing tool read_file: Path not in workspace: Attempted path "..." resolves outside the allowed workspace directories`。

**問題**：目標路徑在 Gemini 的 workspace 根目錄之外。Workspace 根目錄 = gemini 被啟動時的 working directory（`ask-gemini.ps1` 預設是 Claude Code 的 cwd，通常是 `<COWORK-DIR>`）。

**實測紀錄（2026-08-09）**：workspace 外路徑被**真實拒絕**（path validation error），不是幻覺輸出。這同時證明 read_file 工具是真實執行的——偽造的工具不會做 path validation。

**處理**：
1. 目標在 `<COWORK-DIR>\` 內 → 直接可用，不需調整
2. 目標在其他位置 → 用 `ask-gemini.ps1 -WorkDir "<包含目標的父目錄>"` 把 workspace 根目錄切換過去
3. 目標橫跨多個磁碟或無法用 `-WorkDir` 解決 → 改用 Claude 自己讀（Read tool）後把必要內容塞進 prompt

### quota-exceeded: 429 免費額度用完

**觸發情境**：`ask-gemini.ps1` 或直接呼叫 `gemini -p` 時，stderr 出現 `TerminalQuotaError: You have exhausted your daily quota on this model` 或 HTTP 429。

**問題**：免費 API key 的日量（~1000 次）或每分鐘配額（~5-20 RPM）已超標。`ask-gemini.ps1` 不做自動重試，upstream exit code 直接傳回。

**處理**：
- RPM 超標 → 等 `Suggested retry after Xs` 秒數後重試；全域指引建議並行不超過 2
- 日量超標 → 等隔天重置，或考慮升付費層
- 若需確認是哪個 quota 超標：看 stderr 中 `Quota exceeded for metric:` 那行的 metric 名稱

### trust-prompt-blocks: non-TTY 環境卡在 workspace-trust 確認

**觸發情境**：在自動化腳本（CI / subprocess / PowerShell `-File`）中呼叫 `gemini`，process 掛住不動、沒有任何輸出。

**問題**：Gemini CLI 在新的工作目錄首次啟動時會顯示 workspace-trust 確認提示，等待使用者輸入。非 TTY 環境沒有輸入，process 永遠等待。

**處理**：在呼叫 `gemini` 之前設 `$env:GEMINI_CLI_TRUST_WORKSPACE = 'true'`（process scope）。`ask-gemini.ps1` 已在 wrapper 內自動設定，透過 wrapper 呼叫的不需額外處理。若繞過 wrapper 直接呼叫 `gemini`，需在呼叫前自行設定此變數。
