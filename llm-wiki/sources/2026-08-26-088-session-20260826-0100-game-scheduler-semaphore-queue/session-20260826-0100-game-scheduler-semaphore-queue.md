---
title: game-scheduler semaphore 雙層鎖設計 + Nikke/GF2/Bahamut 排隊修復
date: 2026-08-26
cwd: <CLAUDECODE-ROOT>
topics: [game-scheduler, semaphore, queue, sikulix]
status: raw
---

## §A 關鍵問題

PokeCard 與 Nikke 搶同一個遠端螢幕（ASUS via CRD），且 Nikke/GF2/Bahamut 在排程忙時被靜默跳過（skip）而非排隊等待，導致每日任務可能整天不執行。

---

## §B 結論・決策・解法

### Grilling session 設計決策（2026-08-26）

| 遊戲 | 行為 | 原因 |
|---|---|---|
| Nikke / GF2 / Bahamut | **排隊等待，no timeout** | 每日一次，超時取消 = 今天白費 |
| Ankulua | **skip**（不排隊） | 每 5 分鐘有機會，跳幾輪無所謂 |
| PokeCard | **pending 機制**（tray click） | manual-only，已在前次 session 實作 |

### SKILL.md 四處修改（deploy 完成 PID=12228）

1. **`Invoke-Bat`**：新增 deferred 邏輯
   - 不同遊戲已 pending → log `$name deferred: $($PendingGame) already pending`，不覆蓋 slot
   - 同一遊戲重複呼叫 → 靜默 no-op（不重設 PendingQueuedAt）
2. **`pendingTimer`**：移除 10 分鐘 timeout（無限等待至 semaphore 空閒）
3. **`Invoke-Tick`**：Nikke/GF2/Bahamut 改為直接呼叫 `Invoke-Bat`（移除 `if (Test-SemFree) ... else skip` 判斷）
4. **`Update-TrayMenu`**：新增 PendingGame 顯示（tray 顯示 `[Nikke 排隊]`）
5. **注釋修正**：行 24-29「scheduler 獨佔鎖，wait/lock/release 已移除」→「雙層鎖，Python 持有鎖生命週期，scheduler 補償清殘留」

### common.py Semaphore() 實作（2026-08-26 確認）

```python
def Semaphore(semaphore_file, action="exists"):
    # action="wait": while os.path.exists(file): time.sleep(60)  # 無 timeout
    # action="lock": open(file, 'w').write("lock")
    # action="release": os.remove(file) if exists
```

- `wait`：每 **60 秒** poll，無 timeout，純阻塞
- `lock`：建立 lock file（覆蓋寫入「lock」）
- `release`：刪除 lock file

### bat → SikuliX 呼叫方式

`PokeCard.bat` → `runsikulix.cmd` → `java -jar sikulix.jar`：全程**同步呼叫**，無 `start`。cmd.exe lifetime = SikuliX lifetime → scheduler `$proc.HasExited` 正確反映 SikuliX 是否結束。

---

## §C 長期事實

- **Semaphore 雙層鎖架構**：見 [[Game Automation System]] wiki 及 memory `project-game-scheduler-semaphore-design`
  - Script 層：Python wait→lock→release（主控）
  - Scheduler 層：Watch-RunningProcess 清殘留鎖；Stop-GameScripts 強制清（補償）
- **単一 pending slot**：`$script:PendingGame` 單一變數，同一遊戲重複 no-op，不同遊戲 log deferred
- **game-scheduler 排查順序**：SKILL.md → bat（有無 `start`）→ common.py → log（先讀 log 易誤判）
- **SKILL.md 路徑**：`<DROPBOX-ROOT>\Game\game-scheduler\SKILL.md`

---

## §D 踩雷

- **先讀 log 就下斷論** → 多次被使用者指出結論錯誤（log 顯示 Nikke 在 21:05 取得 semaphore 但 PokeCard log 仍有 21:08 記錄，誤以為同時運行；實為 PokeCard 釋放後 Nikke 接手，PokeCard 另一輪重新啟動）→ 正確排查順序：SKILL.md → bat → common.py → log
- **「wait/lock/release 呼叫已移除」舊注釋** → SKILL.md 第 29 行原本寫「game script 端移除 wait/lock/release 呼叫」，但 PokeCard.py / Nikke.py 實際上仍保有這些呼叫 → 導致誤判 "scheduler 是唯一管理者"，本次修正注釋為「雙層共管」
