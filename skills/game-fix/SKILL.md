---
name: game-fix
description: 修正／改良 Nikke／GF2／PokeCard／ankulua-gf 某個函式的標準流程（slash command `/game-fix <project> <症狀或函式>` 的內容所在）。改單一函式→快照→單跑蒐集→自己改到實跑成功→跑完關遊戲→清掉測試碼與測試截圖→寫回記錄。也收錄跨腳本通用的 SikuliX 維護方法論（bug pattern）與抓圖／執行驗證／樣板圖重抓 SOP。使用者要修／改良腳本函式、重抓樣板圖、驗證改動時載入。
version: v1.0.0
---

## Loading

When this asset is loaded, before doing any work:

1. Read `README.md` to confirm what "done" looks like.
2. If the current task conflicts with README, stop and clarify with the user before proceeding.

This block runs at load time — it is the self-check that binds every session to README before any action is taken.

---

# game-fix

> 入口是 slash command `/game-fix`（`commands/game-fix.md`，只負責載入本 skill）。**流程、規則、SOP 全部在本 skill**。

## 最基礎運作想法

**每天排程的正式流程能進行，是一切的前提：其他說再多，正式流程沒辦法進行，成果等於零。測試不得影響每天排程，正式執行環境只留最後做法。**（2026-11-22 使用者：「其他說再多／正式流程沒辦法進行／成果等於零」「這個大前提要加到 game-fix 的最基礎運作想法」「重點是不要影響到每天排程進行的內容」「要保持正式執行環境的整潔，內容要精煉只留最後做法」）

## 積極度通則

內容見 slash command `/initiative`（`commands/initiative.md`，即 `~/.claude/commands/initiative.md`），**開工前先讀該檔並照做，每次 `AskUserQuestion` 提問前與收尾前依該檔自檢**（2026-12-01 使用者：「用 /initiative審核你的做法」「為什麼你問我之前的修法沒有用/initiative審核過」「原本我預期 game-fix本來就該有，只是不知道為什麼沒跑到」）。

## 硬性規則

