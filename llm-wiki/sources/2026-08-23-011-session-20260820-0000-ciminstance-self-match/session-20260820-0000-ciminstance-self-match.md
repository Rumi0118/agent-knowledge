---
title: CimInstance CommandLine filter 自我匹配踩雷
date: 2026-08-19
cwd: <CLAUDECODE-ROOT>
topics: [powershell, ciminstance, debugging, claude-code]
status: raw
---

## §A 關鍵問題

在 Claude Code 的 PowerShell session 裡用 `Get-CimInstance Win32_Process | Where-Object { $_.CommandLine -like '*some-script.ps1*' }` 查特定腳本的程序時，查詢結果包含當前 session 自己的 PID（false positive）。

## §B 結論・決策・解法

無（本條目純踩雷記錄）。

## §D 踩雷

**CimInstance CommandLine filter 自我匹配**

觸發條件：在 Claude Code session 的 PowerShell 裡執行 `Get-CimInstance Win32_Process | Where-Object { $_.CommandLine -like '*game-scheduler.ps1*' }`，結果中出現當前 session 自己的 PID（例如 12520），混入真正目標程序的 PID（5820）

現象：Claude Code 執行 PowerShell 的方式是把整段程式碼作為 `CommandLine` 傳給 powershell.exe，filter 字串（如 `game-scheduler.ps1`）出現在當前 process 的 `-Command "..."` 參數裡，因此 `-like` 條件也匹配自己

修法：補 `Where-Object { $_.ProcessId -ne $PID }` 排除當前 process，或在 `Start-Job` 裡執行查詢（子 process 的 CommandLine 不含 filter 字串）：

```powershell
Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" |
    Where-Object { $_.CommandLine -like '*game-scheduler.ps1*' -and $_.ProcessId -ne $PID }
```
