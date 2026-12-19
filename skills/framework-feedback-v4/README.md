# Purpose

- 把使用 agent-framework 或 agent-space-rumi 時遇到的問題（安裝與使用都算）寫成一份單檔 Markdown，放進 NAS claude-skills 的 feedback 資料夾
- 一個問題一個檔案，檔名帶日期、repo、asset、簡短主題，遠端看檔名就能分案
- 檔案開頭有固定欄位，寫明是哪個 repo、哪個 asset（skill／command／hook／agent／setting／project）、asset 在 repo 內的路徑、問題類型、嚴重度
- 檔案寫明版本：本機 clone 的 commit、日期、來源（壓縮檔或 remote）、作業系統與工具版本
- 檔案寫明前因後果：當時要做什麼、執行了什麼、預期結果、實際結果、錯誤原文與輸出
- 檔案寫明已查證的原因與尚未查證的推測，兩者分開標示
- 檔案寫明已試過的處置與結果，以及本機目前的暫時作法
- 檔案提出建議修正的位置與方式，供遠端分配專案
- 檔案不含密碼、金鑰、token、信箱等憑證與個人資訊；寫入前掃描並換成佔位符
- 寫入 NAS 時同時把脫敏後的檔案內容給使用者看；執行指令即視為同意，不另外詢問
- 資料夾不可達時，檔案先存在本機暫存並回報位置，不丟失
- NAS 位置不寫進本 asset；由本機環境記錄取得（`<NAS-SMB>`）
- 本 asset 是 command-class 的 `framework-feedback-v4.md`，方法細節在 SKILL.md
