---
name: feedback-bash-vs-powershell-tool-dollar-vars
description: "PowerShell 指令含 $env:/$_/backtick 逃逸字元時要用 PowerShell 工具，不要用 Bash 工具包一層——POSIX sh 會提前誤解析這些符號"
metadata:
  type: feedback
---

呼叫 PowerShell 指令若內容含 `$env:`、`$_`、backtick 逃逸字元（`` `n ``、`` `" `` 等）或多行變數賦值，一律用 **PowerShell 工具**直接下指令，不要用 Bash 工具去包一層 `powershell -Command "..."`。

## 為什麼

Bash 工具跑的是 Git Bash（POSIX sh），會在指令字串送進 PowerShell 之前，先用 POSIX shell 的規則解析一次 `$`、backtick、雙引號——這些符號在 POSIX sh 裡的意義跟 PowerShell 完全不同，會被提前展開/吃掉，等到字串真正交給 `powershell.exe` 時已經不是原本寫的內容。

## 具體症狀

- `$env:USERPROFILE` 被 Bash 當成 `$env` 這個（不存在的）變數展開，剩下 `:USERPROFILE` 接到別的字串後面，出現「路徑變成 `<CLAUDECODE-ROOT>\:USERPROFILE\...`」這種詭異拼接。
- `$_.ProcessName` 裡的 `$_` 被 Bash 當成上一個指令的最後一個參數（Bash 自己的特殊變數）展開，PowerShell 端收到的變成殘缺片段，報 `CommandNotFoundException` 或 `unsetenv.ProcessName` 這類莫名其妙的錯誤。
- 多行 heredoc 風格的 PowerShell 指令（例如組 JSON audit log 那種 `$ts = ...`、`` `t `` 分隔的字串）整段被 Bash 拆碎，只剩片段被送出去。

## How to apply

- 看到要下的 PowerShell 指令裡有 `$env:`、`$_`、backtick 逃逸、或需要多行變數賦值 → 直接用 **PowerShell 工具**（不透過 Bash 工具包一層）。
- Bash 工具保留給真正的 POSIX 指令（`git`、`ls`、`grep` 等）或呼叫**不含**上述符號的簡單 `powershell -File <script.ps1> -Action ...` 這種外部呼叫。
- 2026-08-13 session 同一次對話裡至少踩了 4 次這個坑（`$env:USERPROFILE` 查詢兩次、`$_.ProcessName` 一次、audit log 組字串一次），每次都要繞一圈用 PowerShell 工具重做才修好，值得記下來避免重演。
