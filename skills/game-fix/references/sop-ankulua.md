# SOP — Ankulua（少女前線舊版 Lua，ankulua-gf）走 /game-fix

> 本檔只寫流程對照。GF 的事實（路徑、adb 指令、log 位置、改 Lua／建檔的許可）以 `project/repeatable/game-automation/ankulua-gf/agent/AGENT.md` 為準，不在這裡複製。

## SKILL.md 的寫法 → Ankulua 的寫法

| SKILL.md | Ankulua |
|---|---|
| 規則 3 共用檔 `common.py` | `GeneralFunction.lua` |
| 規則 4 動手前載入 | ankulua-gf `agent/AGENT.md`（讀取順序與必檢照該檔） |
| 規則 6 `XxxNew` | 相同；改 Lua 的許可照 game-fix 規則 6 |
| 規則 18 `common.run_flow` | 在新檔案寫 Lua 版 `run_flow`，第一次動到多步驟函式時做（2026-12-04 使用者選「寫 Lua 版」；已實作於 `FlowFunction.lua` 的 `DetectStage`／`RunFlow`，2026-12-06 GF 已用在 GFEquipPowerupNew／GFGetShareDNew） |
| 步驟 0 known-good | `known-good.ps1 -Action snapshot -Script GF` |
| 步驟 4 單跑 | `TestMain.lua`＋`TestRun.lua`，見下節 |
| 抓圖／手動查流程 | `nox_adb`（screencap、`input tap`、裁圖當樣板），指令見 AGENT.md「Nox 觀察管道」 |
| 步驟 6A 重複檢查 | `dup-check.ps1 -Path <X>.lua`（`-Function` 不能用，`--` 註解不會略過） |
| 步驟 7、規則 8(c) | 關遊戲（`GFExitGameStateNew()`）完成後才放鎖 |

## 取鎖／放鎖

用持鎖工具（原因見 AGENT.md「Nox 觀察管道」講鎖的那一行）：

```powershell
& <WORK-SCRIPT>\sikulix-lock-holder\hold-lock.ps1 -Action Acquire
```

```powershell
& <WORK-SCRIPT>\sikulix-lock-holder\hold-lock.ps1 -Action Release
```

- `Acquire` 會排在目前持鎖者後面，放背景跑。
- 2026-12-05 實測：持鎖 6 分鐘經過 08:58、09:03 兩次排程 tick，鎖沒被清掉；放鎖後鎖檔消失、持鎖行程結束。持鎖期間排程 log 可能出現 `WARNING: orphan lock + untracked java.exe. Use Stop button.`，指的就是持鎖行程。
- 查狀態：`-Action Status`。
- `known-good.ps1 -Action restore` 看到鎖會拒絕，要還原先放鎖。

## 單跑（步驟 4）

1. 取鎖。
2. 照 AGENT.md「Nox 觀察管道」的單跑做法跑一次（獨立入口 `TestMain.lua`）。
3. 看到 `TestRun Finished`（此時遊戲已關）後，把 `exeFileName` 切回 `Auto1.lua`。
4. 啟動 Ankulua 恢復正式流程。
5. 放鎖。

- log 只有 `TestRun error:`：關遊戲沒跑，不放鎖（規則 8(c)），改好 `TestRun.lua` 再跑一次。
- 實跑過的路徑（2026-12-08）：正常結束（`TestRun End: success` → `TestRun Finished`）。
