# Purpose

- 查詢台灣通勤路線的精確降雨機率時，以中央氣象署（CWA）開放資料平台的官方 API 取得逐 3 小時鄉鎮降雨機率，不爬商業氣象網站
- 涵蓋在這台 Windows 機器上用 PowerShell 解析 CWA JSON 的正確流程，避開 python3 stub 失效與中文編碼亂碼等地雷
