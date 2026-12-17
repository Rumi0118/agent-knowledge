# SOP — SikuliX 腳本執行/驗證

> 只保留「情境 C：只跑現役腳本裡的單一函式」，是 game-fix 流程步驟 4 引用的做法（2026-10-18 使用者：「用只跑部分函式那個蒐集跟驗證的方式」）。原情境 A（一次性測試腳本）、情境 B（直接執行 PokeCard）與舊 skill `game-sikulix-run-validate` 於 2026-11-22 依使用者裁示「老skill也要統整到game-fix然後刪除，讓狀況變單純」移除，備份在 `<NAS-SMB>\OldData\skills-retired\`。

## 跑任何 sikulix.jar 的指令一律用 64 位元 java 完整路徑

`<JDK64-DIR>\bin\java.exe`（或走 `SKL\runsikulix.cmd`）。不可用 32 位元 Java：只要腳本 `import org.sikuli`，就會把 32 位元 DLL 解進所有腳本共用的 `%APPDATA%\Sikulix\SikulixLibs_*`，之後全部腳本在啟動階段就失敗（`Can't load IA 32-bit .dll`，exit code 仍是 0）。

- 事故（2026-12-05）：離線圖片比對打了 `java`，Ankulua 排程 13:34–14:15 沒有一輪跑起來。
- 復原：沒有 java 行程時，把 `SikulixLibs_201803080837` 改名挪開（改成不以 `SikulixLibs` 開頭），跑一支只 `print` 的腳本讓它重新解出。
- 復原確認：下一輪排程的腳本 log 出現 `Script start`／`Script done` 才算（排程器的 `finished` 不算，故障時照樣寫）。查哪幾輪空轉：比對 `game-scheduler_*_Log.txt` 的 `Triggered Ankulua` 與 `Ankulua_*_Log.txt` 同時間有沒有紀錄。
- 32 位元 Java 已移除（2026-12-05 使用者裁示「移除 32 位元 Java」）：解除安裝 Java 8 Update 513（含 Auto Updater）；`where java`／`javaw` 只剩 Adoptium 64 位元；`.jar` 雙擊指向 Adoptium `javaw.exe`（解除安裝會把 `.jar` 副檔名鍵一起刪掉，已補在 `HKCU\Software\Classes\.jar`=`jarfile`）。移除前原值：`jarfile`=`"<JAVA32-DIR>\Java\<jre>\bin\javaw.exe" -jar "%1" %*`，PATH 前兩項是 `<JAVA32-DIR>\Common Files\Oracle\Java\java8path`、`javapath`。要還原就重裝 32 位元 Java。移除後第一輪排程（14:34）正常，`SikulixLibs_*` 仍是 x64。

## 情境 C：只跑現役腳本裡的單一函式（解註解切換法，Nikke 已確認）

`Nikke.py` 檔尾 `try:` 後面有一段被註解掉的「單一任務清單」。要只跑某個函式（例如新活動圖剛抓完驗 `MissionSpe()`），不用另建測試腳本、不用跑整支：

```python
try:
    #PVPchampion()
    #BackTitle()
    #Balalink()
    MissionSpe()      # ← 解開想跑的那一行
    #OpenBox2()
    exit(0)           # ← 同時解開這行，跑完該函式就結束，不往下跑完整排程
```

做法：**不改正式檔**。把整個 `Nikke.sikuli` 複製成同層另一個資料夾（例如 `NikkeSingleRun.sikuli`，圖檔要在同資料夾，所以整個複製），只在複本裡把想跑的函式那行與 `exit(0)` 的 `#` 拿掉，從複本跑：`cd SKL` 後 `runsikulix.cmd -r ..\NikkeSingleRun.sikuli`。跑完複本依規則 8(b) 處理，不留在正式環境。（2026-12-07 使用者答 AskUserQuestion「寫進去（建議）」；起因：12-06 單跑開關殘留在正式 Nikke.py，晚間排程整輪空轉，見 game-fix `items/todo-single-run-toggle-left-in-production-file-evening-run-lost-20261206.md`。）
