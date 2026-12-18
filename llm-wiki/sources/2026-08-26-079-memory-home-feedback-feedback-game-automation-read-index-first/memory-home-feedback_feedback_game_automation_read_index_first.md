---
name: feedback-feedback-game-automation-read-index-first
description: "遊戲自動化任務前必須先讀 game-sikulix-index skill，不得自行推斷系統架構"
metadata:
  type: feedback
---

遊戲自動化任務開始前必須先讀 game-sikulix-index skill，不得自行推斷系統架構。

**Why:** 2026-08-24/25 session 因未先讀 game-sikulix-index skill，走錯 RebootV4 路線（RebootV4 根本沒在跑）、誤解 SemaPHOnE 為 SAPHOME 函式名稱、浪費大量 token 在確認方向上，最終才找到真正的根因（PokeCard.py 少了 `Semaphore("wait")`）。

**How to apply:** 任何涉及 game automation 系統的任務（Nikke.py / GF2.py / PokeCard.py / GF.py / common.py / RebootV4.py / game-scheduler.ps1），第一步必須：`Skill("game-sikulix-index")`。唯一豁免：使用者明確說「不用讀 skill」。
