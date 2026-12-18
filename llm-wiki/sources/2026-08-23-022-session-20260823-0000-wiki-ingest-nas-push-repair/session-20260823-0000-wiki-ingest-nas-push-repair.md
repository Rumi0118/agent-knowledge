---
title: llm-wiki Ingest 完成 + NAS push unpack-objects 修復
date: 2026-08-23
cwd: <LEGACY-BACKUP-REPO>
topics: [wiki-ingest, nas-git, bare-repo, push-repair]
status: raw
---

## §A 關鍵問題

從前一個 context 截斷處繼續跑 llm-wiki ingest（6 個 inbox 檔），並診斷修復 NAS git push 持續失敗（`unpack-objects abnormal exit`）。

---

## §B 結論・決策・解法

**Ingest 完成**
- sources/2026-08-23-004～009 共 6 個 source dirs，commit `38ce910`
- 新頁：`[[iPad Todo App]]`（NAS Node.js v12 Todo app）、`[[Wiki Save Skill]]`（補孤兒頁入 index）
- 更新：`[[Game Automation System]]` — Log 壓縮段、NAS 磁碟機對應表、NikkeCheck 工具、PokeCard bugs、OpenBox 演進時間軸
- Lint：孤兒頁 1 個（wiki-save-skill，2026-08-22 ingest 建立但漏加 index）→ 補入修復

**NAS push 修復**
- 根因：bare repo `objects/` 下殘留 `tmp_objdir-incoming-Q0ZzSN`、`-V8Txo2`、`-7ULfKg`（前次 push 中斷留下），`git unpack-objects` 每次遇到殘留目錄就異常退出
- 修法：PowerShell `Remove-Item -Recurse -Force` 清掉三個目錄 → push 成功
- 最終 GitHub + NAS 均同步至 `32d1306`

---

## §C 長期事實

**NAS bare repo push 失敗診斷流程**
1. `ping <NAS-IP>` 確認連線
2. `ls <NAS-WORK-SHARE>\claude-workflow-backup.git\objects\` 找 `tmp_objdir-incoming-*` 或 `maintenance.lock`
3. `GIT_TRACE=1 git push nas main` 看真正錯誤（連線失敗 vs unpack 失敗，現象不同）
4. 有殘留目錄 → `Remove-Item -Recurse -Force` 清掉再 push

**"Everything up-to-date" 假陽性診斷**
- 現象：`git push nas main` 說同步，但 NAS 實際落後
- 原因：之前失敗的 push 提前更新了 local tracking ref (`refs/remotes/nas/main`)，NAS 實際 ref 未更新
- 驗證：`git ls-remote nas main` 看 NAS 實際 hash
- 修法：`git update-ref refs/remotes/nas/main <nas-actual-hash>` 重設 tracking ref，再 push

**wiki ingest 孤兒頁預防**
- ingest 後 lint 應掃 `wiki/` 下所有 `.md` 對照 index.md，確認每頁都有 entry
- `wiki-save-skill.md` 在 2026-08-22 建立時漏加 index（index 仍顯示 14 pages）

---

## §D 踩雷

**NAS push 誤診為「連不上」**
觸發：`git push nas main` timeout（120s 預設）
現象：直接回報「NAS 暫時連不上，非阻塞」
根因：timeout 原因是 `unpack-objects abnormal exit` 讓 receive-pack 掛住，不是連線失敗
修法：timeout ≠ 連線失敗；先 ping，再 `GIT_TRACE=1` 看詳細錯誤，不用連線問題當預設解釋

**git push "Everything up-to-date" 假陽性**
觸發：前次 push 失敗（unpack error）但 local tracking ref 已被更新
現象：`git push nas main` 輸出 "Everything up-to-date"，NAS 實際落後 2 個 commit
修法：`git ls-remote nas main` 交叉比對 NAS 實際 ref；不一致時用 `git update-ref` 重設 tracking ref 再 push
