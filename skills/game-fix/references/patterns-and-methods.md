---
name: project-sikulix-maintain-method-spec
description: "跨腳本維護方法論（有使用者原話者）：程式碼註解紀律、圖片點擊精準度優先、預期出現的畫面用 pic_click method=find、同時出現的多個症狀分開記錄。"
metadata:
  type: project-spec
---

# sikulix-maintain-method — 維護方法論

> 2026-11-22 使用者答「搬到專案記錄（建議）」：方法論 2／7／8 與 Pattern 1／2／觀察（agent 自 2026-09 PokeCard 案例整理，非使用者原話）已搬到 game-fix 專案 `runtime/PROCESS_LOG.md`；本檔只留有使用者原話的方法論 1／3／4／5（編號沿用）。

## 目錄

1. 方法論 1：程式碼非必要不留註解
3. 方法論 3：優先修圖片點擊精準度，不要預設用延長 timeout 當修法
4. 方法論 4：預期會出現的畫面確認用 `common.pic_click(pic, method="find")`
5. 方法論 5：同時出現的多個症狀，分開記錄成獨立項目

---

# 方法論

## 方法論 1：程式碼非必要不留註解

使用者原話（2026-11-22）：「程式碼非必要不留註解；你有需要程式碼說明的話記錄在遊戲專案裡面」。需要說明的內容寫進該遊戲專案的記錄，不寫進程式碼。

---


## 方法論 3：優先修圖片點擊精準度，不要預設用延長 timeout 當修法（2026-09-17，使用者明確裁示）

### 使用者原話（2026-09-17）

> 「POKECARD 我看了一下，加了一大堆 TIMEOUT，那只是讓程式不要卡住，對於實際運作的精準度完全沒有幫助。我希望之後不要繼續往這個方向發展，而是要讓他圖片點擊更精準更確實，才會真的順暢省時間。」

---

## 方法論 4：預期會出現的畫面確認用 `common.pic_click(pic, method="find")`，不確定會不會出現的用裸 `region.exists()`（2026-09-17，使用者明確裁示）

### 使用者原話（2026-09-17）

先給出具體範例，要求把 PokeCard `PersonalEnterSelfPVP()` 的 `Enter_PVP` FLOW 步驟從：

```python
{
    "name": "Enter_PVP",
    "check": lambda: bool(region.exists("pvp_private_pvp_btn.png", 0)),
    "action": lambda:
        common.pic_click("pvp_others_battle_btn.png", region=region)
        and region.exists("pvp_private_pvp_btn.png", 90),
},
```

改成：

```python
{
    "name": "Enter_PVP",
    "check": lambda: bool(region.exists("pvp_private_pvp_btn.png", 0)),
    "action": lambda:
        common.pic_click("pvp_others_battle_btn.png", region=region)
        and common.pic_click("pvp_private_pvp_btn.png", region=region, sec=90, method="find"),
},
```


理由原話：「這樣子他沒有等到下一張圖就會自動截圖，方便判斷出了什麼狀況。」隨後補充判斷準則原話：「**預期要出現的 exists 用 `common.pic_click(Pic, method="find")`，不知道會不會出現的 exists 再用 `region.exists`**。」


### 判斷準則（使用者原話，逐字收錄）

**預期要出現的 `exists` 用 `common.pic_click(Pic, method="find")`；不知道會不會出現的 `exists` 再用 `region.exists`。**



---

## 方法論 5：同時間出現的多個症狀，分開記錄成獨立項目，不要編成單一因果故事（2026-09-20，使用者明確裁示）

### 使用者原話

一晚之內PokeCard連續出現「`RunSelfPVP(5)`後無條件`RebootRemote()`重開機」跟「account1卡在全螢幕強制廣告」兩個症狀，我在對話裡把兩者兜在一起，還提出一個「逾時→重開機→daily_reward沒鎖上→下次process重啟又整套重跑→又逾時→又重開機」的連鎖推論。使用者直接打斷：

> 你不要把事情全部都兜再一起處理，根本理不清楚。把它分開歸類存成item處理。無條件重開機當一個問題，強制廣告沒點算一個問題，各自把它分開。重新整理專案裡面的待辦把它照這樣分類。


