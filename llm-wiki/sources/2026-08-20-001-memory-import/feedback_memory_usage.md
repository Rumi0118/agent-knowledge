---
name: feedback-memory-usage
description: 何時該存 memory 的判斷規則
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 56f68c75-21c9-4ce8-8e36-19283b0e3f27
---

存 memory 前要通過兩層判斷：**WHEN**（該不該存）+ **WHERE**（存在哪裡）。

## WHEN：什麼時候該存

只有發現是一直重複使用的內容，才主動跟用戶確認是否要存進 memory，不要主動存所有內容。

**Why:** memory 有長度限制，不能什麼都存。

**How to apply:** 當我注意到某個規則、參考資料、或流程在對話中反覆出現，主動問用戶「要不要存進 memory？」，等確認後再存。不要自行判斷直接存。

## WHERE：存在哪裡

確認要存後，**存檔前先判斷**內容性質：

| 內容性質 | 位置 |
|---|---|
| 通用的行為規範/操作習慣 | `memory/common/`（實際路徑 `<LEGACY-BACKUP-REPO>\memory\common\`）|
| 個人專案內容（家用專案、個人環境） | `memory/home/` |

**判斷方式**：這是操作習慣/工具使用規範 → common；這是個人專案的事實內容（持股、路徑、生活習慣）→ home。

**How to apply:** 每次要存新 memory 時，先用上表判斷位置。有疑慮參考完整規則 `[[meta-manage-memory]]`，或問使用者確認。
