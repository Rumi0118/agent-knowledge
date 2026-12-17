# KNOWLEDGE — start-mission

本檔記錄 start-mission 資產運作時累積下來的 caveats、gotchas、環境陷阱。
PURPOSE 是目標、CHECKLIST 是驗收、SKILL 是能力，本檔是**踩過的坑**。

每一項的 slug 對應 SKILL.md 的 KNOWLEDGE INDEX。

---

## renamed-from-work-mode

**本 SKILL 由 work-mode v2.4.0 縮權而來，只保留「開頭」這一段責任。**

- **What**：舊 SKILL `work-mode` 於 2026-08-10 由使用者決策改成三段乾淨階段（起／中／收）。start-mission 只承接「開頭」；中段規則移到 `[[delegation-planning]]`（原 `workflow-orchestrator` 改名）；收尾稽核／維護搬到 `/close`。舊 work-mode 走 retire mode 封存。
- **Why**：work-mode 越管越多——編排 + 每輪路由注入 + Domain Routing + 衝突仲裁 + 開關語意，實際使用時邊做邊考慮「這件事要不要走 enhance / maintenance」，心智負擔重。使用者原話「他就只專心任務開頭就好了，開頭結束就結束了」。
- **Workaround**：把「session 生命週期」想成三段而非一整段。開頭啟動找 start-mission；中段主線找 delegation-planning；收尾找 `/close`。不要試圖在 start-mission 裡塞中段規則——CHECKLIST 會抓到。

---

## legacy-phrases-retired

**舊啟動語（`啟用工作模式` / `work mode` / `開工` / `/start`）永久停用。**

- **What**：v2.4.0 之前的 work-mode 支援四組啟動語，包含 slash command `/start`。改名為 start-mission 時使用者明確要求「完全換新語，舊啟動語不再有效」。hook script 的 `$onAll` 陣列改成只認 `start mission` / `開始任務` / `/start-mission`。
- **Why**：舊語相容會讓新舊架構混用時出現狀態機不同步——`/start` 觸發舊 flow 但下游 SKILL 已改名為 delegation-planning，載入不到就變 `✗ 未安裝`。徹底 rename 比 alias 乾淨。
- **Workaround**：說到「啟用工作模式」或輸入 `/start` 時，改成 `/start-mission`。舊指令的 slash command 檔案 `commands/start.md` 也一併刪除，觸發詞不會有兩套並存的機會。

---

## no-persistent-injection

**每輪 UserPromptSubmit 12 行 routing table 注入已徹底移除。**

- **What**：work-mode 靠 hook 在每一輪 UserPromptSubmit 注入 12 行 routing table（優先序 + 衝突表 + Domain Routing 三段接力）。start-mission 只在啟動當輪注入 entry text（讓 Claude 執行三步啟動程序），之後每一輪都不再注入任何東西。hook script 的 `PERSIST` 分支整段砍掉。
- **Why**：新架構中段只有一份 SKILL（`delegation-planning`），沒有需要「跨規範仲裁」的空間，注入 routing table 變成純粹的 context noise。使用者原話「整個持續注入拿掉，只保留 SessionStart 開頭一次」。
- **Workaround**：如果發現長對話中間 Claude 忘記走 delegation-planning 的規則，改對症下藥——這是 SKILL 本身描述 / body 需要加強讓載入後印象更深的問題，不是要把注入加回來。真的需要提醒可以在單輪內明確再說一次「用 delegation-planning 的方式做這題」。

---

## english-only-hook-scripts

**Hook `.ps1` 檔案不放任何 CJK 字元，避免 PowerShell 5.1 在 Windows 上以 CP950 parse 造成 mojibake。**

- **What**：Claude Code 內建 Write / Edit 工具寫入檔案時預設不加 UTF-8 BOM；PowerShell 5.1 讀取無 BOM 的 `.ps1` 時，遇到 CJK 會用 CP950 解碼，造成 `'無'` / `'無法解析'` / here-string 內的 CJK 全部變成 mojibake，執行時報 `數字常值太大 '?…'` 或 `字串少一個引號` 之類的 parser error。fixed by 把 hook 內所有面向使用者顯示的字串改成英文。
- **Why**：asset-set §Language rule 明文要求 script/hooks/tests 內部用英文避免這個問題。舊 work-mode hook 用中文本來是靠某種歷史遺留的 BOM 或 encoding 妥協在跑，換名時 Write 工具會生成無 BOM 的 UTF-8，就會踩到坑。
- **Workaround**：任何寫進 `.ps1` 的字串都用英文，把 zh-TW 提示放在 SKILL 本體。使用者若真的想要中文 hook 提示，需要用「支援 BOM 的編輯器手動寫」+「asset-set §Language rule 特例 waiver」，本 SKILL 不走這條路。zh 活化語（例如 `開始任務`）仍列在 SKILL §1 表格，透過 description matching 由 Claude 主動載入本 SKILL，不依賴 hook 偵測。

---

## cli-only-no-cowork

**只在 Claude Code CLI surface 有效，不支援 Claude Desktop（Cowork）。**

