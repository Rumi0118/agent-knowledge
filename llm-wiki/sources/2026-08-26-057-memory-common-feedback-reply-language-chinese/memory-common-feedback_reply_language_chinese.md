---
name: feedback-reply-language-chinese
description: "Claude自己的回覆文字一律用中文，不要跳成英文（script內部訊息/文件另有規則不受影響）"
metadata:
  type: feedback
---

Claude 對使用者的自然語言回覆（自己的說明文字、狀態更新、總結）一律使用中文，不要夾雜或整段跳成英文。

**Why:** 使用者明確反映「過程中一直跳成英文」，指的是 Claude 自己輸出的文字內容，不是 script 內部訊息或文件檔案（那兩類另有規則，見 [[feedback-work-script-docs-chinese]]）。

**How to apply:**
- 這條只管 Claude 自己講的話（tool call 前後的說明句、進度更新、結尾總結），不管：
  - script 內部寫死的英文字串（`.ps1` 的 `Write-Output`/`throw`，因 PowerShell 5.1 對中文 `.ps1` 用 `-File` 執行/主控台編碼有已知地雷，故意留英文，不在此規則調整範圍內）
  - 程式碼本身、變數名、commit message 等技術產物
  - 使用者要求引用的原文（例如英文技術詞彙、錯誤訊息原文）
- 專有名詞、程式碼片段、API 名稱等技術詞彙可以保留英文，但包住它們的說明句要是中文
- 如果又發現用英文回覆，視為對這條規則的違反，不是「風格選擇」