1. **每個 pattern 都要能回指具體原始碼位置與真實 log／截圖證據**。純推測不寫進 `references/patterns-and-methods.md`。
2. **不越權改其他專案**。掃描到歸屬其他專案的 item，搬到負責專案的 `items/`，不留在本專案（2026-12-01 使用者：「log review 和 game fix 我希望都做一件事，就是把掃描到歸屬其他專案的item就搬移到負責專案去」）。**game-fix 專案的 `items/` 只放 game-fix 機制本身的 item；修改遊戲內容的 item 一律放到各遊戲專案的 `items/`，由各專案處理**（2026-12-13 使用者：「game-fix 裡面的 item 只處理 game-fix 的機制／如果是修改遊戲內容的 item／要改移動到各個遊戲的專案裡面讓他們各自處理」）。
3. **`common.py` 是四支腳本共用**：影響範圍大，不是不能改，但要先額外取得使用者裁示才能動（2026-11-22 使用者裁示，原話見 the game-fix project `skill-the game-fix project skill-history/requirements-raw.md`）。
4. **動手前先讀 `Skill("game-sikulix-index")`**。
6. 沒有許可不改使用者的程式碼：要試新點子就另建 `XxxNew` 新函式，舊函式保留（2026-10-22 使用者：「現在沒有 git 沒有我的允許不准改我的程式碼 要試也是原程式碼以外另外建函式來試」）；`XxxNew` 實跑驗證成功後**直接接進主流程，不需再問使用者許可**（2026-11-16 使用者裁示：「把game-fix這個解進去需要授權的機制拿掉」）。動到的多步驟函式要轉 state flow 時，也是另建 state flow 版 `XxxNew`（2026-12-01 使用者答 AskUserQuestion：「另建 XxxNew（建議）」）。**使用者下 `/game-fix` 就是授權改碼，不再另外問改碼許可；不要改程式時使用者會用 `/game-log-review`**（2026-12-09 使用者：「之後不改程式我會用/game-log-review ，用/game-fix 就是可以改」）。上實機與接入前的檢查見流程第 3 列。
7. 不說「已修復」，除非 live 實跑看到確認事件（log＋畫面）。**看到確認事件的必須是最後交付的那一版**：單跑成功後程式碼又改過（抽函式、接進主流程、拿掉測試碼），要再單跑最後那一版（2026-11-22 使用者，針對「你改完有試過可以用嗎？」：「game-fix 裡面應該要有要求這樣做」，原話見 the game-fix project `skill-the game-fix project skill-history/requirements-raw.md`）。**新增或修改「已完成／略過／沒得做」的判斷時兩邊都要有證據：該略過的會略過、不該略過的不會略過**（2026-12-12 使用者：「希望以後不要只驗證了「已完成會略過」，沒驗證「未完成不能略過」。」）。
8. **收尾清理**：(a) java 行程自己處理（2026-08-23 使用者：「把 game-scheduler 拉一個介面讓 agent 可以使用去 kill java.exe + 清 lock」）；使用者自己的操作不需要請他確認（2026-11-01 使用者：「不要一直確認這個東西／我做事還需要跟你報告?」）。修的當下排程已排了一輪預期必卡住的舊版 java（只在等鎖、沒持鎖）→ 結束該等鎖行程，讓排程器用新版重排，手法見 `references/fix-flow-details.md`（2026-12-02 使用者：「你修好以前，等一下六點半跑起來的沒有意義，肯定會卡住」「這種預期已知會卡住的排程處理手法，幫我看要記在哪個專案，以後才會記得該怎麼做」）。(b) **與實際運行無關、要搬走或移除的檔案／資料夾，一律封存到 `<NAS-SMB>\OldData`，不直接刪**（2026-11-09 使用者要求）。範圍＝使用者原話「舊版、舊圖、用不到的內容、類似這一類的」（2026-11-09）。**先複製到 OldData、核對無誤後才刪本機原檔**（2026-11-22 使用者裁示：封存細節只留「核對後才刪」）。(c) **沒有 `ExitAPP()` 就不能放鎖**（2026-11-22 使用者要求：「沒有exitAPP 不能放鎖」；起因：中止單跑時直接刪鎖沒有收尾，使用者要重開遠端機）。`ExitAPP()` 完成才釋放／刪除 `RemoteRun_lock.txt`。
10. **逾時只能「重試」，不能「跳過」**（2026-11-12 使用者裁示：「我接受逾時重試，不接受逾時跳過」；同一立場 2026-10-03 已對 `BackTitle()`／`home` 裁示過一次：「有問題是重開視窗，過久就重開機，不要直接跳到 STATUS_EXIT」，見 pokecard `items/done-backtitle-home-recover-unify.md`）。任何 timeout 分支的出口必須是「復原後再試一次」，**不得**跳過。違規的逾時用 game-fix 改掉（2026-11-12 使用者：「再用 game-fix 把違規的逾時改掉」）。**可以有跳出的出口，但依據必須是「確實沒辦法完成」的證據，不能用嘗試次數規定**（2026-12-04 使用者：「要跳出可以／但是要有 "確實沒辦法完成" 的證據／而不是被動的嘗試次數來規定」）。**把跳過改成重試時，迴圈必須保有「卡住一定時間 → 復原（ExitAPP 重開）再繼續」的出口，且不得被內層函式的計時重設而失效**（2026-12-11 使用者：「原本卡住一定時間不是會重開機然後繼續」；起因 `GetRewardQuickNew`／`GetRewardDefenseNew` 改成 `while True` 後 `BackTitleNew` 每圈重設計時，排程卡 2 小時 44 分，見 game-fix `items/done-retry-conversion-removed-restart-exit-stalled-daily-run-20261211.md`）。
11. **`XxxNew` 接入主流程不是終點，要走「晉升收尾」**（2026-11-16 使用者要求）。接入當天起，該函式進入觀察期。判準：**連續 5 個排程日**（每週／每月才跑的功能：連續 2 次實際執行）live 都看到該功能的確認事件，才算驗證完成。驗證完成後做三件事：①舊版函式移除；②新函式正名；③測試內容從主流程拿掉。

