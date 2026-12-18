---
name: commute-weather-route
description: "User's fixed Taipei commute route and preferred format for weather queries along that route"
metadata: 
  node_type: memory
  type: user
  originSessionId: f9b11d3f-83c3-4dd6-a538-eb9fdd03e1fc
---

User commutes daily between Beitou (北投) and Far Eastern Memorial Hospital (亞東醫院), via this fixed route:
北投 → 百齡橋 → 重陽橋 → 蘆洲 → 三重 → 新北大橋 → 板橋 → 新北果菜市場 → 亞東醫院

- Outbound (to work): departs Beitou sometime between 07:30–08:40
- Return (from work): departs Far Eastern Memorial Hospital sometime between 17:30–18:40

**How to apply:** When the user asks for a weather check ("查詢天氣" or similar) without specifying a route, check conditions for every stop along this full route (not just origin/destination), and present the segment-by-segment conditions as a table. Treat this as the standing default until the user explicitly says to update it.
