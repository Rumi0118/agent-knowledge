# Purpose — execute-item

- 把「本次 User Prompt + 相關 Skill/Asset PURPOSE」轉成一組可執行、可驗證的 Execute Items，逐項以 TDD Red → Green 驅動，直到全部 GREEN 才算完成
- Execute Items 只服務**本次** execution，不是任何 Skill 的永久 checklist；一次 execution 可涉及多個 Skill / Asset，統一產出一組 items 而非各自建 checklist
- 支援 Plan / Grill-me handoff：規劃結果作為額外 authoritative input（`slug: plan-result`）併入
- Design 與 Verify 為兩個 sub-mode，共享同一份 Execution Context；design 產出 items[]、verify 逐項驅動 Red→Green，verify 發現遺漏或錯誤時回呼 design 修正、不得自行 append
- 每個 Execute Item 描述「WHAT MUST BE TRUE」不描述「HOW」；每個 item 有獨立可跑的 verification（test / script / command / inspection / agent / file-check），不綁定固定形式
- Red-first invariant：任何 item 進入 GREEN 前必須先出現過 RED；沒 RED 直接 GREEN 代表 verification 沒有 discriminating power，須加強或退回 design 移除
- 一次只推進一個 item：`current_item` GREEN 才能前進到下一個；不允許批次實作再批次 verify
- Execution Context 檔（`~/.claude/executions/<execution_id>.json`）中所有 items 都 GREEN 且滿足 red-first invariant 才算 COMPLETE
- 完成或中止後 context 檔刪除；只在 `~/.claude/executions/_audit.log` 留一行 hash-only 稽核紀錄
- PreToolUse hook 對 write 類工具強制 `current_item.allowed_paths` 邊界；read-only 工具不受限；防止 cross-item leakage
- 與舊 asset-verify 系統完全隔離：不共用 `CHECKLIST.md` / `[auto:<slug>]` / `verify.ps1` / stop hook / baseline / execution log；不 import、不呼叫、不修改舊架構
- Design 產出 items[] 前，須對每份 `purposes[]` 中的 PURPOSE.md 做完整 coverage：從 PURPOSE.md body（跳過 frontmatter）抽出所有單行 bullet（`^- .+$`），**每條 bullet 都必須至少對應到一個 `items[i].covers[]`**；無 skip、無 bypass。少一條即視為 red-first invariant 違反，design 不得 DESIGNED
- Target-asset inclusion（防 coverage loophole）：凡 `items[i].allowed_paths` 指向某 asset root（該資料夾內含 `PURPOSE.md`，例如 `.../skills/<name>/`、`.../tools/<name>/`）之下的檔案，該 asset 的 `PURPOSE.md` 必須以 snapshot 形式出現在 `purposes[]` 中（`source_path` 指向該檔）；缺席即視為繞過 coverage rule 的 loophole——purposes[] 空了→抽 0 條 bullet→coverage 「自動滿足」→ 假通過。此情況下 design 不得 DESIGNED