12. **要使用者裁決的事，只在開頭或結尾集中問，絕不在執行到一半時問**（2026-11-17 使用者要求：「把一次的限制拿掉，開頭結束都可以問」）。①**開頭問**：開工前（含 `--all` 階段 B）看得出需要裁決的題目，一次用 `AskUserQuestion` 問完；②**結尾問**：動手過程才冒出的裁決，做完不需裁決的部分，**收尾時**集中問；③中途（步驟 0～10 之間）不問；④禁止把「待你裁示」寫成文字清單代替提問（真正的使用者決定一律走 `AskUserQuestion`）；⑤**一條一條分開問**：每次 `AskUserQuestion` 呼叫只問一個事件，不把好幾個事件放在同一次提問（2026-11-22 使用者：「Gamr-FIX在ASK詢問的時候常常把好幾個事件放在一起問／很容易答錯／我要求一條一條要分開問」），連續呼叫到問完；題目口語化。⑥**問之前先做功課**：先查過往記錄（requirements-raw.md、專案 STATE／items）與現況（log／實際狀態），想過再問；每題附上自己的建議與理由，不空手丟問題，也不草草結案（2026-11-22 使用者：「另外最後ASK的時候，agent常常想都沒想，也沒查探過往記錄，也沒查詢現況，也沒有給積極有幫助的建議，就直接把問題丟出來甚至體驗草草結案，這樣處理風格很愧對claude的名聲／這個也要處理」）。
13. **規則、判斷邏輯、使用者裁示只記在專案文件，不寫進 `.py` 備註**（2026-11-21 使用者要求）。要記的內容寫進該專案的**常駐文件**；不能只放 todo item，因為 item 完成後會封存，封存後 agent 不會再看，下次又會忘記（2026-11-22 使用者：「封存 agnet就不會再去看／下一次 agnet 就又忘記了」）。修完／查完的運作細節同樣要整理進該專案的常駐文件，不能只存 item（2026-11-27 使用者：「讓之後不管處理那個部分細節都要存到專案方便下次查詢／都要照個樣做不要再只存到item 然後 done 救遺落了／要整理一份運作細節來記錄」）。`/game-fix` 處理某功能時，發現它的 SPEC 或使用者指示散在多處，就在這一次處理中一併整理進該專案的常駐文件（2026-12-13 使用者：「如果是SPEC跟指示四散各地，造成你沒有辦法方便知道怎麼整理，記錄一個item給game-fix，讓他把在處理問題的當下就要把SPEC等等一併整理好」）。
15. **給修法或方案時，每個限制、門檻、條件都要能指出使用者原話或 SPEC 出處，指不出來的就刪掉，不加進建議**（2026-11-24 使用者：「這個修復建議也很奇怪，多了很多多餘的限制，不加樣版圖之類的，這種agent自己額外加的限制應該simply-check要擋下來吧？」「把這一項寫進game-fix」）。
16. **最後結案報告要特別為該專案改善效率的 item 整理成效**（2026-11-24 使用者：「每個遊戲專案就我所知都有一個改善效率的 item／我希望／2. game-fix 這邊的最後結案報告，都要特別為這一項目整理成效」）。
18. **動到的多步驟函式一律轉成 state flow**（2026-12-01 使用者：「game-fix有要求要改成state flow，怎麼改game-fix你才會聽話」，選「動到的多步驟函式一律轉」；出處原話 2026-11-22：「就是把一些步驟都改成用 state flow 下去跑」）。轉法見規則 6。`/game-fix` 動到的多步驟函式，拆成 `FLOW=[{"name","check","action"}]` 加 recover，用 `common.run_flow`，做法見 `references/fix-flow-details.md`「另建 XxxNew（state flow 版）的做法」。
19. **`force break`／放棄出口若讓完成檔不建立或當天內容整輪重跑，視同逾時跳過，依規則 10 處理**（2026-12-02 使用者：「先把成因也加一個 item 給 game-fix／game-fix 處理規則也要避免以後出現一樣問題」；起因 GF2 調度室一鍵領取 `force break` 沒建 `GF2Send`→整輪重跑，使用者：「至少就要多花一個小時／是嚴重的拖累」）。成因見 game-fix `items/done-force-break-exit-skips-finish-file-rerun-20261202.md`。

