# PURPOSE

## 使用者原文（逐字保留）
看第11項
你應該可以直接完成
common裡面已經寫好截圖跟存檔
你也會編輯然後匯出skl
也有範例編成bat
執行之後去資料夾看就可以了
你看看這樣計畫行不行

---

先試試當下本機螢幕抓得到圖就可以了

---

記錄成skill當成工具類型的
然後再跟遊戲點擊相關的整理一起
做一個整理的前綴

---

沒有問題
依照 asset grov的做法運作

## 背景 / 問題
TODO『[家用][遊戲點擊] 利用SikuliX截圖+SKL command line讓Claude能主動查看/觸發遊戲畫面』第2點『主動觸發』一直沒有實作驗證過。使用者指出common.py裡的CapturePic函式早已寫好截圖+存檔邏輯,Claude也已經會編輯.sikuli原始碼並用Compress-Archive打包成.skl(見game-sikulix-skl-deploy SKILL),也有現成的.bat範例(ClaudeAllowOnce.bat)可以參照——三塊拼圖都在,只是從沒真的兜起來跑過一次,不確定整條路徑(寫腳本→打包→bat觸發→存檔→Claude讀圖)是否真的走得通。

## 目標
驗證並固化『Claude主動觸發SikuliX截圖、事後讀取結果』這個技巧的完整可重複SOP:包含最小.sikuli範本、打包指令、.bat啟動器寫法(含cd /d地雷)、執行方式(含runsikulix.cmd相對路徑在PowerShell工具下的cwd同步陷阱)、讀圖驗證、測試後清理。讓下次要用這個技巧時可以直接照SOP做,不用重新摸索。

## 非目標
不含『主動觸發』裡會實際點擊/操作遊戲畫面的部分(風險更高,原TODO已標註需要額外的常駐腳本協調機制,不在本次範圍);不含遠端CRD三款遊戲(Nikke/GF2/PokeCard)的驗證,本次只驗證本機桌面/Ankulua情境。

## 設計決策
1) 沿用game-sikulix-skl-deploy既有的Compress-Archive打包手法,不重新發明;2) 沿用common.CapturePic既有的存檔路徑慣例(Ankulua\0AutoLog\Detail),不另建新路徑;3) 一次性測試腳本用完即刪,不留在Sikulix-new/SKL常駐;4) SKILL命名沿用既有game-前綴慣例,跟game-sikulix-skl-deploy同一分類,方便之後遊戲點擊相關SKILL集中辨識;5) 判定為Code-only,不打包Cowork zip,因內容是Bash/PowerShell操作SOP。

## 新功能追加 — 2026-07-25

**使用者原文（逐字保留）**：

我的遊戲點擊有一個讓你自己能夠抓到截圖的方法，就是還沒有處理 CRD 的部分，我想要把這部分補齊。CRD 的部分在 OpenRemote() 可以開啟 CRD，然後 CloseRemote() 可以關閉 CRD，是不是實際可以作用你可以用已經會的截圖來確認

不用停
設計上不影響
我用了一個檔案控制了需要占用螢幕執行的部分
就是這個檔案
<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\RemoteRun_lock.txt
這部份幫我記錄起來看記在 SKILL 哪裡

## 新功能追加 — 2026-07-31

**使用者原文（逐字保留）**：

合 — 新建 game-sikulix-run-validate，順便整理兩個現有 SKILL；好 照這樣執行；screen-capture 移除執行 SOP 章節改為引用 run-validate
