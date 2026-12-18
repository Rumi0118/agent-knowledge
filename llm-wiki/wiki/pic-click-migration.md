---
title: Pic Click Migration
type: summary
tags: [game, sikulix, refactor, migration, decision-history]
created: 2026-08-26
updated: 2026-08-26
sources:
  - sources/2026-08-26-028-memory-home-project-sikulix-game-automation/memory-home-project_sikulix_game_automation.md
status: active
---

## Thesis

2026-07-20 一天之內，把 `common.py` 裡舊一代的 8 個點擊輔助函式全數退役，366 處呼叫遷移成統一入口 `pic_click()`。實際規模因為「本地重複定義」問題比原掃描估計大得多（Nikke.py 從 23 處變成 226 處）。遷移分 7 階段 A~G 執行，全數完成，`pic_click` 成為唯一點擊入口。

## Evidence

### 兩代函式並存的起點

**新一代 `pic_click()`**：統一點擊函式，`find`/`exist`/`while` 方法找到與沒找到都會寫 log（`while` 模式「一次都沒找到」的缺口於 2026-07-20 補上，detail 層級）。

完整簽名（`common.py:212`）：
```python
pic_click(pic, sec=0, method="exist", random_click=True, region=None,
          max_click=10, delay=None, similarity=None, click_away=False,
          return_count=False)
```

2026-07-20 新增兩個模式擴充多匹配能力：
- `method="find_all"`——`findAll` 包裝，不點擊，回傳 match list，或 `return_count=True` 時回傳數量
- `method="click_all"`——找出全部符合的圖依序點擊一輪，預設間隔 1 秒

這兩個是為了取代 `safe_find_all`/`safe_click_all`。語意是「一次找／點所有符合的圖」，跟 `pic_click` 原本「找一個／點一個」不同，無法直接套代，所以擴充 `pic_click` 本身而非另外保留。

**舊一代**（`ExistClick`、`WaitClick`、`WhileClick`、`ExistClickRandom`、`WaitClickRandom`、`WhileClickRandom`、`safe_find_all`、`safe_click_all`）：決定直接棄用，不投資改善其 log。

### 全專案掃描結果（2026-07-20，排除純註解行）

366 處舊函式呼叫，分布 10 個檔案。

依函式：

| 函式 | 次數 |
|---|---|
| `WaitClickRandom` | 235 |
| `ExistClickRandom` | 87 |
| `WaitClick` | 35 |
| `safe_find_all` / `safe_click_all` | 5 + 5 |
| `ExistClick` | 3 |
| `WhileClickRandom` | 1 |
| `WhileClick` | 0（純死碼）|

依檔案：`SevenKnightsReBirth.sikuli/SevenKnightsReBirth.py`(131, 非現役)、`GF2.sikuli/GF2.py`(115, **現役**)、`SevenKnight.py`(53, 非現役)、`Nikke.py`(23, **現役**)、`GF2.sikuli/SevenKnightsReBirth.py`(21, 疑似殘留副本)、`GF.py`(13, 已被 GF2 取代)、`RebootV4.sikuli/RebootV4.py`(9, **現役監測核心**)、`PokeCard.py`(4, **現役**開發中)、`Nikke.sikuli/RebootV4.py`(1, 疑似殘留副本)、`utility.py`(1)。

遷移拆成 7 個風險分階段（TODO.md 裡 `[遷移階段A~G]`），依「死碼→低量函式→非現役檔案→現役小檔→現役大檔」排序，現役的 `GF2.py`（佔全部呼叫 31%）放最後。

### ⚠️ 本地重複定義問題（階段 A 發現，最關鍵）

`Nikke.sikuli/Nikke.py`、`Nikke.sikuli/RebootV4.py`、`Nikke.sikuli/Nikke_Rumi_1813R_Nov-16-033136-2024_Conflict.py`、`GF2.sikuli/SevenKnightsReBirth.py` 這幾個檔案**自己在地重複定義了** `ExistClickRandom`/`WaitClickRandom`（Nikke.py 還多了 `WhileClickRandom`），根本沒呼叫 common lib。

`Nikke.py` 內還**重複定義了兩次 `WaitClickRandom`**，Python 只認最後一個——屬於潛藏舊 bug。