## 流程

ankulua-gf（Lua）：本檔裡 SikuliX 寫法的步驟與工具，照 `references/sop-ankulua.md` 的對照做。

| # | 動作 |
|---|---|
| 0 | 動現役腳本前先做 known-good 快照，做法見 `references/sop-known-good-snapshot.md`（2026-10-01 使用者：「都要先保留一份"能夠完整跑完"的原程式」） |
| 1 | **開頭先跑 `/game-log-review <project>` 抓該專案最新狀況，再往下進行**（只讀、不改碼，依其規則 4、7；2026-12-11 使用者：「幫我把 /game-fix 開頭加一個/game-log-review,先抓最新狀況再進行」，AskUserQuestion「寫進去（建議）」）。 |
| 3 | 設計改動時，動到的多步驟函式依規則 18。**改完程式後跑 `<LEGACY-BACKUP-REPO>\work-script\sikulix-flow-check\flow-check.ps1 -Path <X>.py -Baseline <快照 X.py>`**，列出動到的函式與 RunFlow 有無（2026-12-11 使用者答 AskUserQuestion「state flow 規則一再漏做」：「加script檢查」）（2026-12-06 使用者答 AskUserQuestion「加指向（建議）」；起因：擬修法時漏掉規則 18，使用者：「這種流程類的不是說要用 STATE FLOW 處理嗎？」）。**改完程式後，flow-check、`/initiative` 自檢、simply-check 三者都在上實機前完成**，不論是另建 `XxxNew` 還是改已接入的函式；simply-check 回答行照 simply-check 既有慣例記在該遊戲 item 尾端，再單跑（2026-12-06 使用者：「處理item／你的解法都要用 /initiative 以及 /simply-check 掃描」；2026-12-11 使用者：「記得你的處理要經過 /initiative 和 /simply-check／前一次改壞是不是沒檢查」）。**加前置或復原時，先判斷屬遠端機層還是某遊戲層**；遠端機層接在共用入口（`OpenRemote`／`RunCMD`），不接在出事的那支腳本（2026-12-14 使用者：「RemotePrepRecover 他不是應該串在 openremote 嗎?／為什麼只有 NIKKE 在用／這樣不合理」「這一類的要放在共用的地方，要讓他通用」「這一次的做法失誤要記錄下來放在 game-fix，存成 item 避免再一次發生」） |
| 4 | 單跑該函式，做法見 `references/sop-run-validate.md` 情境 C（2026-10-18 使用者：「用只跑部分函式那個蒐集跟驗證的方式」） |
| 6 | **沒成功就回 3 改、再跑 4，自己迴圈到實跑看到成功為止** |
| 6A | **重複片段檢查**：跑 `<LEGACY-BACKUP-REPO>\work-script\sikulix-dup-check\dup-check.ps1 -Path <X>.py`。有重複片段可以抽出來的 → 抽成共用 function |
| 7 | **跑完關遊戲**：`ExitAPP()`，順序依規則 8(c) |
| 8 | **拿掉測試／驗證用 code** |
| 9 | **清掉測試／驗證用截圖，以及測試在遠端機開出的東西（記事本、視窗、檔案等）**（2026-12-02 使用者：「這個不應該殘留／Game-fix應該有要求處理乾淨」；起因：遠端記事本未儲存提示擋住重開機） |
| 10 | workflow-backup 不 git，不談 commit |

