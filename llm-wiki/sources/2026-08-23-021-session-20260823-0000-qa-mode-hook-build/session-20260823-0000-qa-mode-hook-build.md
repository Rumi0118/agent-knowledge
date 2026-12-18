---
title: QA mode UPS hook 構築 + SessionStart RC 偵測強化
date: 2026-08-23
cwd: <CLAUDECODE-ROOT>
topics: [qa-execution-mode, hooks, ps1-encoding, fishtank-status]
status: raw
---

## §A 關鍵問題

如何讓 qa-execution-mode SKILL 在 context compression 後不漂移，同時強化 SessionStart 的 RC 連線偵測？

## §B 結論・決策・解法

- **UPS hook 新設**：`<USER-HOME>\.claude\hooks\auto-load-qa-mode\hook-userpromptsubmit-qa-mode.ps1`
  每個使用者 prompt 觸發，在 `additionalContext` 注入 QA mode 6 條提醒，防止長對話後規則漂移。
- **SessionStart hook 更新**：`hook-session-start.ps1` 加入三步驟動作：
  (1) `Skill(qa-execution-mode)` 載入 QA mode
  (2) `ToolSearch` pre-load 7 個 RC session mgmt 工具
  (3) `ListAgents` 偵測 RC 連線，無 RC 時警告使用者
- **settings.json** 新增 `hooks.UserPromptSubmit` 陣列，掛上 UPS hook PS1 路徑。
- **TDD 驗證**：`check-qa-mode-hook.ps1` 4 個測試（JSON 格式、必填欄位、hookEventName、additionalContext 長度）全部 PASS。
- **fishtank-status SKILL 更新（2026-08-23）**：
  - 金三角燈 ×4 → ×9（+5 隻）
  - 紅燈管 ×7 新入缸（Hemigrammus erythrozonus，獨立於紅蓮燈列記）
  - 鼠魚 ×2 → ×1（死亡 1 隻，死因未知）
- **wiki 更新**：`[[Claude Tool Rules]]` PS1 BOM 段落強化，加入實際踩雷記錄與 `Set-Content -Encoding UTF8` 作為正式推薦指令。

## §C 長期事實

- `--remote-control` 是 startup-only CLI flag；session 啟動後 hook 無法重啟 RC，只能偵測並提示使用者。
- UPS hook 路徑：`<USER-HOME>\.claude\hooks\auto-load-qa-mode\hook-userpromptsubmit-qa-mode.ps1`
- SessionStart hook 路徑：`<USER-HOME>\.claude\hooks\auto-load-qa-mode\hook-session-start.ps1`
- TDD 測試腳本：`<USER-HOME>\.claude\hooks\auto-load-qa-mode\check-qa-mode-hook.ps1`
- 以上 3 個 hook 檔案截至 2026-08-23 尚未推進 workflow-backup（`claude-backup commit-push` 未執行）。

## §D 踩雷

- **Write tool 寫 PS1 → 無 BOM → 中文爆炸**
  觸發：用 Write tool 建立含中文 hook 腳本 → PS 5.1 Big5 環境 parse 失敗，中文字亂碼。
  修法：改用 `Set-Content -Path "..." -Value $content -Encoding UTF8`（PowerShell 工具執行）。
  已更新：`[[Claude Tool Rules]]` PS1 BOM 段落（2026-08-23），強度從「不保證」升至「一律不含 BOM」。

- **Edit tool 比對 settings.json 縮排失敗**
  觸發：settings.json 縮排為 2 spaces，Edit tool 提供的 old_string 有細微 whitespace 差異 → match 失敗。
  修法：改用 PowerShell `ConvertFrom-Json` 讀取 → 修改物件 → `ConvertTo-Json` 回寫，繞過縮排比對問題。
