---
name: feedback-feedback_ps1_encoding_utf8bom
description: "PowerShell 5.1 Big5 環境必須用 UTF-8 BOM 存 ps1，否則中文/emoji parse 失敗"
metadata:
  type: feedback
---

寫任何含中文字/emoji 的 .ps1 腳本，一律用 UTF-8 with BOM（EF BB BF）存檔。

**Why:** 這台機器 PowerShell 5.1 預設編碼是 Big5（Traditional Chinese）。無 BOM 的 UTF-8 ps1 會被當 Big5 讀，所有多位元組字元（中文/emoji）變亂碼，Parser 報 UnexpectedToken，tray app 閃退。診斷時 syntax check（ParseFile）若用 [System.IO.File]::ReadAllText UTF-8 讀就不會報錯，容易誤以為 OK。

**How to apply:** 用 [System.IO.File]::WriteAllText(path, content, $utf8Bom) 存檔，其中 $utf8Bom = New-Object System.Text.UTF8Encoding $true。Write 工具寫出的無 BOM 檔，事後要用此方法轉換一次。首 3 bytes 應為 239 187 191。