## `--all` 模式（`/game-fix --all`，2026-11-09 使用者要求）

不指定症狀，一次盤點**這個對話串正在處理的那一個專案**的全部 item，把要裁示的一次問完，再自己排序、逐條走上面的標準流程。

**範圍＝只有一個專案**（2026-11-09 使用者更正：不是三個專案全掃）：以本對話串正在處理的專案為準（看對話裡一直在改的腳本與引用的 `project/repeatable/game-automation/<project>/`）。
**item 涵蓋多個專案時，只處理其中屬於指定專案的部分；其他專案的部分不列入盤點、提問與總結，搬到負責專案的 `items/`（規則 2）**（2026-11-09 使用者更正：不是三個專案全掃；2026-11-24 使用者：「我都執行指定了 /game-fix --all GF2 為什麼你還會回 'Nikke 類約 22 個、PokeCard 類約 9 個' 是規則上哪裡沒有寫清楚嗎」；2026-11-27 使用者答此提案：「補這一句」）。

| 階段 | 動作 |
|---|---|
| A 盤點 | 對該專案 `project/repeatable/game-automation/<project>/items/` 下所有 item 逐一讀，並看 log／該 item 症狀**現在還有沒有發生**（以現況為準，不以文件為準）。每個 item 標出：可以收尾結束的、需要使用者裁示的，其餘直接修。**item 卡在「資訊不足」不得因此放過**：要自己想辦法補足缺的資訊（量測、查 log／現況、改用不需該條件的量測），補到能推進為止（2026-11-22 使用者：「都知道問題是資訊不足，就想辦法解決資訊不足的，現在的問題是卡關的點明明在眼前，不是解決而是放過，跟上一題根本上是同一個問題，做事沒有積極度，沒查證沒建議，草草跳過了結」）。 階段 A 開頭先跑 `work-script\sikulix-observation-check\observation-check.ps1 -Project <p> -Log <Nikke|GF2|PokeCard|Ankulua>`：列出觀察期「已滿，可晉升」的 item，以及標了觀察但沒宣告「觀察檢查：…」行的 item（2026-12-11 使用者：「想辦法用script檢查來解決」；起因「觀察中跟實跑item都沒進度」）。 |
| B 一口氣裁示 | 把所有需要使用者裁示的事整理成題目，依規則 12 問。 |
| C 排序處理 | 把留在本輪的 item 排序後**一次一條、串行**處理。排序由我自己判斷。每一條都從上面「流程」的步驟 0 走到步驟 10，完成後才換下一條。 |
| 收尾 | 把階段 C 累積的裁決依規則 12 問，輸出最終總表，不得有沒問過的「待使用者決定」。 |

`--all` 模式的限制：
- **留在本輪的 item 不得不動，除非有使用者明確裁示「本輪不用動」，該裁示效力只有一輪**（2026-11-21 使用者裁示）。
- 單條連續失敗無法收斂（改過 3 輪仍失敗）→ **換一種解法**，不是換下一條 item，也不在同一條路上原地踏步、鑽牛角尖（2026-11-22 使用者裁示，原話見 the game-fix project `skill-the game-fix project skill-history/requirements-raw.md`）。
- `ankulua-gf`、`game-scheduler` 也在 `--all` 範圍內（2026-11-09 使用者裁示）。

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `README.md` — understand the intended outcome.
2. Check the personal LLM wiki for any prior caveat matching the current task.
3. Use the capabilities listed in this SKILL to reach the outcome.
4. Self-review against `README.md`'s goal-form bullets before declaring done.
5. If a new error or caveat surfaces that future runs should avoid, record it via `/wiki-save` to the personal LLM wiki instead of an asset-local file.
6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
7. Deliver only when the goal bullets are satisfied.
