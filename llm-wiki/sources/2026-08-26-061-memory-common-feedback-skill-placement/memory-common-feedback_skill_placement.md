---
name: feedback-skill-placement
description: 加項目到 skill 時，先確認最適合的 skill 位置再寫入
metadata:
  node_type: memory
  type: feedback
---

加內容到 skill 前，先確認哪個 skill 最適合放這個資訊，不能只選當下在用的那個。

**Why:** 新增內容時如果直接加到當下正在編輯的 skill，可能不是最適合的位置——某個規則可能更該屬於另一個 skill 的職責範圍，甚至同時該放兩個 skill（做交叉引用）。放錯地方會導致 skill 之間職責邊界模糊、後續維護困難。

**How to apply:** 收到「加到 skill」指令時，先列出候選 skill 並說明理由，等用戶確認後再寫入。若明顯只有一個合適位置則直接加，但仍要說明為什麼選這個位置。
