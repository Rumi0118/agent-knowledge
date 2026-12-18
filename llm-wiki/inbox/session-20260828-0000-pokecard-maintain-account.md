---
title: PokeCard 新增 MaintainAccount() 便利函式
date: 2026-08-28
cwd: <CLAUDECODE-ROOT>
topics: [pokecard, sikulix, game-automation, account-management]
status: raw
---

## §A 關鍵問題

在 PokeCard.py 新增一個 maintain 用便利函式，可指定帳號（1 或 2）開啟遊戲並回到 title 畫面，供手動維護使用。

## §B 結論・決策・解法

- 新增 `MaintainAccount(account="account1")` 函式於 PokeCard.py（commit `de1c2ed`，2026-08-28）
  - 只把指定帳號的 `enable` 設 `True`，其他全 `False`
  - 呼叫 `EnterGame()` → 內部走 `RunningCheck()` → `utility.OpenRemote()` → 確認視窗
  - loop `BackTitle(acc)` 直到回到 title（每次 `sleep(2)`）
  - BackTitle 本身的 15 分鐘 timeout、RebootRemote 保護機制照常作用
- main 區塊 daily_reward-done branch 改呼叫 `MaintainAccount("account1")`，`RunPool()` 改為 comment
- pool_target 同一 commit 換成 `1787660119394.png`
- pool_team_check/select 由使用者自改為 `1781165154830.png` / `1781165124543.png`（IDE 端修改）

用法：
```python
MaintainAccount("account1")   # 開 account1 並回到 title
MaintainAccount("account2")   # 開 account2 並回到 title
MaintainAccount()             # 預設 account1
```

## §C 長期事實

- PokeCard.py 路徑：`<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\PokeCard.sikuli\PokeCard.py`
- git commit 只 stage 本次 PokeCard 相關檔案（PokeCard.py、PokeCard.html、新圖），其他遊戲改動不碰
- PokeCard git add 範例：`git add PokeCard.sikuli/PokeCard.py PokeCard.sikuli/PokeCard.html PokeCard.sikuli/<新圖>.png`

## §D 踩雷

- 觸發條件：Claude 用 Edit 工具改了 PokeCard.py 後，使用者在 SikuliX IDE 端存檔
  → 現象：Claude 剛加的函式被覆蓋（IDE 從自己的緩存版本存出，未包含 Claude 的磁碟改動）
  → 修法：IDE 存檔前須讓 IDE 從磁碟重新 reload 檔案；若已覆蓋，Claude 需再 Edit 補回
