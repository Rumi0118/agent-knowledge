---
name: reference-cwa-opendata-api
description: "Where to find the user's CWA (中央氣象署) open data API authorization key and how to query township-level precipitation forecasts for the commute route"
metadata: 
  node_type: memory
  type: reference
  originSessionId: f9b11d3f-83c3-4dd6-a538-eb9fdd03e1fc
---

**⚠️ 已 migrate 到 knowledge asset — 這條 memory 只作為 pointer 讓 agent 找得到主體資料。**

## 內容位置

Knowledge asset 位於本機：

```
~/.claude/knowledge/reference-cwa-opendata-api/
```

四檔（kind=knowledge，遵循 [[asset-set]] v0.4.0 規範）：
- `PURPOSE.md` — asset scope 與非目標
- `CONTENT.md` — 授權 key 位置、常用 dataset IDs、query pattern、使用建議
- `KNOWLEDGE.md` — 環境陷阱（python3 stub、UTF-8 BOM）

## 為什麼保留這條 pointer

Agent 常會 grep memory 找 topic keyword。若整條 memory 刪除，agent 找 `cwa` / `opendata` / `weather` 相關會 miss；保留 pointer 讓 agent 被導向 knowledge asset。

## 若要更新資料

直接編輯 knowledge asset 的 CONTENT.md（不要更新這條 memory pointer 的內容）。knowledge asset 是這份資料的 single source of truth。