- **What**：本模式的 hook（可選）依賴 `~/.claude/settings.json` 的 UserPromptSubmit / SessionStart 陣列與 PowerShell 執行環境；Cowork（Claude Desktop）三者皆不存在。即使 hook 缺席，本 SKILL 仍需要透過 `Skill(skill="start-mission")` 主動載入才能生效，這在 Cowork 手動輸入也可以，但沒有 hook 加速。
- **Why**：Cowork 沒有 hook 機制與 shell 執行環境；start-mission 的 auto-probe pending-audit + 注入 entry 提示這兩件事在 Cowork 側完全無法自動化。
- **Workaround**：在 Cowork 場景要開任務仍可以叫 `Skill(skill="start-mission")`，只是稽核狀態要 agent 自己 Read（沒 hook 幫你 probe）。要走完整版體驗改用 CLI。

---

## hook-optional-for-opening

**hook 未安裝時 SKILL 仍能運作，只是要 agent 自己完成三步啟動程序。**

- **What**：SKILL 本身不依賴 hook 就能被載入；hook 的作用是「偵測啟動語 → 自動注入 entry text（含 auto-probe 完的 audit 狀態）」，讓 Claude 不用再 Read pending-audit.json。沒 hook 時，Claude 透過 slash command `/start-mission` 手動載入 SKILL、依 §2 三步自己執行。
- **Why**：新架構下 hook 不再有 PERSIST 職責，只剩 ENTRY 分支加速。加速失敗不影響核心語意。
- **Workaround**：安裝時建議完成 ① 部署 hook script 到工作路徑、② 於 `~/.claude/settings.json` 的 `hooks.UserPromptSubmit` 陣列追加一筆呼叫 hook 的條目（不要取代既有項目）。若因權限或機器政策無法裝 hook，接受 `/start-mission` 每次要多做一次手動 Read pending-audit.json 的成本。

---

## cjk-stdin-encoding-gotcha

**測試 hook 時：PowerShell pipe 餵 CJK 到 native command 會變 `?`。**

- **What**：在 PowerShell 用 `"中文" | powershell -File hook.ps1` 這種寫法測 hook，中文字元在進到 native command 前就已經被替換成 `?`，hook 讀到的永遠是問號，不是原字元。這不是 hook script 的 bug。
- **Why**：PowerShell 對 native command 的 stdin pipe 走 console input codepage 轉碼，CJK 在轉碼階段就丟了。
- **Workaround**：測 hook 時把 payload 寫成 UTF-8 檔，用 `cmd /c "type payload.json | powershell -File hook.ps1"` 或 `cmd /c "powershell -File hook.ps1 < payload.json"` 這類 cmd 檔案重導向的方式餵。否則會浪費時間去追一個不存在的 hook 編碼 bug。

---

## entry-report-format-zh

**四行版入口回報的 zh-TW 樣板；SKILL body 保持英文，實際輸出時 agent 依此樣板產出中文。**

- **What**：Activation procedure §③ 要求 agent 輸出四行入口回報。asset-set §Language 規定 SKILL.md 內部保持英文（CJK 只允許在 verbatim quote 區塊），所以實際的中文樣板落在這裡，SKILL body 只指標到此條目。
- **樣板（逐字）**：
  ```
  任務啟動 ON
    中段主線：delegation-planning <✓ | ✗ 未安裝>
    權限稽核：<有 N 筆待稽核 | 無 | 無法讀取>
    收尾：完成後請呼叫 /close
  ```
- **欄位填法**：
  - 第 2 行：`✓` 表示 `Skill(skill="delegation-planning")` 有回應；`✗ 未安裝` 表示不在可用清單。
  - 第 3 行：`有 N 筆待稽核` 當 hook 已回報 delta≥threshold；`無` 當 delta<threshold；`無法讀取` 當 pending-audit.json 或 MEMORY reference 缺失。
- **Why**：四行版取代舊 work-mode 六行版（A/B/C 三層敘事）；因為新架構中段只剩一份 SKILL（delegation-planning），再列 B/C 層是 noise。
- **Workaround**：若 agent 有能力用其他語言回應（未來擴充），把對應語言的樣板 append 為新 KNOWLEDGE 條目（例如 `entry-report-format-en`），SKILL body 依 agent 判斷 locale 選對應條目。目前只有 zh-TW 版本。

---

## per-machine-adaptation

**套用到新機器後必須逐項在地化，本資產只保證「套進一台機器能運作」。**

- **What**：本模式跨機器不是即插即用。三類已知適配點需要處理：
  1. **hook script 路徑**：Windows 用 `<WORK-SCRIPT>\start-mission\`；Mac 改為 `$HOME/ClaudeCode/work-script/...` 並改用 `pwsh`。
  2. **下游 SKILL 是否齊全**：`delegation-planning`、`permission-lifecycle` 必須存在；缺哪一份載入回報顯示 `✗ not installed`，該行仍列出，不省略。
  3. **UserPromptSubmit / SessionStart hook 陣列順序**：本機既有多支 hook（例如 permission-lifecycle 的 `hook-userpromptsubmit-analysis-check.ps1`），start-mission 是追加而非取代，並確認注入內容不會互相覆蓋。
- **Why**：路徑、下游 SKILL、hook 順序這三項都因機器而異，寫死在 SKILL 反而製造衝突。
- **Workaround**：套用後檢查三點，逐項在地處理。舊 work-mode KNOWLEDGE 中的第四點「qa-execution-mode description 衝突」在本 SKILL 已不再是問題——start-mission 不管 qa mode。