影響：掃描範圍不能只看 `common.函式名` 的呼叫次數，還要包含這些本地重複定義函式本身＋呼叫它們的次數。真實工作量遠大於原估。

### 階段 F：Nikke.py（226 處，10 倍於原估）

原掃描只算 `common.X` 前綴呼叫，Nikke.py 顯示 23 次。實際掃描後，光是 bare 呼叫（不透過 common 前綴）就有 **207 次**，真實規模 **226 處**。

使用者決定不走「本地函式改寫成 pic_click 薄包裝」的省事捷徑，而是 **229 處全部直接改寫成 `common.pic_click(...)`**，不留任何本地別名或中間層。

**技術做法**：這台機器沒有真的 Python 環境（`python` 指向 Windows Store 假 stub，只有 Blender 內建一份不適用），改用 **PowerShell 寫一個括號／字串感知的掃描器**（不是天真 regex）：

- 逐字元掃描找出呼叫的括號起訖，正確處理 `Pattern("x.png").targetOffset(1,2)` 這種巢狀括號當第一參數的狀況
- 在頂層逗號切分參數
- 分兩輪處理，因為**兩種呼叫語法看起來像同一支函式，但底層實作行為不同**：
  - bare 呼叫（本地版本行為：`click` + `sleep(2)` + 額外點 `(100,100)`）→ `delay=2, click_away=True`
  - `common.` 前綴呼叫（共用版本：`sleep(3)`、沒有額外點擊）→ `delay=3`，無 `click_away`
- 套用前逐一驗證：行數前後一致（確認沒有多行呼叫被誤判）、19 處 line-targeted 修改前逐行比對原文字完全吻合才動手，不吻合就丟例外中止，不猜

**這是這次最容易出錯、也最重要的細節**——migrate 時參數不能套同一組。

過程中順手封存 `Nikke_Rumi_1813R_Nov-16-033136-2024_Conflict.py`（檔名是典型 Dropbox 同步衝突留下的複本），確認零引用後封存。

commit `2f6bbfb`、`99283af`。

### 階段 G：GF2.py（120 處）

好消息：GF2.py **沒有**本地重複定義問題，全部呼叫都走 `common.` 前綴，直接沿用階段 F 那支掃描器（regex 改成專找 `common.` 前綴、參數對應改成共用版本行為）。

- `common.ExistClickRandom`(34) + `common.WaitClickRandom`(78) → `method="exist"/"wait", delay=3`
- `common.WaitClick`(8) → `method="wait", random_click=False`
- 實際 120 處（比原估 115 略多）

**抓到的潛藏 bug**：第 596 行有一處裸呼叫 `WaitClickRandom(...)`，完全沒有 `common.` 前綴，GF2.py 也沒有本地定義或 `from common import *`——這個 code path 若被觸發會直接 `NameError`。已一併修正遷移，等同順手修好一個從沒被抓到的舊 bug。

commit `1f8f9e6`。

**⚠️ 踩到的陷阱（下次操作 GF2.py 要記住）**：`GF2.py` 檔案最下面「今天要跑哪個任務」的區塊（`BackTitle()`/`LimitEvent()`/`exit(0)` 等），是使用者手動用註解切換控制執行哪個任務，**不是固定不變的**。因為這是 GF2.py 第一次被 commit（之前都因為「活著在跑會一直變動」被排除），`git diff` 比對基準是好幾小時前的最初備份 commit，會顯示這段「改變了」——**這是正常的，不是資料遺失或誤蓋**。之後再看到這段顯示 diff，先確認是不是使用者自己在切換，不要誤判成錯誤自己嘗試修正。

### 階段 C 補做：GF.py（21 處）

使用者改變主意，決定 `GF.py` 也一起遷移（原本階段 C 排除）。掃描確認跟 GF2.py 一樣沒有本地重複定義，21 處呼叫（`common.WaitClick` 11 + `common.WaitClickRandom` 7 + `common.ExistClickRandom` 3）用同一支掃描器完成。commit `db29061`。

### 意外發現：Nikke.sikuli/RebootV4.py 是殘留稿

