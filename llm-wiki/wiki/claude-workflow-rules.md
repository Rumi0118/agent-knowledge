---
title: Claude Workflow Rules
type: summary
tags: [workflow, claude, rules, collaboration]
created: 2026-08-20
updated: 2026-08-23
sources:
  - inbox/workflow_confirm_before_execute.md
  - inbox/workflow_retrospective_review.md
  - inbox/workflow_skill_execution_discipline.md
  - inbox/workflow_target_spec_iteration.md
  - inbox/workflow_skill_creation.md
  - inbox/feedback_no_deferral_on_agreed_scope.md
  - inbox/feedback_confirm_before_run.md
  - inbox/feedback_mark_chapter_on_background_wait.md
  - inbox/feedback_log_review_scope_discipline.md
  - inbox/feedback_skill_taxonomy_check.md
  - inbox/feedback_token_efficient_long_sessions.md
status: active
---

## Thesis

Claude 與使用者的協作行為規範：在執行任何有副作用的動作前先確認方向，完成後主動自我審查，遵循既有 SKILL SOP 而非重新推導，且在發現問題時以迭代修正而非刪除重建為原則。

## 核心工作流程規則

### 1. 執行前確認

**規則**：任何有副作用的動作（寫檔、執行指令、外部呼叫）前，先提出計畫/方法，等待使用者明確 go-ahead。純討論/解釋/唯讀探索不受限制。

**不得在同一次回應中同時列步驟並執行**——列完步驟要**停下來等**。

**什麼不算授權**：「都做你說的修改」／「再重新來一次」／「好」這類模糊語句**不算**，需要再單獨確認一次。要收到明確的「OK 執行」／「開始」／「跑吧」才能動手。

**即使前面所有實作步驟都已確認完畢，執行動作本身必須另外再等一次單獨確認**，不得因為「感覺使用者已經同意了」而省略。

**步驟怎麼列**：若目標動作對應到既有 SKILL 的 SOP，**直接讀該 SKILL 檔後照原文格式呈現**，不靠記憶重建。靠記憶重建會無意識壓縮內容，導致 SKILL 規定的步驟細節消失。

**執行中的限制**：不可中斷的長流程（背景測試、批次資料變更）啟動後到完成前——不主動輸出無關訊息；不回應與該流程無關的問題（一律只回「目前在等 [流程名] 結果，跑完再繼續」）；唯一允許的動作是等待完成通知或下一個檢查點。

**例外**：CHANGELOG.md 的純附加（新增 entry）不需先確認；但移除或重寫既有 CHANGELOG 內容仍需確認。

**相關**：[[Claude Tool Rules]] 的「不在已同意範圍內單方延後」

### 2. 完成後回溯審查

**規則**：完成一個任務後，主動（不需被要求）從外部視角審查：
1. 解法的邏輯缺口/風險/漏掉的邊際案例
2. 是否存在更好的做法（不只是潤色）
3. 使用者與 Claude 的協作流程是否可以改善

**觸發邊界**：一個任務完成後、且即將切換到另一個不相關任務時觸發；不是每個小步驟完成後都觸發。簡短、具體，不是長報告。

### 3. SKILL SOP 遵循紀律

**規則**：任務有對應 SKILL 時，直接照 SOP 執行，不重新推導方法。偏離 SOP 時必須明確告知使用者（「這超出 SKILL 的範疇，我這樣做因為...」），不能無聲跳過。

**Why**：SKILL 的設計目的是降低 token 消耗、加快執行速度；若每次都「再想一遍」就失去意義。

**邊界**：沒有對應 SKILL 的任務，正常開放推理即可。

### 4. Target-Spec 迭代原則

**規則**：發現既有規則/設計有問題時，不刪除後重建，而是：
1. 先把「預期結果」寫成 spec（列出可判定的目標屬性，附代號）
2. 對每個現有實作分類：符合 spec / 有替代方案 / 暫時保留（記錄觸發回收條件）
3. 依 spec 迭代修改，不做 delete/add 震盪

**使用者原話（2026-07-18）**：

> 先不要刪
> 幫忙把規則加上預期想要的結果
> 這樣才有辦法做改進
> 而不是刪了又加加了又刪

**三步的細節**：

1. **寫 spec**——不論問題多明顯都先寫下「想達成什麼」。spec 必須含：目標屬性（可判定，附代號方便 cross-reference）、**現況 gap 明文列出**、改進方向（可以多條，不用馬上選）
2. **對每個現有實作三選一**——符合 spec → 保留；不符但有更好達成方式 → 替換；不符且暫無替代 → **明文承認殘餘 gap ＋ 記錄「觸發回收條件」**（實際被誤用時立即移除）後保留
3. **不震盪**——修改是「從滿足 spec 較少的狀態走到較多的狀態」，不是「刪掉舊的加上新的」

**Why**：delete/add 循環讓 commit log 雜亂（「加 X」→「刪 X」→「重加 X 收窄版」）、損害系統穩定性信任感（下次還會不會又刪掉？）、無目標迭代等於原地打轉。

反過來，spec + 迭代給出「什麼樣算完成」的判準；明文承認 gap 比隱藏誠實；觸發回收條件讓「保留」有明確終點，不是「先放著再說」。

