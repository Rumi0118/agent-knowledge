---
name: game-log-bridge
description: 遊戲自動化腳本的 log 三層封存架構管理——Dropbox（即時寫入）→ R:（NAS Dropbox 同步根，/MIR 鏡像）→ NAS（≥1天歸檔）；Dropbox 容量快滿、log 未封存到 NAS、R: 鏡像異常、修改 push-log.ps1/pull-scripts.ps1、Task Scheduler 任務出問題時使用。
license: MIT
metadata:
  hermes:
    tags: [game-automation, log, dropbox, nas, task-scheduler, robocopy]
    category: dev
    related_skills: [game-sikulix-skl-deploy, game-sikulix-index]
version: v1.0.0
---

## Loading

When this asset is loaded, before doing any work:

1. Read `README.md` to confirm what "done" looks like.
2. If the current task conflicts with README, stop and clarify with the user before proceeding.

This block runs at load time — it is the self-check that binds every session to README before any action is taken.

---

> 2026-11-27 B10 已整併：封存只由 game-scheduler `Invoke-SyncAndArchive` 負責；`push-log.ps1` 只剩 `/MIR`；`GameLogBridge_Pull` 已停用。

# game-log-bridge

## 三層 log 架構

| 層 | 路徑 | 目的 | 操作 |
|---|---|---|---|
| 1 Dropbox | `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog{/Detail}` | SikuliX 即時寫入；當日 log 留此供遠端瀏覽 | 腳本直接寫，不動 |
| 2 R: 鏡像 | `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog`（NAS Dropbox 實際同步根；DropboxRealSync 已於 2026-08-21 刪除） | /MIR 鏡像，今日 log 離家可看 | push-log.ps1 /MIR |
| 3 NAS | `<NAS-SMB>\OldData\00 Old Game Log\Record{/Detail}` | ≥1 天舊檔歸檔，釋放 Dropbox 空間 | game-scheduler `Invoke-SyncAndArchive`（/MINAGE:1 複製後刪本機）|

## push-log.ps1 執行邏輯

路徑：`<WORK-SCRIPT>\dropbox-game-bridge\push-log.ps1`

執行內容（只剩一步）：

```powershell
$src     = "<DROPBOX-ROOT>\Game\Ankulua\0AutoLog"
$dst     = "<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog"
$logFile = "<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\push-log_run.log"

# 1. 鏡像（MIR）— 同步到 R:
robocopy $src $dst /MIR /MT:2 /R:1 /W:2 /NFL /NDL /NP /NJH /NJS "/LOG+:$logFile"

# （NAS 封存已移交 Invoke-SyncAndArchive，push-log 不再處理）
```

封存邏輯在 `game-scheduler.ps1` 的 `Invoke-SyncAndArchive`（Detail 先於主目錄、`/MINAGE:1`、複製到 NAS 後才刪本機）。

## ⛔ 禁止事項

- **封存不能移除 `/MINAGE:1`**（在 `Invoke-SyncAndArchive`）：今日 log 必須留在 Dropbox。
- 不動 `GF2.py`/`Nikke.py` 的 Dropbox.exe 啟動行（屬獨立 Dropbox TODO，本 SKILL 範圍外）。

## Task Scheduler 任務

| 任務名稱 | 觸發週期 | 執行腳本 |
|---|---|---|
| `GameLogBridge_Push` | 每 10 分鐘 | `push-log.ps1` |
| `GameLogBridge_Pull` | **已停用（2026-11-27）** | `pull-scripts.ps1`（檔案保留） |

查看任務狀態（PowerShell）：
```powershell
Get-ScheduledTask -TaskName "GameLogBridge_Push" | Select-Object TaskName, State, LastRunTime, LastTaskResult
Get-ScheduledTask -TaskName "GameLogBridge_Pull" | Select-Object TaskName, State, LastRunTime, LastTaskResult
```

## pull-scripts.ps1 設計

路徑：`<WORK-SCRIPT>\dropbox-game-bridge\pull-scripts.ps1`

腳本從 Dropbox 單向拉取遊戲腳本（`.py`/`.sikuli`），**排除 0AutoLog 資料夾**防止 log 被誤拉：
```
robocopy $dropboxScripts $localScripts /MIR /XD 0AutoLog ...
```

## log 檔實時監控注意事項（重要）

