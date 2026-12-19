# Purpose

- 在 NAS 的 claude-skills 資料夾找出比本機新的 agent-framework 與 agent-space-rumi 壓縮檔
- 壓縮檔裡的版本與本機 clone 相同時，回報「已是最新」，不重複安裝
- 壓縮檔先解到全新空資料夾，不直接覆蓋本機 clone
- 本機 clone 比壓縮檔新、或兩邊分岔時，停下來回報，不覆蓋
- 壓縮檔的新內容併入本機 clone 後，用 `/framework-install` 與 `/space-install` 安裝到本地端
- 安裝完成後回報兩個 repo 安裝前後的版本與兩個 install 的結果
- NAS 位置不寫進本 asset；由本機環境記錄取得（`<NAS-SMB>`）
- 本 asset 是 command-class 的 `framework-install-v4.md`，方法細節在 SKILL.md
