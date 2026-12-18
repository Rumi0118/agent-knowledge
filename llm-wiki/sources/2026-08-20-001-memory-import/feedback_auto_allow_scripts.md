---
name: feedback-auto-allow-scripts
description: 自動允許 file manipulation scripts；這台 Windows 機器用 PowerShell 不用 python3
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 56f68c75-21c9-4ce8-8e36-19283b0e3f27
---

自動允許 file manipulation scripts（batch regex 替換 .py 檔等），不需要每次確認。

**Why:** Permission dialogs interrupt the workflow during batch operations.

**How to apply:** 這台 Windows 機器上 `python3 -c` 會以 exit code 49 失敗，batch file 操作改用 PowerShell。

SSH/SCP 相關限制與連線資訊統一在 [[reference-synocam-test-env]]。
