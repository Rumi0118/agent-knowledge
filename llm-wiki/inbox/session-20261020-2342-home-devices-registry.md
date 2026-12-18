---
title: home-devices 登記更新（掃地機／冷氣／電視／音響／路由器／MBP／螢幕）與 HBO Max 卡頓、USB-C 選線討論
date: 2026-10-20
cwd: <CLAUDECODE-ROOT>
topics: [home-devices, home-assistant, network, display, hvac]
status: raw
---

## §A 關鍵問題

把使用者陸續提供的家用設備資訊登記進 `home-devices` 專案（單一真相來源），並順帶處理電視 HBO Max 卡頓、冷氣自行加冷媒、MBP 直連 ROG 螢幕選線三個附帶問題。（對話實際發生於 2026-09-12～2026-10-13，2026-10-20 存檔。）

## §B 結論・決策・解法

- 專案位置：`<LEGACY-BACKUP-REPO>\project\repeatable\home-assistant\home-devices\`（由 home-life 搬來；整個資料夾對 git 為 untracked，舊路徑顯示 deleted）。已更新 `agent/PROJECT.md`、`requirements-raw.md`、`runtime/RESUME.md`、`runtime/PROCESS_LOG.md`；audio-system 的 `agent/PROJECT.md`、`runtime/RESUME.md` 同步註記電視／音響已併入 home-devices。登記時**未 commit**。
- 2026-09-12 掃地機器人：舊 Ecovacs Deebot N9+ 壞→新購 Roborock Qrevo C（momo，$11,999，原價 $33,999）。
- 2026-09-28 客廳冷氣：日立 RAC-50QD／RAS-50QD，R410A 1.2kg（銘牌值），220V 60Hz，2014 年製，遙控器 RE10T1。使用者想自行加冷媒；建議先判斷是漏冷媒還是效能衰退，缺冷媒代表有洩漏；DIY 需歧管錶、真空幫浦、電子秤，法規／證照未查證。使用者後續想改冷暖機型，已交由新 chat 處理。
- 2026-10-13 電視（Sony BRAVIA 50吋 Y-50S20M2）、音響（Sony HT-S40R，2026-09-22 購入，ARC 非 eARC，安裝狀況未回報）、路由器、MacBook Pro 2019（i9／32GB／500GB／**15 吋**）、桌面螢幕（AOC E2770S、ASUS ROG Strix XG27UCSR）皆已登記。選購脈絡見 [[home-infrastructure]]（若該頁涵蓋）與 audio-system 專案。
- ROG Strix XG27UCSR（華碩官方名 XG27UCS Gen2）：27 吋 4K 160Hz；輸入 DP 1.4×1、HDMI 2.1×1、USB-C×1（DP Alt Mode，PD 僅 15W）。來源：https://rog.asus.com/monitors/27-to-31-5-inches/rog-strix-xg27ucs-gen2-xg27ucsr/spec/
- MBP 2019 15 吋直連 ROG 的選線結論：買 0.5～1m、標示 Thunderbolt 3／4（40Gbps）的有認證 USB-C 線（只充電或 USB 2.0 線不出影像）；外接輸出上限約 4096×2304@60Hz（第三方轉載 Apple 規格，未取得 Apple 官方頁原文），所以 160Hz 到不了；螢幕 15W 不能幫 MBP 充電，需另接原廠充電器。**尚未購線／實測**。
- HBO Max 卡頓（Netflix 正常），**未解**：電視 Wi-Fi 連 5GHz、連線速率 650 Mbps，訊號弱已排除。Netflix 用 ISP 內嵌快取，fast.com 不能代表 HBO Max 路徑。待做：手機同網路播同片對照；卡頓當下在 DS router app 看 Sony-TV-1(2.4G)／Sony-TV-2(5G) 哪個在線；分辨畫面凍結或掉幀。

## §C 長期事實

- 路由器：Synology RT2600ac，用 Synology DS router app 管理；網段 <LAN-SUBNET>；2.4G／5G 為不同名稱；依 MAC 綁固定 IP；電視記錄命名 Sony-TV-1（2.4G）／Sony-TV-2（5G）；電視 MAC 開頭 `46` 疑為隨機化 MAC（推測）。ISP 與方案頻寬未記錄。
- home-devices 骨架：`agent/AGENT.md`、`agent/PROJECT.md`、`runtime/RESUME.md`、`runtime/PROCESS_LOG.md`（append-only）、`INDEX.md`、`requirements-raw.md`（逐字原話）。
- 仍未記錄：MBP 用途與是否主力機、兩台螢幕各接哪台主機、AOC E2770S 規格。

## §D 踩雷

- 把 Synology DS router app 截圖誤認成 Google Home／Nest Wifi → 還據此臆測有雙層路由 → 使用者更正為 Synology RT2600ac；已改寫文件並撤回猜測。修法：看不出來源 app 時先問，不憑畫面風格猜型號。
- 說 home-devices 沒有電視記錄，沒先搜 sibling 專案 → 使用者指出專案裡有 → grep 發現在 `audio-system/agent/PROJECT.md`。修法：查設備時先 grep 整個 `home-assistant/` 底下各專案。
