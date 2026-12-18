# Purpose

## 目標條目（整理版）

- 把 Gemini CLI 部署知識集中到單一可載入 SKILL，讓任何 session 不必讀完 ask-gemini wrapper 文件就能得知「這台機器上 Gemini CLI 能做什麼、邊界在哪裡」
- 記錄 workspace 邊界機制（workspace root = gemini 啟動時的 working directory），以及 WorkDir 切換模式
- 明確標示工具真實執行特性（read_file / glob / grep_search / run_shell_command 均非偽造）
- 提供 quota / RPM 邊界參考，避免呼叫端對免費額度有誤解
- 與 [[install-gemini-cli-with-api-key]] 分工：安裝 + API key 設定在前者，部署知識與能力邊界在本 SKILL
- 與 [[ask-gemini]] 分工：本 SKILL 講部署知識，ask-gemini 講 wrapper 行為合約

## 非目標

- 不重寫安裝步驟——那些由 [[install-gemini-cli-with-api-key]] 負責，本 SKILL 只引用
- 不涵蓋 ask-gemini.ps1 wrapper 的行為合約（entry points / exit code / pass-through 語意）——那是 [[ask-gemini]] 資產的職責
- 不管理多輪對話——Gemini CLI 在本資產定位為 one-shot 工具後端
- 不涵蓋 Gemini web UI——本 SKILL 只談 @google/gemini-cli

## 背景 / 問題

2026-08-09 擴充 ask-gemini wrapper（加 -WorkDir 參數）時，透過實測確認：

1. `gemini -p` 搭配 `GEMINI_CLI_TRUST_WORKSPACE=true` 下，`read_file`/`glob`/`grep_search`/`run_shell_command` 工具**真實執行**（不是偽造）——要求讀 workspace 外路徑時，CLI 回傳真實的 path validation 錯誤，而非幻覺輸出。
2. 工具存取受 workspace 邊界限制（workspace root = gemini 啟動時的 working directory）
3. 這些知識原本散在 ask-gemini/KNOWLEDGE.md，但它們適用「所有呼叫 Gemini CLI 的場景」，不只是 ask-gemini wrapper 本身

因此把部署知識提煉成獨立 SKILL，讓未來的 agent 能直接載入，不必從 wrapper 文件推導。

## 使用者原話

> [Skill] 建立 gemini-cli 部署 SKILL

> 幫我整理目前 ask-gemini-sli 裡面關於部屬的部分都搬移到上面這個 TODO 裡面

> 幫我用 asset-set 建立