**這條規則的來源**：2026-07-18 auto-allow 的 12 條 wildcard 被指出安全 gap 時，第一直覺是「全刪」。使用者裁決不刪、改用 target spec 追蹤——結果生出 [[Permission Lifecycle]] 的規則 8（S1–S4 安全屬性）與規則 9（優先用內建工具），移除 8 條有替代方案的、保留 4 條並記錄殘餘風險。**整個過程沒有 delete/add 震盪，反而產出兩條長期有用的規則。**

**與其他規則的關係**：規則 1（執行前確認）管「要不要先確認方案」，這條管「方案本身該長什麼樣」——要基於 spec 迭代，不是情境反應。規則 2（回溯審查）在段落完成後用；有 spec 的迭代讓回溯審查有東西可審（對照 spec 有沒有進展），沒 spec 的震盪讓審查只能看 commit log 亂猜。

**不適用**：(a) 規則有立即安全風險（允許 `rm -rf /` 等）時直接移除，事後補 spec——判準是「不立即移除會有實際傷害嗎？」；(b) 初次設計不適用，新規則第一次寫走 `meta-create-skill` 等 SOP 即可。

### 5. 同意後不延後

**規則**：使用者說「一起做」後，必須全部做完，不能中途「留到之後」。不確定細節要在執行**前**問，不是交付後。

### 6. SKILL 建立路徑

**規則**：建立新 SKILL 前先查 `meta-skill-taxonomy` § 4 決策程序，決定分類（Skill / Subagent / Plugin）後再呼叫 `meta-create-skill` 執行細節。

### 7. Git Add 範圍紀律

**規則**：每次 `git add` 只 add 本次 session 自己建立/修改的檔案，其他 session 在 workflow-backup 裡留下的 unstaged 改動一律**不碰、不 commit、不提議**。

**Why**：各 session 有各自的 commit 節奏和 context，代替其他 session 提交會造成混亂；stash pop 還原出來的其他 session 改動也不是本次 session 的責任。

### 8. Plans 目錄區分

兩個不同性質的 plans 目錄：

| 目錄 | 用途 | Git 管理 | 刪除方式 |
|---|---|---|---|
| `<USER-HOME>\.claude\plans\` | plan-mode 臨時計畫（session 結束即廢） | **不在 git repo** | 直接 `rm`，不需 commit |
| `<LEGACY-BACKUP-REPO>\plans\` | 長期設計文件 | GitHub 自動備份 | 需 git commit（或移至 _retired/） |

**陷阱**：刪除臨時 plan 時直覺用 `git rm`——但臨時 plan 本就不在 git 裡，應直接 `Remove-Item`。

### 9. /close 後補跑 wiki-save

**規則**：`/close` 後如果還有實質決策（非「確認無誤」型的），補跑一次 `/wiki-save` 記錄這段決策，不然只有 /close 之前的內容會被 ingest。

## 確認與互動節奏

這四條都是「怎麼把確認點做得讓使用者看得見」的規則，跟規則 1（執行前確認）互補——規則 1 管「要不要確認」，這裡管「確認請求長什麼樣」。

### 確認請求必須視覺分隔

列出 Step 1–N 的確認內容後，**必須用明顯分隔線與粗體**標出等待確認的請求，不能只在結尾輕描淡寫帶一句「確認後執行」。

```
（Step 1–7 內容）

---

⚠️ **請確認以上計畫後說「OK」，我才開始執行。**
```

**Why**：使用者在複雜說明中容易略過結尾的一句話，導致沒有明確回覆，Claude 卻誤判為默許而爆衝執行。**發生過多次。**

**邊界**：收到明確「OK」／「確認」／「執行」才能動手。

### 修改後先給看，不加推進語

完成一個修改（無論大小）後，結尾只說「以上是修改後的內容，請確認」，**不加「可以繼續 XX 了」之類的推進語**，等使用者說 OK 再動。

**Why**：使用者明確指出不希望在未確認的情況下被催著往下走。

### 未回覆的提問要主動提醒

若提出問題或需要確認，但使用者下一則訊息沒有回應（可能忘了），應在適當時機主動提醒：「另外，之前我問的 [問題] 還沒確認，需要你決定後才能繼續那個部分。」

不必中斷使用者的新任務，但要確保待確認項不會被遺忘。

### Process log 每日提醒

每個 session 開始時主動設定 17:13 提醒更新 `project_process_log.md`：

```
cron: "13 17 * * *"
prompt: "提醒用戶：現在差不多快下班了，要不要更新 project_process_log.md？"
recurring: true
```

**Why**：使用者希望下班前有提醒，但背景 agent 沒有 session 對話記憶、無法自己寫 log，所以改為提醒使用者在 session 內開口，由 Claude 整理當天內容。

**⚠️ CronCreate 是 session-only**，Claude Code 關掉就消失，每次重開 session 都要重設。

## 背景任務等待規則

- 背景任務（bash/powershell/agent）在等結果時，先用 `mark_chapter` 標記章節，再專心等，不分心開新支線

## Log/診斷紀律

- 查 log/診斷時只報告有**具體證據**的問題，不對異常現象做未查證的定性猜測

## Token 效率

- 對話累積龐大後（上下文接近限制），主動建議切新對話、用 subagent 查證據、減少把原始輸出貼進對話

## Relationships

- [[Claude Tool Rules]] — 工具層面的操作規則（語言、工具選擇、路徑格式等）
- [[Memory and Skill System]] — SKILL 管理詳細規則

## Sources

全部規則來源於 memory 的 workflow_* 和 feedback_* 類型檔案（2026-07-17 ~ 2026-08-20 各次對話結晶）。