`common.py:write_to_file` 每次寫 log 都用 `open(File, 'w')` **整檔重寫**（把新訊息
prepend 到頂端）。這造成幾個非直覺的行為：

- **檔案「最新在上」**：`head -N` 讀最近 N 筆，不是 `tail -N`
- **`tail -F` 會爆量**：檔案每次寫入 = 整檔被視為新內容 → `tail -F` 誤判為新檔重播
  全部內容 → 一秒可能觸發數十個「新事件」通知，甚至讓事件觸發的 downstream 動作
  （如自動截圖）連環誤觸

若要對遊戲 log 做**即時事件監控**（例：偵測某訊號出現就截圖 / 上報），改用
poll pattern：

```bash
: > "$SEEN"   # dedup 檔
POLL=8
while true; do
  # 最新 N 筆（write_to_file prepend → 頂端是最新）
  head -n 40 "$LOG_FILE" | grep -E "$FILTER" | while IFS= read -r line; do
    if ! grep -qxF "$line" "$SEEN"; then
      echo "$line" >> "$SEEN"
      # ── 這裡放你要對「新出現的匹配 line」執行的動作 ──
    fi
  done
  # bound SEEN 避免無限成長
  if [ $(wc -l < "$SEEN") -gt 500 ]; then
    tail -n 250 "$SEEN" > "$SEEN.tmp" && mv "$SEEN.tmp" "$SEEN"
  fi
  sleep $POLL
done
```

要點：
- **dedup by full line content**（不是 by timestamp）——log 秒級時戳 + prepend 特性
  下，剛好會有幾筆完全相同的 line 反覆出現在 head-N 範圍內
- `head -n <N>` 的 N 設 30-40 通常夠：小於 poll 週期內能寫的 log 量、又大到不會漏
  短時間內連續多筆
- **不要對每筆匹配 emit 都同步做重活**（例如同步截圖）——用 `( ... ) &` 背景化，
  避免 poll 卡住漏後續事件

## 故障排查

### Dropbox 容量快滿（NAS 封存沒跑）

1. 確認 `GameLogBridge_Push` 任務狀態：
   ```powershell
   Get-ScheduledTask -TaskName "GameLogBridge_Push" | Select-Object State, LastRunTime, LastTaskResult
   ```
2. 確認 NAS 可達：
   ```powershell
   Test-Path "<NAS-SMB>\OldData\00 Old Game Log\Record"
   ```
   - 回傳 `False` → NAS 斷線，排查 NAS 電源/網路
   - 回傳 `True` → 手動跑一次 `push-log.ps1`，看 `push-log_run.log` 輸出
3. 看 log：
   ```powershell
   Get-Content "<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\push-log_run.log" -Tail 50
   ```

### R: 鏡像 舊檔堆積

症狀：<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog 裡有很多舊 log 檔，但 Dropbox 本體空間仍未釋放。

原因：/MIR 沒有正常執行（Task 停用、腳本報錯）。

處理：
1. 查 Task 狀態（同上）
2. 手動執行：
   ```powershell
   & "<WORK-SCRIPT>\dropbox-game-bridge\push-log.ps1"
   ```
3. 確認 robocopy 回傳碼 ≤ 7 為正常（0=無異動，1=有複製，2=額外檔，4=不匹配，7=混合）；≥ 8 為錯誤。

### Task Scheduler 任務停用/失敗

```powershell
# 啟用
Enable-ScheduledTask -TaskName "GameLogBridge_Push"
# 手動觸發
Start-ScheduledTask -TaskName "GameLogBridge_Push"
# 查歷史（需開啟任務歷程記錄）
Get-WinEvent -LogName "Microsoft-Windows-TaskScheduler/Operational" |
    Where-Object { $_.Message -match "GameLogBridge_Push" } |
    Select-Object -First 10 TimeCreated, Message
```

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `README.md` — understand the intended outcome.
2. Check the personal LLM wiki for any prior caveat matching the current task.
3. Use the capabilities listed in this SKILL to reach the outcome.
4. Self-review against `README.md`'s goal-form bullets before declaring done.
5. If a new error or caveat surfaces that future runs should avoid, record it via `/wiki-save` to the personal LLM wiki instead of an asset-local file.
6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
7. Deliver only when the goal bullets are satisfied.
