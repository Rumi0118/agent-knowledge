---
title: 桌機資源過載診斷與降負擔決策
date: 2026-08-23
cwd: <CLAUDECODE-ROOT>
topics: [resource-management, windows, nox, home-assistant, claude-sessions]
status: raw
---

## §A 關鍵問題

桌機 RAM 達 96.2%（15.3/15.9 GB），CPU 累積時間偏高，尋找可安全關閉的資源以降低負擔。

## §B 結論・決策・解法

- RAM 96.2%（15.3/15.9 GB），主因是多個 claude processes 合計 ~2 GB + Nox VM + HA VM
- **唯一可立即執行的大動作**：關閉 Claude Code 閒置 session 視窗（當時有 21 個 claude process），預估可釋放 1–1.5 GB RAM
- Nox（遊戲自動化）→ 保留，2026-08-23 正在跑排程
- VirtualBox "Home Assistant" VM → 保留，是唯一 HA 主機，無備援
- emule → 保留，正在下載中
- Chrome Remote Desktop (remoting_host) → 低優先，僅 19 MB，暫不動

## §C 長期事實

- 桌機可用 RAM：15.9 GB（Windows 顯示值）
- **Home Assistant 唯一主機為這台桌機上的 VirtualBox VM**，UUID `a7508f1d-f989-4742-8d15-dcbcfdbc7975`，無 NAS 或其他備援 — 不可隨意關機
- Nox 為遊戲自動化主力；NoxVMHandle CPU 累積時間高（212K 秒）屬正常長期累積，非即時高峰
- SikuliX (java process) 為 Nox 配合工具，Nox 開著時 java 通常也會在
- 21 個 claude process 同時存在是常見的記憶體殺手，定期關閉舊 session 是維護習慣

## §D 踩雷

（本次無踩雷）
