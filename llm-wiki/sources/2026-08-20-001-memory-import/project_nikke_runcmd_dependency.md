---
name: project-nikke-runcmd-dependency
description: "RunCMD 依賴遠端桌面預先開啟的 CMD 視窗；重啟後不自動恢復，導致 nikke_launcher_hmt.exe 連續失敗數小時"
metadata:
  type: project
---

## 問題描述

`utility.RunCMD()` 的實作是「在遠端桌面（ASUS BX303U）上找到 CMD 視窗圖片 `1734311968999.png`，再用 slow_type 打字輸入指令」：

```python
def RunCMD(cmd, idle):
    if (common.pic_click(img("1734311968999.png"), sec=60)):
        common.slow_type(cmd)
        type(Key.ENTER)
    else:
        common.write_log('RunCMD Fail:' + cmd)  # ← CMD 視窗不在就直接跳過
```

**Why:** 遠端機器平常應該有一個 CMD 視窗常駐。但重啟後，CMD 視窗不會自動恢復。

**How to apply:** 當 Nikke log 出現連續 `RunCMD Fail: nikke_launcher_hmt.exe`（每 ~80 秒一次，持續數小時），根因就是這個。`Reboot.bat` 也依賴 RunCMD，因此一旦 CMD 視窗消失，連 RebootRemote 也會連帶失效。

## 觸發場景（2026-08-14 早上）

1. **04:30** `BackTitle_WhileForceBreak` → 觸發 `RebootRemoteByChrome`
2. 重啟後 CMD 視窗沒恢復 → `RunCMD Fail` 從 04:40 持續到 12:01（~7.5 小時）
3. **07:39** `ExitAPP` 進入無限 right-click 迴圈（另一個 bug，已於 2026-08-14 修復）
4. **12:01** CMD 視窗恢復 → `RunCMD` 成功 → NIKKE 重啟，13:57 正常完成

## 已知但未修復

決定暫不修 RunCMD（2026-08-14）。根本修法方向：
- 讓遠端機器開機自動開 CMD 視窗（startup folder）
- 或讓 RunCMD 找不到視窗時用 Win+R 主動開一個

## 診斷 log 關鍵字

| log 訊息 | 意義 |
|---------|------|
| `RunCMD Fail: C:\NIKKE_HMT\Launcher\nikke_launcher_hmt.exe` | CMD 視窗不在 |
| `RunCMD Fail: C:\Tools\Reboot.bat` | RebootRemote 也受影響 |
| `RunCMD cmd: C:\NIKKE_HMT\...` | 成功（CMD 視窗已恢復） |

## 相關連結

- `utility.sikuli/utility.py:105` — RunCMD 實作
- [[project-sikulix-game-automation]] — 系統架構總覽
