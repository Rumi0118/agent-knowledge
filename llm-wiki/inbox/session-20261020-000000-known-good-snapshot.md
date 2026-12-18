---
title: SikuliX／Ankulua 改腳本前的 known-good 快照規則與工具
date: 2026-10-20
cwd: <LEGACY-BACKUP-REPO>\project\repeatable\game-automation\sikulix-maintain-method
topics: [game-automation, sikulix, ankulua, known-good, rollback]
status: raw
---

## §A 關鍵問題
agent 改現役遊戲腳本前，必須先保留「能完整跑完」的原版；改壞時能立刻還原，避免有時限的每日任務跑不了（2026-10-01 使用者要求）。

## §B 結論・決策・解法
- 新增 SOP：`project/repeatable/game-automation/sikulix-maintain-method/sop-known-good-snapshot.md`；`agent/AGENT.md` 硬性規則新增第 5 條（沒有快照、沒寫 `KNOWN-GOOD.txt` 不准動手改）；`INDEX.md`、`requirements-raw.md`（使用者原話）、`runtime/PROCESS_LOG.md` 已同步。
- 新增固化工具：`<WORK-SCRIPT>\sikulix-known-good\known-good.ps1`，`-Action snapshot|restore|list`，`-Script Nikke|GF2|PokeCard|GF|GFSikuli`。
- 快照存 `D:\GameKnownGood\<Script>\<yyyy-MM-dd_HHmm>\`（刻意不放 Dropbox：容量吃緊且是 live 目錄），每支腳本保留最近 3 份；還原前現況自動另存 `broken-*`。
- 2026-10-01 實測：Nikke 快照 367 檔、GF（Ankulua）快照 1206 檔；兩者 restore 後與快照逐檔比對完全一致；證據不足時（如 GFSikuli 當日無 log）拒絕快照，exit 1。
- 快照資格 = 有 log 證據曾完整跑完，壞掉的現況不能當 known-good：
  - SikuliX 腳本：`0AutoLog\<Script>_<yyyy-MM-dd>_Log.txt` 有 `<Script>_End`（PokeCard 為 `complete run`）且無 Traceback／Exception。
  - GF（Ankulua）：`0AutoLog\GirlsFrontline_<Mon>_<DD>.txt` 最近 90 分鐘有 `ExitGame end` 且無 Fail／Alert（90 分鐘門檻是自訂值，未經驗證）。
- 有時限任務守則：每日任務時限內不把未驗證改動部署到 live；新版連續成功跑完一次前，舊快照保留。

## §C 長期事實
- **GF 現役版本是 Ankulua(Lua)**，跑在 Nox：`<DROPBOX-ROOT>\Game\Ankulua\GirlsFrontline\*.lua` ＋ `Ankulua\*.lua`（GeneralFunction/Auto1/Auto2/Maintain）。SikuliX 的 `GF.sikuli` 是低頻舊版，工具裡叫 `GFSikuli`。
- Ankulua GF 約每 7 分鐘循環一次，沒有每日單一結束標記；log 新紀錄在最前面，格式 `2026 Oct 01 HH:mm:ss message`，檔名 `GirlsFrontline_Oct_01.txt`（與其他遊戲的 yyyy-MM-dd 不同）。
- GF 快照排除 `GirlsFrontline\AllVersion\`（20MB 舊版 zip），保留 `image\`（43MB）。
- 其他腳本專案（nikke/gf2/pokecard）的 `agent/AGENT.md` 未加入指標（依 sikulix-maintain-method 硬性規則 2 不代改），待各專案自行加。`commands/sikulix-maintain-checklist.md` 也尚未加入口。

## §D 踩雷
- 在 PowerShell 5.1 以腳本內含中文的 `.ps1` 執行 → 檔案無 UTF-8 BOM 時中文被當 ANSI 讀成亂碼，連 `throw` 訊息與 `KNOWN-GOOD.txt` 都壞 → 腳本存成 UTF-8 with BOM（`printf '\xef\xbb\xbf' | cat - f > tmp`）；用「無 BOM 的 patch 腳本」去改它也會把新中文寫壞，整份重寫最穩。
- PowerShell `-match` 會覆蓋 `$Matches` → `if ($Matches[2] -match 'Fail|Alert' -and $Matches[2] -notmatch '...')` 第二個條件讀到空值，排除條件失效，GF 被誤判有 10 筆失敗 → 先 `$msg = $Matches[2]` 再比對。
- Ankulua GF log 每個循環都有 `Snapshot Alert: GFTitleGFExitGame`（正常 ExitGame 快照）→ 若把 `Alert` 一律當失敗，永遠拒絕快照 → 偵測時要排除這條。
- 這台機器 `python` 是 stub，heredoc 跑 python 編輯檔案會靜默失敗（檔案沒被改）→ 用 Edit 工具或 PowerShell。
- 權限 hook 會擋 `rm -rf`（`[permission-lifecycle] BLOCKED`）→ 測試殘留（`D:\GameKnownGood\Nikke\2026-10-01_2023`、`broken-*`）需使用者手動刪。
- 把 `GF` 當成 `GF.sikuli`（沒查就假設）→ 使用者糾正「Ankulua 跑的才是真的在跑的」→ 涉及遊戲腳本前先確認哪個版本是現役（game-sikulix-index 有寫 GF.py 是低頻、Ankulua GF 才是 Nox 現役）。