做全專案掃描確認 `common.py` 剩餘函式是否還有呼叫者時，發現 `Nikke.sikuli/RebootV4.py`（879 行）也有跟 `Nikke.py` 一樣的本地重複定義問題（`ExistClickRandom` 59 次 + `WaitClickRandom` 116 次裸呼叫，規模與 Nikke.py 本體相當）。

這個檔案有自己的 `common.init_paths(BasePath, "Nikke", reset_hour=4)`，內容跟現役 `RebootV4.sikuli/RebootV4.py` 差異達 1153 行，一度以為是 Nikke 專用的獨立監測腳本、需要同等規模的遷移工程。

**跟使用者確認後，這個檔案其實從未被執行，是殘留／實驗稿**——連同 `.html` 用 `git mv` 封存到 `_archived/residual-copies/`（commit `d380c6b`），省下一大筆工程量。

### 收尾：舊一代全數退役

確認全專案（排除 `_archived/`）已無任何現役呼叫後，`common.py` 裡的 `WaitClick`、`ExistClickRandom`、`WaitClickRandom`、`ExistClickRandomGo` 四個函式定義已刪除（commit `18e730c`）。**舊一代點擊函式全數退役，`pic_click` 是唯一入口。**

### 刪函式後的一次性 crash（當晚驗證）

刪除 4 個舊函式後（20:49 commit），Nikke 的下一輪執行（21:47:32 Start）在 2 分鐘後（21:49:35）撞到：
```
Exception Error: 'module' object has no attribute 'ExistClickRandom'
```
隨即崩潰。

**根因推測**：24hr 常駐的行程在編輯前就已把舊版 `common` 模組載入記憶體，Python/Jython 的 `import` 同一行程只執行一次、不會因檔案變動重新讀取，所以「記憶體裡還是舊版」的行程撞到已刪除的函式就炸了。

**RebootV4 的看門狗機制 2 分鐘內偵測到並自動重啟**（21:51:40），新行程正確讀到新版檔案，之後一路正常運作到 23:43:12 `Nikke_End`，沒有實質影響。

**GF2 後續確認（07-21）**：GF2 當晚 23:48:35 那輪只跑 19 秒就中斷重啟，過程沒有任何 Exception/Traceback，原因不明（可能是正常重啟循環，也可能跟改動有關，證據不足以下定論）；但緊接著 23:48:54 那輪已確認在隔天 01:09:52 正常跑到 `GF2_End`，零錯誤。

Nikke 和 GF2 都已各自驗證過至少一輪完整乾淨的執行。

## 教訓

- **熱編輯 24/7 運作中的共用程式庫（`common.py`）有觸發一次性 crash 的固有風險**。現有看門狗已能自動處理，但下次大範圍 `common.py` 異動後，要主動檢查一輪 log 確認有沒有過渡期 crash，不要只看「最新一輪有沒有跑完」就打包票。
- **「放錯資料夾的殘留副本」在這個專案裡比想像中常見**（SevenKnight 那邊抓到 2 個、RebootV4 殘留稿 1 個）。看到「內容跟現役版本差很多、有自己的 init_paths」不代表就是活的；遇到「看起來像但找不到執行入口」的檔案，優先問使用者確認，不要直接假設要花力氣遷移。
- 掃描估算工作量時，只算 `common.` 前綴呼叫會嚴重低估——必須一併掃本地重複定義。

## Timeline

- 2026-07-20：全專案掃描 366 處；階段 A（死碼刪除）、B（低量函式＋pic_click 擴充 find_all/click_all）、C（部分，GF.py 原本排除）、D（取消，SevenKnight 已封存）、E（RebootV4 監測核心）、F（Nikke.py 226 處）、G（GF2.py 120 處）全數完成
- 2026-07-20 同日後續：GF.py 補做（`db29061`）、RebootV4.py 殘留稿封存（`d380c6b`）、common.py 四函式刪除（`18e730c`）
- 2026-07-20 21:49：Nikke 一次性 crash，watchdog 2 分鐘內自動復原
- 2026-07-21：GF2 驗證乾淨完整跑完，遷移判定穩定

## Relationships

- 屬於：[[Game Automation System]]
- 相關：[[Dropbox Sync Layer]]

## Sources

- sources/2026-08-26-028-memory-home-project-sikulix-game-automation/memory-home-project_sikulix_game_automation.md
