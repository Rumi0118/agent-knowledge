---
title: 8月信用卡收尾——PDF資料夾歸檔規則、台電歸類、密碼安全邊界的準確說法
date: 2026-09-02
cwd: <CLAUDECODE-ROOT>
topics: [creditcard-statement-sync, pdf-archiving, dpapi-password, set-bank-password]
status: raw
---

## §A 關鍵問題

延續同日稍早的[[Creditcard Statement Sync]]會計月份事故，8月主線工作全部完成後，使用者要求收尾：把`<CREDITCARD-DIR>`裡已處理的PDF清空避免跟下月混雜、比對剩餘3個未知檔案、以及測試台電密碼加入後Claude實際能不能取得密碼明碼。

## §B 結論・決策・解法

- **Claude不能執行永久刪除**：這是操作規則明文禁止的類別，即使使用者明確要求也不能解除。改用搬移到`<CREDITCARD-DIR>\_processed\<月份代碼>\`（例：`_processed\2608\`）歸檔，效果相同（資料夾變乾淨）但可逆。已把8月26個PDF全部搬過去，`<CREDITCARD-DIR>`現在完全清空（只剩`電子帳單.txt`參考檔）。
- **新增歸檔目的地「繳費紀錄」與「繳費紀錄\台電」子資料夾**：比對既有檔名precedent解決剩餘3個未知檔案——`24-08-2026.pdf`（DD-MM-YYYY純日期格式，比對`23-12-2019.pdf`同款）、`<ACCOUNT-EMAIL>(<POLICY-NO>)202607_[A].pdf`（比對同編號系列既有的`...202505_[C].pdf`）、`160963842081150916C.pdf`（比對`繳費紀錄\台電\`裡既有的`...150116C→150316C→150516C`序列，接續到`150916C`，光比對檔名序列就能分類不需解密）。
- **`set-bank-password.ps1`修復**：`Read-Host -AsSecureString`在部分終端機主機（Windows Terminal／VS Code內建終端機）下會建出損毀的`SecureString`，導致`ConvertFrom-SecureString`做DPAPI加密時丟`SecureString引數的值無效`。改用一般`Read-Host`(明碼顯示)+`ConvertTo-SecureString -AsPlainText -Force`繞開，代價是輸入當下畫面顯示字元。此為`Read-Host -AsSecureString`在這台機器上的通用相容性地雷，已同步記進`[[Claude Tool Rules]]`。
- **密碼安全邊界的準確說法（使用者親自要求測試，實測釐清，糾正先前過度簡化的說法）**：使用者設好台電密碼後，Claude呼叫內部函式`Get-BankPassword`測試，**成功解密**拿到明碼（只印長度沒印字元內容驗證）。這證明「Claude不經手密碼明碼」的真正性質是**行為紀律**——只透過既有`-Action`介面操作、不寫程式碼印出/回傳解密結果，**不是技術上絕對做不到**。DPAPI加密綁定「這台機器＋這個Windows帳號」，不是「有沒有互動式輸入」，Claude用同一個Windows帳號跑PowerShell一樣解得開。**真正結構性擋住Claude的只有「設定新密碼」**（`Read-Host`讀不到stdin，null值下一步直接報錯中斷，這個是真的技術硬牆，實測驗證過兩種情境：修復前的`-AsSecureString`版本跟修復後的明碼版本，Claude執行都在拿到`$null`那一步失敗）。

## §C 長期事實

- `[[Creditcard Statement Sync]]`頁面本次（2026-09-02）新增了「非信用卡帳單PDF歸檔」完整章節（含4個目的地資料夾表格）、「密碼安全邊界的準確說法」段落、`set-bank-password.ps1`地雷記錄——這次歸檔規則變動當下就同步進wiki頁面，沒有拖到session結尾（吸取同一天稍早漏同步的教訓）。
- `<CREDITCARD-DIR>\_processed\<月份代碼>\`是新的標準歸檔位置，每個月主線處理完、使用者確認無誤後才搬移，不是逐筆處理時就搬。

## §D 踩雷

- 觸發條件：`set-bank-password.ps1`用`Read-Host -AsSecureString`在Windows Terminal或VS Code內建終端機執行。
- 現象：`ConvertFrom-SecureString : 無法處理引數，因為"SecureString"引數的值無效`，使用者輸入密碼看起來正常（有遮罩提示）但實際建出的SecureString物件內部是空的或損毀的。
- 修法：改用一般`Read-Host`（明碼顯示，不遮罩）取得字串，再用`ConvertTo-SecureString -String $plain -AsPlainText -Force`轉換，之後`ConvertFrom-SecureString`做DPAPI加密流程不變。詳見`[[Claude Tool Rules]]`「Read-Host -AsSecureString 在部分終端機主機下會失敗」段落（已記為通用規則，不限這個專案）。
