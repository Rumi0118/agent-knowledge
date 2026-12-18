# PURPOSE — start-mission

## 目標條目（整理版）

- 專責 session 的「開頭」——只做初始化，開完就退場
- 觸發後只做三件事：載入 `[[delegation-planning]]`、探查 permission-lifecycle 稽核狀態、輸出入口回報
- 不做中段編排，中段規則由 `[[delegation-planning]]` 一份 SKILL 承擔
- 不做收尾稽核，收尾動作全部由 `/close` 統一處理
- 觸發語完全新設：只認 `/start-mission` / `start mission` / `開始任務`；舊語（`啟用工作模式` / `work mode` / `開工` / `/start`）不再支援
- 中段不再有「每輪注入 12 行 routing table」的 hook 行為；hook 只做開頭一次
- 保留必要的環境相容性：CLI-only、hook 可選（沒 hook 也能靠 slash command 啟動）

## 非目標

- 不管中段執行時期的任何行為
- 不管 delegation-enhance / delegation-maintenance 的觸發時機（那全在 `/close`）
- 不做 domain routing 或衝突仲裁（沒有需要「跨規範仲裁」的空間了）
- 不做 mid-session on/off toggle（沒有需要「關閉」的東西——SKILL 隨 session 結束自然卸載）
- 不支援 Cowork surface（hook / settings.json / PowerShell 三者 Claude Desktop 都沒有）
- 不做 director 狀態機（開頭只是一次性動作）

## 設計決策

**① 從 work-mode v2.4.0 縮權而來，非改名**
work-mode 曾經承擔「編排 5 份規範 + 每輪路由注入 + Domain Routing」三層職責。使用者 2026-08-10 決定把 session 時間軸切成三段乾淨階段——start-mission 只管開頭、`delegation-planning` 只管中段、`/close` 統一收尾。這不是單純改名，而是責任範圍縮到剩一段。

**② 完全放棄 UserPromptSubmit 每輪注入**
work-mode 的核心強制機制是靠 hook 每輪注入 routing table（12 行）。新架構下沒有 routing 需求（中段只有 delegation-planning 一份 SKILL），持續注入變成純粹的 noise。整段 PERSIST 邏輯砍掉。

**③ 舊觸發語全部下架，不做 alias**
使用者原話「完全換新語，舊啟動語不再有效」。alias 相容性反而會讓新舊架構混用時出現狀態機不同步（例如 `/start` 觸發舊 flow 但下游 SKILL 已改）。

**④ Hook 保留一支但只保留 ENTRY 分支**
hook 對 `/start-mission` 的加速作用（自動探查 pending-audit + 注入 entry 提示）仍有價值；只是 PERSIST + EXIT 兩個分支砍掉。狀態檔結構同步簡化為 `{activated_at}`。

**⑤ 版本從 v1.0.0 起算**
本 SKILL 職責範圍與 work-mode 差距太大，不接續 v2.x 版本號。舊 work-mode 走 retire mode 封存作歷史。

---

## 使用者原話（逐字保留，不整理、不改寫）

> 我現在想要重新整理這邊的職責劃分
>
> 首先一開始的 work mode
> 他就只專心任務開頭就好了
> 開頭結束就結束了
> 後面他能幫我自己接上 workflow-orchestrator
> 幫我做任務規劃分派跟執行
>
> 最後執行完之後接著 close
> 把原本 work mode
>  delegation-enhance
> delegation-maintenance
> 這些都往後推到 close 負責
>
> 然後開頭 work-mode 改名叫 start-mission
> workflow-orchestrator 改名叫 delegation-planning

（決策題回覆 — 逐字）：

> 現在 work-mode 靠 UserPromptSubmit hook 在每一輪注入 12 行 routing table → **整個持續注入拿掉，只保留 SessionStart 開頭一次**
>
> delegation-enhance 與 delegation-maintenance 這兩份 SKILL 本身怎麼處理 → **保留為獨立 SKILL，/close 在收尾時 Skill(...) 呼叫它們**
>
> 舊的啟動語（「啟用工作模式」/「work mode」/「開工」/ /start）在新架構下怎麼處理 → **完全換新語，舊啟動語不再有效**
