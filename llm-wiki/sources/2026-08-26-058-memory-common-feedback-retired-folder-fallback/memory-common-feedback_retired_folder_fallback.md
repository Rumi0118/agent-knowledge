---
name: feedback-retired-folder-fallback
description: "rm -rf 被 permission-lifecycle hook 硬擋時，改用 mv 移到 <WORK-SCRIPT>\_retired\<name>-<date>\，不重試被擋指令也不急著請使用者手動跑"
metadata:
  type: feedback
---

當 `rm -rf`（或其他遞迴刪除）被 `permission-lifecycle-hook` 的 PreToolUse 硬擋（`[permission-lifecycle] BLOCKED -- rm -rf is destructive`）時，**不要一直重試同一條被擋的指令**，改用 `mv`/`Move-Item` 把整個資料夾移到 `<WORK-SCRIPT>\_retired\<name>-<YYYY-MM-DD>\`（保留原始名稱+日期後綴避免撞名）。這個動作不算刪除，不會觸發硬擋。

**Why:** 2026-07-24 退役 `work-sync.ps1` 時，兩份資料夾（`workflow-backup/work-script/scripts/work-sync/` + `work-script/scripts/work-sync/`）都被 hook 擋下，一開始請使用者到自己的終端機手動跑 `rm -rf`。使用者接著提出更好的做法：不要刪除，移到工作資料夾的垃圾桶/history 位置——這樣既繞開了硬擋（`mv` 不是硬擋範圍），又保留了實際內容可回頭查，比直接刪除更安全、也不需要使用者離開這個 session 去手動操作。之後就固定用這個模式：

```bash
mkdir -p "<WORK-SCRIPT>\_retired"
mv "<要退役的資料夾>" "<WORK-SCRIPT>\_retired\<name>-<YYYY-MM-DD>"
```

若該資料夾同時也是 `workflow-backup` git 追蹤的內容，`mv` 出去之後 git 會把原路徑標記成 `D`（deleted），照常 commit/push，GitHub／NAS 上的 tracked tree 就會反映「這個路徑已移除」——`_retired` 底下的實體檔案本身**不需要**、也**不應該**進 git（它是本機 side-channel 保存，不是給另一台機器同步的東西）。

**How to apply:**
- 看到 `rm -rf` 被 hook 擋下時，第一直覺是「改用 `_retired`」，不是「請使用者手動跑」——後者是繞不開真正刪除需求時的次選，不是預設路徑
- `_retired` 底下不用額外分類，資料夾名稱本身（含日期）就是索引；量大到需要整理時再考慮
- 這條只管「整個資料夾/多檔案的退役」——單一檔案的 `rm -f`（非遞迴）本來就不會被這條 hook 擋，直接刪即可，不用套用這個流程
- `_retired` 本身是本機暫存性質，不是永久保證存在的位置；使用者若之後要求「真的清掉」，那時才用使用者自己的終端機做真正的刪除
