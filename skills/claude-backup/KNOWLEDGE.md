# Knowledge — claude-backup

累積這份 asset 實際運作時踩過的坑、注意事項，以及跟 asset-set 規範不完全一致的明文例外。每一項有 slug、標題與內文；`SKILL.md` 的 `## KNOWLEDGE INDEX` 段會用 slug 對應這裡的條目。

## 使用格式

```
### <slug>: <一句話標題>

**觸發情境**：什麼時候會遇到
**問題**：具體症狀
**處理**：怎麼繞 / 怎麼修 / 怎麼避免
```

## 條目

### nas-lock-no-bypass: 不可跳過 .push-owner 鎖定檢查直接 push nas

**觸發情境**：push nas 前，覺得「應該不會剛好撞在一起」而想省略讀取 `.push-owner` 鎖定檔案這一步
**問題**：使用者常同時開多個對話 session，都透過同一個 NAS 讀寫同一份 skills/process-logs/memory；跳過鎖定檢查直接 push，遇到另一個 session 也在 push 時會造成衝突或覆蓋
**處理**：push nas 前一律先讀 `<NAS-WORK-SHARE>\.push-owner`，依 `claimed_at` 是否過期（10 分鐘）判斷是否空閒；被佔用時這次跳過 NAS push（GitHub 照常推），不要硬推。`workflow-backup-git.ps1` 已內建此協定，日常操作直接呼叫 script 即可，不需要手動判斷。

### nas-unreachable-non-blocking: NAS 連不上時不能讓整個備份流程卡死

**觸發情境**：NAS 關機、或目前網路環境連不到 NAS，導致 `push nas` 失敗
**問題**：若把 NAS push 失敗當成整個備份流程失敗而重試或卡住，會拖慢或中斷原本該完成的 GitHub 備份
**處理**：`push nas` 失敗是預期情況之一，GitHub 那邊已經推完即可視為本次同步完成；跟使用者說明「NAS 這次連不上，已略過，GitHub 已同步」，不要重試到卡住。

### no-mechanical-hook-policy: 備份 commit+push 永遠是 Claude 主動判斷後呼叫 script，不做機械式 hook

**觸發情境**：考慮要不要用 PostToolUse 之類的 hook，讓每次改動自動觸發 commit+push
**問題**：2026-07-18 曾經這樣做過，結果 `git add -A` 誤打包同機其他並行 session 的半成品，且完全繞過 NAS 的 `.push-owner` 鎖，兩個問題導致當時被撤銷
**處理**：`workflow-backup-git.ps1` 已解決這兩個問題（`-Files`/`-AllFiles` 讓 add 範圍由 Claude 明確指定、`.push-owner` lock 協議已完整實裝），但解法是「Claude 判斷後主動呼叫固化 script」，不是「不經 Claude 判斷的機械式 hook 自動觸發」。這條界線任何時候都不要跨過，即使自動化程度提高了也一樣。

### hardcoded-paths-exception: SKILL.md 保留機器專屬硬編路徑，明文偏離 asset-set 的「無硬編路徑」規則

**觸發情境**：asset-set 規範第 19 條要求 SKILL.md 不可夾帶具體路徑或硬編外部 asset 名稱，改用 `[[slug]]` 或 `<placeholder>` 抽象引用；但這份 SKILL.md 裡有大量這台機器的實際路徑（`<LEGACY-BACKUP-REPO>`、`<NAS-WORK-SHARE>\...`、SSH key 檔名、GitHub remote URL、Junction 對應表）
**問題**：若嚴格照 asset-set 規則抽成 MEMORY reference + `[[slug]]`，會違背這份 SKILL 當初的設計初衷——claude-backup 建立時使用者明確要求「用不到的分支就不要寫」「這邊用『Junction 常駐 clone』寫這樣就好」，就是為了讓 Claude 不用先在腦中篩選哪些路徑/分支適用，直接照抄硬編內容即可執行
**處理**：2026-08-13 使用者確認的決定：**保留硬編**，不抽出成 MEMORY reference。這是對 asset-set 第 19 條的**明文記錄的例外**，不是遺漏——往後稽核這份 asset 時看到硬編路徑，不需要再提出「應該抽成 `[[slug]]`」的建議，除非使用者主動要求改變這個決定。
