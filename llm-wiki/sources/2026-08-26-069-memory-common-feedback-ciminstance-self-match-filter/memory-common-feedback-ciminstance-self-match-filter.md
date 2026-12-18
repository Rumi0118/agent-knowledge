---
name: feedback-ciminstance-self-match-filter
description: Get-CimInstance Win32_Process CommandLine filter 在 Claude Code session 裡會自我匹配，修法是排除 $PID
metadata: 
  node_type: memory
  type: feedback
  originSessionId: d90d0079-f7e8-4d19-ad01-226735ffc38d
  modified: 2026-08-23T14:26:53.519Z
---

`Get-CimInstance Win32_Process | Where-Object { $_.CommandLine -like '*some-script.ps1*' }` 在 Claude Code 的 PowerShell session 裡執行時，若 filter 字串出現在當前 session 的 `-Command "..."` 參數裡（例如 Where-Object 的條件本身），會把當前 process 的 PID 一起匹配進結果。

**Why:** Claude Code 執行 PowerShell 的方式是把整段指令作為 CommandLine 傳給 powershell.exe，filter 字串（如 `game-scheduler.ps1`）因此出現在當前 process 的 CommandLine 裡，滿足 `-like` 條件。

**How to apply:** 每次用 CommandLine filter 查特定腳本的程序時，一律補上：
```powershell
| Where-Object { $_.ProcessId -ne $PID }
```
或改在 `Start-Job` 裡執行查詢，讓查詢 process 的 CommandLine 不含 filter 字串。
