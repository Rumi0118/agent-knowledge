# KNOWLEDGE — execute-item

累積 execute-item 使用時遇到的踩坑與 caveat。條目以 slug 索引，`SKILL.md` 的 `## KNOWLEDGE INDEX` 引用。

## coverage-loophole-empty-purposes

**Status**: PARTIALLY_FIXED（2026-08-15，隨 purpose-gate hardening 升級為 FIXED — 見 purpose-gate-hardening 條目）

**觀察**：design 只把合成內容（例如 grill-me 產出的 `plan-result` 敘述文字）塞進 `purposes[]`，故意不把 target asset 的 README.md 放進來 → Coverage rule 從 `plan-result.content` 抽 bullet 抽出 0 條 → coverage 「自動滿足」→ design DESIGNED 通過，但實質沒 cover 到任何真實 bullet。

**觸發脈絡**：2026-08-12 session。asset-set 從 v0.5 遷到 v0.6，設計 8 items 卻沒把 asset-set/README.md 塞 purposes[]。使用者當場抓包：「不是 PURPOSE 全都要跑嗎? 是又卡到哪裡被跳過了嗎?」

**修法**：v0.5.0 新增 step 3.4 Target-asset inclusion gate（在 3.5 Coverage pass 之前）。走 `items[i].allowed_paths` 找 target asset root（parent dir 含 `README.md`），該 README.md 必須以 snapshot 出現在 `purposes[]`。缺席 → design 不得 DESIGNED。搭配 README.md 第 13 條 bullet 明文寫入規則。

**升級**：2026-08-15 起走 purpose-gate hook 硬擋，`purposes = []` 或 synthetic content 由 canonical validator 判 DENY，不再只靠 spec 文本。

## purpose-gate-hardening

**Status**: FIXED（2026-08-15）

**觀察**：purpose-gate 原本只是 SKILL.md 的規格描述，沒 hook 實體。Agent 可透過 Bash / Edit / MultiEdit / synthetic source_path / empty content / catch exit 0 / 未定義 status 等多種路徑繞過驗證。

**修法**：建立 `[[hook-pretooluse-guard]]` 對應的 hook 實體 (validator.ps1 + hook-pretooluse.ps1 + config.json)：
- 單一 canonical validator，所有 mutation path 收斂於此
- fail-closed：任何 exception / malformed / missing / hash mismatch → DENY
- Bash inner detection 涵蓋 Set-Content / Out-File / redirection / [IO.File]::WriteAllText 等
- source_path canonicalized + root containment + Test-Path
- source_sha256 snapshot integrity
- synthetic sentinel 拒絕（<synthetic>, placeholder, temporary, ...）
- terminal state 白名單（COMPLETE / ABORTED only）
- config.json 定義 allowed_skill_roots / execution_roots
- telemetry (allow-log.jsonl / deny-log.jsonl)

**未來注意**：hook 尚需在 `settings.json` 註冊為 PreToolUse matcher 才會真的被 Claude Code 執行 — 該註冊動作為部署最後一步，本次 hardening execution 完成後才 arm。
