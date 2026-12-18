---
name: project-sikulix-stray-ide-process
description: "RebootV4重啟瑕疵偶爾開出無-r參數的空白SikuliX IDE(1.1.0)搶焦點，導致打包鎖定或點擊失準；含行程特徵偵測指令"
metadata:
  type: project
---

這台機器的 SikuliX IDE 版本是 **1.1.0**（`Sikulix-new\sikulix.jar` 的 manifest：`Main-Class: org.sikuli.ide.SikuliIDE`；jar 內 `Settings/sikulixversion.txt` 寫 `sikulixvused=1.1.0`）。

`RebootV4` 的重啟機制有已知瑕疵（見 [[sikulix-game-automation]]），偶爾觸發時會開出一個**沒帶 `-r <script>.skl` 參數**的空白 SikuliX IDE 視窗，而不是正常帶參數執行對應 `.skl`。行程特徵：`javaw.exe -jar ...\Sikulix-new\sikulix.jar`，命令列裡完全沒有 `-r`。這個空白 IDE 會卡住不動、搶走前景視窗焦點，已知會造成兩種症狀：

- **(a) 打包衝突**：同時間跑 `Compress-Archive` 打包 `.skl` 時，目標 `.py` 報 `being used by another process`
- **(b) 點擊/畫面判斷失準**：同時間跑其他 SikuliX 腳本（例如重現腳本）時，log 出現 `RobotDesktop: checkMousePosition... Mouse actions are blocked generally or by the frontmost application`，後續動作全部跑偏（2026-07-26 debug NIKKE「挑戰」樣板圖過期時，`NikkeCap6` 重現腳本實測踩到 (b)）

**排查捷徑，不用重新從頭懷疑/推理成因**：遇到上述任一症狀，先直接跑
```powershell
Get-CimInstance Win32_Process -Filter "Name='java.exe' or Name='javaw.exe'" | Select-Object ProcessId, CreationDate, CommandLine
```
找**沒有 `-r` 參數**的 `javaw.exe -jar sikulix.jar` 行程，幾乎可以確定就是這個已知問題。

**終止流程**：即使確認是這個已知重複發生的模式，**依然要先問使用者同意才能 `Stop-Process`**——這是使用者明確要求的規則，不因為「已知重複發生」而跳過確認。完整終止+復原（含備份 `.skl` 還原時機）流程見 skill `game-sikulix-template-recapture` §7.1。
