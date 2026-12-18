---
title: PokeCard folder mode 下驗證修復生效要核對 process 啟動時間，不能只看有沒有再出錯
date: 2026-09-15
cwd: <CLAUDECODE-ROOT>
topics: [pokecard, sikulix, o3-verification, folder-mode]
status: raw
---

## §A 關鍵問題

驗證 PokeCard 跨帳號飢餓修復（commit `84489fd`）是否已被真實排程執行到時，
如何避免把「這輪process剛好沒逾時」誤判成「修復已生效」。

## §B 結論・決策・解法

- 檢查 `PokeCard_2026-09-14_Log.txt`：process 於 `15:20:43` 啟動，跑到
  `22:59:27` 乾淨結束（多輪 `RunPool` 交替），但這個 process 的啟動時間
  **早於**修復 commit `84489fd`（`2026-09-14 17:46:54`）——PokeCard.py 是
  folder mode，需要 process **重啟**才會載入新 code，這整輪跑的是修復前
  的舊版本，不能拿來當 O3 驗證證據，即使全程沒再出現先前已知的逾時訊息。
- 已誠實記錄於 `project/repeatable/game-automation/pokecard/runtime/
  RESUME.md`（commit `f9da652`），O3 維持 RED，等下一次真正重啟的 process。
- 相關 Contract：`plans/pokecard-friendclick-cross-account-starvation-root
  -fix/pokecard-friendclick-cross-account-starvation-root-fix.md`（O1+O2
  已 GREEN，O2 修法細節見該檔案 F1-F11／O2 Evidence）。

## §C 長期事實

- PokeCard.py 是 folder mode 執行：**任何程式碼改動都需要 SikuliX process
  重啟才會生效**，光是修改 `.py` 檔案本身不會影響正在跑的 process。
- 判斷「目前這輪 log 是不是跑新 code」的方法：找這一輪連續紀錄段落
  **最早**的時間戳（通常在 `RemoteRun_lock.txt wait.`／`Semaphore
  released. Proceeding with execution.` 附近，因為 log 是反向時間序，
  最早的時間戳會落在該段落的**最底部**），拿這個時間戳跟目標 commit
  的 commit time（`git log -1 --format=%ai <hash>`）比較，commit 時間
  必須早於 process 啟動時間，否則這輪就是跑舊 code。
- `RemoteRun_lock.txt created` **不是** process 重啟的標記，只是 CRD
  open/close 的 semaphore periodic acquisition——同一個 process 運行
  期間可以出現好幾次，不能拿來判斷「process 有沒有重開」。

## §D 踩雷

**觸發條件**：process 跑完一輪、log 顯示全程沒有再出現先前已知的逾時
訊息 → **現象**：容易直覺誤判成「這代表新部署的修復生效了」，急著宣告
O3 GREEN → **修法**：先核對這個 process 這一輪連續紀錄**最早**的時間戳
（不是 log 檔案的 mtime，是 log 內容裡這一輪的實際起始時間），是否**晚於**
目標修復的 commit 時間；folder mode 下沒有真正重啟過，即使表面上「這輪
沒出問題」也完全不能當作修復生效的證據，必須誠實維持 O3 RED 等下一次
真正重啟的 process。
