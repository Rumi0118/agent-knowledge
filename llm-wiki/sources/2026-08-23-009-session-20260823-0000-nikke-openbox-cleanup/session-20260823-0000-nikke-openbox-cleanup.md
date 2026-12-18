---
title: Nikke.py OpenBox 舊版清除 + NikkeCheck.sikuli 入庫
date: 2026-08-23
cwd: <CLAUDECODE-ROOT>
topics: [nikke, sikulix, game-automation, dead-code]
status: raw
---

## §A 關鍵問題

OpenBox2() 確認運作正常後，移除舊版 OpenBox() / OpenBoxItem()（死碼），並將 NikkeCheck.sikuli 一同提交入庫。

---

## §B 結論・決策・解法

**死碼清除（2026-08-23）**
- 刪除 `OpenBoxItem()` + `OpenBox()` 共約 87 行死碼
- 刪除分隔 comment `# --- 優化版本（試用中，原版保留）---`
- 清掉測試區塊中的 `#OpenBox()` 殘留行
- `#OpenBox2()` 保留（仍是合法的手動測試捷徑）
- commit `6fae35a` → push GitHub + NAS 均成功

**NikkeCheck.sikuli 入庫（2026-08-23，同一個 commit）**
- 路徑：`D:\...\Sikulix-new\NikkeCheck.sikuli\NikkeCheck.py`
- 本次 commit 才正式納入 game-automation git（上個 session 2026-08-21 建立但未 commit）

**驗證方式**
- `grep OpenBox Nikke.py` 結果：只剩 `OpenBoxEnter / OpenBoxItem2 / OpenBox2`，無舊版殘留

---

## §C 長期事實

**OpenBox 演進時間軸**
- `OpenBox()` + `OpenBoxItem()`：原版，每個 item 都先做 `while True` 回首頁再進入物品頁，導航重複、慢
- `OpenBoxEnter()`：共用導航函式，先用 `exists()` 確認是否已在物品頁，不重複導航
- `OpenBoxItem2()` + `OpenBox2()`：優化版，呼叫 `OpenBoxEnter()` 取代原本的 while-loop 導航，加入 SSR confirm 處理
- 2026-08-21 OpenBox2() 上線（line 1392 生產呼叫），2026-08-23 刪除舊版

**git add 紀律**
- game-automation working-tree 是活的 Dropbox 資料夾，`git status` 常有 GF2/PokeCard/utility 等不相關異動
- 一律只 add 這次任務改到的檔案，不用 `git add -A`

**掃描進行中（未完成）**
- 使用者要求掃描 Nikke.py + GF2.py 找更多類似加速機會並加到 TODO
- 本 session 因 /wiki-save 中斷，掃描尚未完成，下次繼續

