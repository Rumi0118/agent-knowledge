---
title: Gemini CLI System
type: entity
tags: [gemini, ai-tools, powershell, workspace]
created: 2026-08-20
updated: 2026-08-20
sources:
  - sources/2026-08-20-002-skill-knowledge-import/gemini-cli-deploy-PURPOSE.md
  - sources/2026-08-20-002-skill-knowledge-import/gemini-cli-deploy-KNOWLEDGE.md
status: active
---

## Overview

`@google/gemini-cli` 安裝在家用機，透過 `ask-gemini.ps1` wrapper 呼叫 Gemini 做輔助分析。定位為**one-shot 工具後端**（不做多輪對話）。

## 安裝

```
npm install -g @google/gemini-cli
```

Node.js >= 18 required。安裝後重開 PowerShell session 讓 PATH 生效，用 `gemini --version` 確認。

安裝步驟詳見 `install-gemini-cli-with-api-key` SKILL（含 API key 設定）。

## Wrapper：ask-gemini.ps1

- SKILL：`ask-gemini`（描述 wrapper 的行為合約與 entry points）
- `-WorkDir <path>` 參數：切換 workspace 根目錄（見下節）
- Wrapper 自動設定 `$env:GEMINI_CLI_TRUST_WORKSPACE = 'true'`（略過 trust 確認提示）

## Workspace 邊界機制

**Workspace root = gemini 啟動時的 working directory**（預設 `<COWORK-DIR>\`）

工具（`read_file` / `glob` / `grep_search` / `run_shell_command`）只能存取 workspace 根目錄內的路徑：

| 情境 | 處理 |
|---|---|
| 目標在 `<COWORK-DIR>\` 內 | 直接可用 |
| 目標在其他位置 | 用 `-WorkDir "<包含目標的父目錄>"` |
| 目標橫跨多磁碟 | 改用 Claude 自己讀（Read tool）後塞進 prompt |

**重要**：workspace 外路徑被**真實拒絕**（path validation error），不是幻覺輸出——這同時證明工具真實執行，非模擬（2026-08-09 實測確認）。

## 工具真實性

以下工具在 `GEMINI_CLI_TRUST_WORKSPACE=true` 下均為**真實執行**（non-hallucinated）：
- `read_file`
- `glob`
- `grep_search`
- `run_shell_command`

## Quota（免費層）

| 限制 | 約略值 | 超標後 |
|---|---|---|
| 日量 | ~1000 次 | 等隔天重置，或升付費層 |
| RPM | ~5–20 | 看 stderr `Suggested retry after Xs`，等秒數後重試 |

並行呼叫不超過 2。`ask-gemini.ps1` 不做自動重試，upstream exit code 直接傳回。

## 常見問題

### gemini 不在 PATH
PowerShell 報 `The term 'gemini' is not recognized`：
1. 確認已執行 `npm install -g @google/gemini-cli`
2. 重新開 PowerShell（讓 npm global bin 的 PATH 更新生效）

### workspace-trust 掛住
非 TTY 自動化環境（CI / subprocess / PowerShell `-File`）中 gemini 掛住不動：
在呼叫前設 `$env:GEMINI_CLI_TRUST_WORKSPACE = 'true'`（ask-gemini.ps1 已內建，繞過 wrapper 直呼叫才需手動設）

### 429 quota 超標
stderr 看 `Quota exceeded for metric:` 那行的 metric 名稱判斷是 RPM 還是日量超標。

## 分工

| 資產 | 職責 |
|---|---|
| `gemini-cli-deploy` SKILL | 部署知識與能力邊界（本頁資訊來源） |
| `install-gemini-cli-with-api-key` SKILL | 安裝步驟 + API key 設定 |
| `ask-gemini` 資產 | wrapper 行為合約（entry points / exit code / pass-through） |

## Relationships

- [[Home Infrastructure]] — 家用機環境，Node.js 環境
