---
title: game-scheduler：RemoteReboot 重開機要有量測證據、v1.4.4 視窗最小化、排程暫停
date: 2026-12-01
cwd: <CLAUDECODE-ROOT>
topics: [game-scheduler, remotereboot, game-fix, verification]
status: raw
---

## §A 關鍵問題
`/game-fix --all game-scheduler` 與 `/game-log-review game-scheduler`：RemoteReboot（每日 04:00 重開遠端筆電）修好後，使用者要求「真的有確定有確實重開機」才算通過，不接受只憑 log 點擊成功。

## §B 結論・決策・解法
- 2026-11-29 修法：`utility.py` 新增 `RebootRemoteByChromeNew()`（步驟 1 等最多 60 秒、步驟 4/5 沒確認就重試最多 3 輪），`RemoteReboot.py` 已改呼叫它；快照 `libs\archive\utility.py.known-good-before-RebootRemoteByChromeNew-1129`。
- 使用者裁示（2026-11-29）：log 只證明三個點擊成功，不算重開機；要 04:00 實排程通過 item 才能關，之後連續 5 個排程日成功才移除舊函式並正名；「不要假 PASS」。
- 11-29 22:26 單跑＋每 20 秒螢幕截圖、22:50 使用者目視單跑：都沒有遠端開機證據（CloseRemote 關掉 CRD 後只剩 home 桌面）。item 維持未通過。量測版（重開後回登入畫面／運作時間重新計時）尚未寫。
- 12-01 04:05:54 實排程 RemoteReboot 第 0 輪印 XXXX；`Detail\040526_RRNew_a0.png` 顯示當時 CRD 在「連線中…」。
- v1.4.4（2026-12-01 16:29 部署）：`Invoke-Bat` 視窗 Ankulua＝Hidden、其餘 Minimized（原 Normal），因 GF2 console 蓋住 Nikke 的 CRD 畫面（11-20 SimNew、12-01 PVPchampion 失敗）。生效與否待看 18:30 晚間輪 Triggered 後畫面。
- 文件：專案 `project\repeatable\game-automation\game-scheduler\`（`items\todo-remotereboot-0400-step-not-confirmed-1129.md`、`agent\AGENT.md`）。

## §C 長期事實
- 遠端筆電 ASUS-BX303U（<REMOTE-LAPTOP-IP>）ping 與 135／445／3389／5985 皆不通，無法用網路量測開機時間。
- 12-01 22:10:54 排程器被暫停且 23:19 仍暫停；暫停時 04:00 清理與 RemoteReboot 不會跑（item `todo-scheduler-paused-since-2210-1201`）。
- 11-30 有 17 次 orphan lock 警告，來源未歸因（item `todo-orphan-lock-warnings-1130-unattributed`）。

## §D 踩雷
- 只改 `game-scheduler.ps1`（Nikke session 做的）→ 下次 `deploy.ps1` 從 `SKILL.md` 覆蓋 → 改動消失 → 要同步改 `SKILL.md`（源碼本體）再 deploy。
- 以 Monitor（bash）執行 PowerShell 語法 → 被安全檢查擋下 → Monitor 只用 bash 語法（iconv 讀 cp950 log）；scheduler 與各腳本 log 是最新行在最上，看結尾要用 `-TotalCount` 而不是 `-Tail`。
