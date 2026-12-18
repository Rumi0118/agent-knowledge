# PURPOSE

## 使用者原文（逐字保留）

1) 這邊會想要你幫我調整 Nikke 的腳本 他裡面有 MissionSpe() 的部分是跑一些限時的活動 所以會需要根據每次活動不同的畫面重新截圖才有辦法成功點擊（並貼出原本9個變數程式碼區塊：MissionSpeEndDate/MissionSpe/MissionSpeIcon/MissionSpeEnterPage/MissionSpeMission/MissionSpeMissionEnter/MissionSpeMissionRepeat/MissionSpeChallenge/MissionSpeDailyGet/MissionSpeDailyGetCheck）

2) 然後這個修正流程內容經驗會需要你做成 SKILL 因為 NIKKE 和 GF2 都是會有一樣的情況一樣的設計 會重複用到

3) 等待的時間先幫我把前面運作的經驗寫成skill，內容詳細一點，要sonnet看得懂，後面的部分我們再用更新補上去

4) Icon範圍太大了 會點到主線任務的進入 要限縮在活動的區塊 像這次就是在紫色區域內 然後挑戰也太大了 上面超出格子了 會隨機點擊圖內區域點到框框外就沒作用了 所以剛剛才特別跟你說會在圖內隨機點擊

5) 把後續的經驗更新到skill上，要sonnet能懂的詳細程度

## 背景 / 問題

Nikke.py 的 MissionSpe() 處理限時活動，活動每次改版畫面全換，原本寫死的樣板圖片會比對失敗。第一次做這件事沒有 SOP，整個過程土法煉鋼（不能直接跑 Nikke.py、要手動複製函式、要摸索裁圖精度、中途還撞到 Dropbox 檔案鎖+RebootV4 卡住兩次）。NIKKE 重複會遇到，值得固化。

## 目標

讓下次 NIKKE 遇到活動改版時，有一份可以直接照做、不用重新摸索的 SOP，包含這次踩過的坑（裁圖精度、檔案鎖排查）都要記進去。

## 非目標

不含 GF2 的實際踩點（GF2 對應函式名稱/畫面還沒探勘；GF2 限時活動改版屬於本 SKILL 範圍外，另立獨立 SKILL 處理）。

## 設計決策

偵察腳本用固定座標土法煉鋼、正式程式碼一定要換成 pic_click+裁圖樣板（範圍內隨機點擊）；裁圖必須貼齊實際可點擊邊界，不能只求看起來包住文字就好。
改名原因（v0.4.0）：原名 game-sikulix-limited-event-recapture 暗示 GF2 也適用，實際上 SKILL 內容從初版起都以 Nikke MissionSpe() 為唯一實戰案例；改名消除歧義，Nikke 專用正名。
