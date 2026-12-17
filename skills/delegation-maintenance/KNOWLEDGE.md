# KNOWLEDGE

累積的 caveats、gotchas、與非顯而易見的注意事項。每條有穩定 slug 供 `SKILL.md` 的 KNOWLEDGE INDEX 引用。

---

## cjk-bom-strip

**問題**：Windows Write/Edit 工具寫入 `.ps1` 時剝掉 UTF-8 BOM。PowerShell 5.1 在 CP950 環境下把無 BOM 的 UTF-8 CJK 讀成 mojibake，`describe` 輸出或錯誤訊息內含 CJK 就會壞。

**觸發時機**：§3.1 從零建立 entry script、§4.1 修 verb 內文帶 CJK 字元、任何 Edit 動到含 CJK 的區塊。

**Fix**（每次 Write/Edit 動到 script 後執行一次）：

```powershell
$t = [IO.File]::ReadAllText($p, [Text.UTF8Encoding]::new($false))
[IO.File]::WriteAllText($p, $t, [Text.UTF8Encoding]::new($true))
```

**Verify**：`& <name>.ps1 -Action describe` 輸出 CJK 正常、非亂碼。

---

## custom-subagent-boot-cost

**教訓**：custom subagent 的啟動成本被嚴重低估。2026-08-07 delegation-simplify migration benchmark 顯示 `chatgpt-agent`（Haiku subagent）boot ~16K tokens，等價功能改走 `asset.ps1 chatgpt-ask` 幾乎 0 tokens。

**推論**：可 script 化的操作走 verb（一個 Bash tool call），不要開 custom subagent 包一層。custom subagent 只在需要「角色框架 + 判斷」的稀有場景才開。built-in `Explore` / `general-purpose` / `Plan` 通常已涵蓋 90% 判斷型需求。

**§4.1「Add a subagent」的第一問是「built-in 能吸收嗎」——就是為了防這個退化。**

---

## retire-forgets-index-row

**觀察**：§4.4 退役流程中最常被漏掉的一步是「刪 INDEX row」。實體被移了、CHANGELOG 更了、grep 也乾淨了，唯獨 INDEX 那一行還在——結果健康檢查（§5）才會抓到 phantom row。

**對策**：退役 checklist 顯式 track 這一步，不合併到「更新 CHANGELOG」步驟。§4.4 已明列為獨立步驟；執行時對照 CHECKLIST.md Required 項再確認一次。

---

## bundled-skill-retire-check

**教訓**：退 subagent 時要順手查有無捆綁 SKILL 也需要一起退。`opus-subagent-workflow` bundle 案例——退 subagent 卻留下 bundle SKILL 空指向，後續搜尋觸發到 stale trigger。

**對策**：§4.4 步驟 6「若退的是 subagent，grep 有無 SKILL 專為它建立的 bundle，一併退」。

---

## phantom-agents-md-pollution

**問題**：`~/.claude/agents/` 底下的每個 `.md` 檔都會出現在主 loop 的「available subagents」清單中。留舊 / 測試 / seed md 會污染 dispatch 判斷。

**對策**：§3.6 明確——bootstrap 完成後 `~/.claude/agents/` 保持空，除非某個 custom subagent 有明確 documented 需求。§5 健康檢查對此目錄與 INDEX Custom subagents 段做交叉比對。

---

## circular-dependency-bootstrap

**特性**：本 SKILL 本身是 bootstrap kit 的一部分，可是 §3 又假設本 SKILL 已在機器上——邏輯上循環。

**現實解**：clean machine 上必須由外部把本 SKILL body 帶入（另一台機器、SMB seed、印出的紙、git clone `claude-skills` repo）。§3.3 明說此依賴，不假裝能解。一旦本 SKILL body 到位，其餘資產都可從本 SKILL body + `asset-storage-path` + `[[asset-governance]]` 三份組合再生。

---

## template-vs-live-drift

**特性**：`templates/DELEGATION-INDEX.template.md` 的 Script verbs 表是**當前實例快照**，不是 live source of truth。真實 verbs 清單一律以 `asset.ps1 -Action describe` 為準。

**Bootstrap 動線**：§3.2 直接 `cp` 範本到位——這是 seed，不是最終狀態。§5 健康檢查再對 `describe` reconcile drift。新機第一次跑 §5 幾乎必然發現 drift（因為 template 是 v1.1.0 快照、當前 asset.ps1 可能已加了新 verb），這是預期行為，照 §4.1 / §4.2 補齊 INDEX row 即可。
