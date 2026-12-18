---
name: project-sikulix-game-automation
description: "按鍵點擊遊戲自動化系統架構基準；game-scheduler semaphore deadlock修復完成(2026-08-08)；bat修復+finish semaphore+Ankulua設計邏輯記錄"
metadata:
  type: project
---



## 系統架構

兩套按鍵自動化系統，管理4款遊戲：

**Sikulix 系統**（`<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\`）
- `RebootV4.sikuli` — 24hr常駐執行，監測所有遊戲點擊狀況+定時觸發
- `libs\common.py` — 共用邏輯（無圖片操作）
- `libs\utility.sikuli` — 共用步驟（含圖片操作）
- 三款現役遊戲透過 **Chrome Remote Desktop** 連遠端筆電操作，各自執行環境不同：
  - `Nikke.sikuli` — 遠端筆電的 **PC 版程式**
  - `GF2.sikuli` — 遠端筆電的 **PC 版少女前線2追放**
  - `PokeCard.sikuli` — 遠端筆電的 **MUMU 模擬器**（Android 環境）
- 另有非現役但**保留**的 `.sikuli` 資料夾（2026-07-20使用者逐一確認）：`GF`(舊版少女前線client，已被GF2取代但仍要留)、`MobiDownload`、`Mp3Edit`、`sample`、`module`
- 已封存到 `_archived/`（2026-07-20使用者逐一確認不需要）：`RebootSyno`、`RouterFTI`、`SynoHelp`、`tempV4`、`SevenKnightsReBirth`（連同SKL打包輸出、殘留副本、AutoHotkeyScript的7K腳本，見下方專章）
- `libs\` 內另有 SikuliX 引擎本身的第三方binary（`sikulix.jar` 45MB + 一堆 `.dll`），非使用者自己的code

**SKL打包機制**（`Sikulix-new\SKL\`）：SikuliX可以把腳本打包成單一 `.skl` 檔，用command line執行，可同時跑多個。做法是同名 `.bat` 觸發同名 `.skl`（如 `GF2.bat`→`GF2.skl`），**只有已穩定運作的遊戲/工具才會走這個模式**。目前有 GF2、Nikke、RebootV4、SevenKnightsReBirth 的skl。這裡另外自帶一整份獨立的SikuliX引擎環境（`sikulix.jar`75MB版本與libs不同、`sikulixapi.jar`、`sikulixsetup-1.1.2.jar`、`cmd.exe`），以及大量`debug.log`/`hs_err_pid*.log`/`replay_pid*.log`。

**開發流程**：`PokeCard` 目前還沒有skl/bat，因為它是新開發、使用邏輯還在調整、尚未穩定——開發階段直接用 `Sikulix-new\sikulix.jar` 執行測試，等穩定後才會比照其他遊戲打包成skl+bat。

**game-scheduler.ps1（2026-08-02 部署）**（`<DROPBOX-ROOT>\Game\game-scheduler\game-scheduler.ps1`）
- WinForms 工具列常駐 tray app；開機啟動 toggle 透過右鍵選單管理（不需 Task Scheduler）
- 每 15 分鐘觸發：Ankulua / Bahamut / Nikke / GF2；PokeCard 手動觸發
- 已接手「何時觸發」排程職責；RebootV4 繼續擔任 24hr 看門狗（watchdog）

**Ankulua 系統**（`<DROPBOX-ROOT>\Game\Ankulua\`）
- 第四款遊戲（GirlsFrontline少女前線），跑在**本機夜神模擬器(Nox)**，用 Ankulua 操作
- 狀態：穩定運作、不再更新的舊遊戲，優先權排最後
- 監測與觸發：同樣併入 `RebootV4.sikuli` 管理（跨系統共用監測）
- code：`GirlsFrontline\*.lua`、`Auto1.lua`、`Auto2.lua`、`GeneralFunction.lua`、`Maintain.lua`

**AutoHotkeyScript**（`<DROPBOX-ROOT>\Game\AutoHotkeyScript\`）
- 輔助腳本，當初是為了協助 Sikulix 達成 Sikulix 本身做不到的步驟（例如 semaphore 操作）而寫
- `Ankulua\0AutoLog\Keep\` 內的 `ArknightsStop.exe`、`GunStop.exe` 就是這裡編譯出來的執行檔

## Dropbox 作為同步層的已知問題

當年設計把整套系統放在 Dropbox，主因是想要**遠端編輯可以同步回來**、**遠端電腦可以看到即時log**——那時候還不知道git是什麼，所以用Dropbox兼職版本同步。長期下來累積了兩個明確的痛點：

1. **Nox模擬器的log同步回主機時，偶爾會跟Dropbox卡住權限**，不確定是哪一端鎖住的。
2. **SikuliX專案資料夾偶爾會突然大量丟失圖片**，不確定是被哪一端刪掉的，過去都是手動從Dropbox線上版本歷史找舊檔救回來。

這兩個痛點是使用者「一直想找Dropbox替代方案」的直接動機（見 `TODO.md` 對應項目）。2026-07-20 嘗試把這個資料夾備份到Git時，另外發現Dropbox「Smart Sync線上專用」機制跟git不相容（見下方），這也從側面印證了Dropbox作為同步層對這套系統來說並不穩定。

### 根因統整 + 候選替代方案評估（2026-07-21補充）

**四個症狀可能是同一個根因**：Dropbox的Smart Sync/線上專用機制，靠NTFS reparse point（`FILE_ATTRIBUTE_RECALL_ON_DATA_ACCESS`）把檔案虛擬化成「看起來存在、實際內容要向Dropbox服務要」的佔位檔。這套機制在檔案被外部程序（Nox同步、git、遊戲自動化本身的Ending()流程）**頻繁寫入/建立/刪除/或Dropbox服務被強制關閉重開**時，容易出現race condition或狀態不一致，具體表現：
1. Nox log同步鎖定衝突
2. SikuliX圖片偶爾大量丟失（懷疑：佔位檔在某次同步/重連時被誤判為可回收，或本地快取被清空又沒即時補回）
3. Dropbox關閉重開留下殭屍行程（`taskkill /F`可能沒等到Smart Sync相關子行程一起收乾淨）
4. git物件寫入隨機失敗（已確認：`.git`內部資料夾被即時轉成reparse point）

**架構已確認（2026-07-21）**：遠端筆電**只負責跑遊戲本身**，不會有腳本或log在那一端——SikuliX腳本執行、log產生，全部都在**家用機本機**（透過CRD操作遠端畫面）。

**Dropbox真正的用途因此改寫**：不是「家用機↔遠端筆電」兩台機器互相同步，而是讓使用者**人在外面(不在家用機前)時，還能透過手機/其他裝置確認系統運行狀態**（看log）、也能臨時改一下腳本讓它同步回家用機執行。核心需求其實是「**離家時的行動裝置存取**」，不是「兩台固定電腦互相同步」。

**Synology Drive已知問題（2026-07-21，使用者親身經驗）**：使用者過去實際用過Synology Drive，遇到同步錯誤會**留存好幾份conflict複本、而且會不停增加**（同一檔案累積出多個conflict版本，不會自動收斂/清理）——這跟Dropbox的問題性質不同但同樣是可靠度風險，**Synology Drive因此從候選首選降級**。

**更根本的洞察**：Dropbox（佔位檔問題）+ Synology Drive（conflict複本不斷累積）踩到的都是「**持續雙向同步工具**處理**頻繁被改寫的檔案**（尤其是log，一直在被寫入）」這件事本身的通病——不管換哪套雙向同步軟體，只要log是用「雙向sync」的方式處理，都可能重蹈類似覆轍。

**關鍵設計原則（新）**：log的存取方向其實是**單向**的——只有家用機在寫，人在外面只是「看」，從來不會從手機端反向修改log。**單向推送（push）從設計上就不可能產生conflict**（conflict只會發生在雙方都可能修改同一檔案的情況）。應該把「code同步」（可能雙向，使用者偶爾會想從外面改腳本）跟「log可視性」（純單向，家用機→外部）拆開處理，分別選最適合的機制，不要用同一套雙向同步工具硬套兩種不同性質的需求。

**候選替代方案**（重新評估，拆成兩個獨立需求）：
- **Log可視性（單向，家用機→外部）**：不需要雙向同步工具，候選是任何「單向推送/複製」機制——例如排程把log複製/rsync到NAS再由NAS的App(DS file等)瀏覽、或簡單寫一支定期上傳的腳本、甚至用現有的NAS SMB分享搭配手機App讀取。因為單向，理論上不會有conflict累積問題，可靠度風險小很多。
- **Code同步（可能雙向，使用者偶爾想從外面改腳本）**：
  - **Syncthing**：點對點持續同步、開源、不做線上專用虛擬化，本地永遠是完整檔案。仍然有自己的conflict-file機制（`.sync-conflict-`），但業界口碑較成熟穩定；code變動頻率遠低於log，衝突機率本來就小很多。
  - **Git當同步層**：今天已經把code部分建了git repo，`git pull`/`push`本身就是為了處理「多方修改同一檔案」設計的機制（有明確的merge/conflict流程，不會無限增生複本），只是不是即時、需要使用者主動觸發。given code變動頻率低、使用者也已經在用git，這個選項可能比想像中更適合，值得認真考慮而不只是「半個方案」。
  - **Synology Drive**：降級為不推薦，除非有新資訊顯示上述conflict問題已經被解決。

**建議的處理方向**：
1. 把「log可視性」和「code同步」當成兩個獨立子問題分開解決，不要找一個工具想要一次滿足全部需求。
2. Log可視性優先評估**單向推送**方案（風險最低、conflict問題從設計上就不存在）。
3. Code同步部分，重新評估git是否其實已經夠用（使用者已有today建立的git repo經驗），如果覺得不夠即時再考慮Syncthing。
4. 不管選哪個，都先小範圍試點觀察一段時間，不要一次性大搬家。

**使用者提出的具體方向（2026-07-21）**：RebootV4這類腳本除非在開發過程，不然幾乎24hr常駐持續開著。既然如此，script+log可以整個搬到**本機非Dropbox路徑**執行，不再讓Dropbox即時監控這個高頻寫入的活著資料夾；另外寫一支**單向推送**腳本，定期把本機內容複製進Dropbox資料夾純供離家瀏覽。這個方向如果可行，可能直接取代掉「找Syncthing/其他雙向同步工具」的需求——代價是現有腳本裡大量寫死的Dropbox路徑（`sys.path.append(r"D:\Dropbox\...")`）要全部改，牽涉今天處理過的所有現役腳本，且`MoveLog.bat`/`DropboxEnd()`/`DropboxRun()`這套機制可能因此變得不需要。已另開TODO記錄，長期工程不急著動手。

**夜神(Ankulua)這邊的需求進一步拆解為兩條獨立單向通道（2026-07-21）**：
- **log：單向「出」**（本機→Dropbox），供離家瀏覽，可以是定期推送（例如每30秒一次），不需要即時
- **script：單向「進」**（Dropbox/外部編輯→本機執行位置），而且要求**偵測到變更就馬上同步進去**（不是固定週期輪詢，是change-detection觸發），因為使用者可能在外面用手機臨時改一行程式碼，需要盡快反映到正在跑的本機執行環境

**這個拆解的重要性**：log跟script完全是相反方向的兩條單向通道，同一個檔案不會同時被兩端修改，從設計上就不可能產生「雙向同步的conflict複本」問題（呼應前面Dropbox+Synology Drive都踩到的「雙向同步工具處理頻繁改寫檔案」通病）。這比原本設想的「code可能雙向」更明確，實作上也更簡單：一個是push-out（可以簡單排程/定期複製），一個是watch-and-pull-in（需要檔案變更偵測機制，例如FileSystemWatcher或輪詢比對mtime）。

**2026-07-21驗證實驗結果**：在夜神關閉的情況下（避免跟Nox產生額外交互干擾），建立獨立測試資料夾（`<GIT-DATA-ROOT>\dropbox_push_test\`本機來源、`Game\_dropbox_push_test\`Dropbox目的地），寫了一支PowerShell腳本模擬「每30秒更新一次本機檔案內容+單向複製進Dropbox」，跑15輪（約7分鐘），記錄每輪目的地檔案的reparse point屬性+內容是否正確，用來驗證使用者提出的「30秒一次推送頻率應該可以避開佔位檔問題」這個假設。**結果：15/15輪全數`is_reparse=False`(屬性穩定維持`0x20`純Archive，未被轉成雲端佔位檔)、`content_match=True`(內容無損毀)，假設得到初步驗證支持**。測試完成後已清除測試殘留（`<GIT-DATA-ROOT>\dropbox_push_test\`+`Game\_dropbox_push_test\`）。

**這個結果的侷限性（不能當完整證明）**：(1) 測試時長只有7分鐘，Dropbox的線上專用轉換觸發條件通常跟「檔案長時間未存取」或「本機空間壓力」有關，這種長時間尺度的風險這次沒測到；(2) 只測了單一小檔案重複改寫，沒有涵蓋當初git `.git`資料夾問題的真正觸發情境——**短時間內大量建立很多小檔案**（例如log的Detail截圖資料夾如果一次產生大量小檔案，風險輪廓可能不同）；(3) 測試期間Nox是關閉的，沒驗證到Nox本身同步機制介入時是否還一樣穩定。結論：「單向推送」這個設計方向本身得到支持，可以繼續往下規劃，但正式導入前建議針對「批次多檔案」+「長時間閒置」這兩種情境再做延伸測試。

**實作方向的演進（2026-07-21）**：達成「讓Dropbox不要用它的虛擬化機制干擾活著在寫的資料夾」，原本設想了兩條路：
- **方向A：改script/Nox的工作目錄**——把腳本實際讀寫的路徑搬到Dropbox監控範圍外的本機路徑，需要改動所有腳本裡寫死的路徑。使用者一度定案選這個方向。
- **方向B：改Dropbox自己的同步設定**——檔案位置完全不動。查證發現Windows有`CfSetPinState`(Cloud Files API, `cldapi.dll`)可以用腳本呼叫，理論上可行，但語意不確定(pin是否真的能避開race condition，還是只保證hydrated)且沒實測，暫不採用。

**最終定案（2026-07-21）：改用`com.dropbox.ignored`忽略標記，取代方向A/B**。使用者提出第三條路：script/log實際位置完全不動（省掉方向A裡「改所有腳本路徑」這塊最大的工程），改用Dropbox官方支援的`com.dropbox.ignored`擴充屬性(ADS)，讓Dropbox對這個資料夾徹底停止管理；另外用單向橋接腳本把log複製到一個**另外新建、仍正常同步**的鏡像資料夾，供離家用手機瀏覽——script的外部編輯也是反過來透過同一個鏡像資料夾+變更偵測腳本同步回本機。

**實測驗證（2026-07-21，完整通過）**：
- 用`Set-Content -Path <folder> -Stream "com.dropbox.ignored" -Value "1"`在這台機器的**PowerShell 5.1**測試(檔案層級+資料夾層級都測)，寫入/讀回都成功。網路上有討論說PS 5.1不支援這個功能，但實測沒有這個問題。
- **本機端確認**：File Explorer「狀態」欄位圖示變成灰色減號(忽略中)，明確區別於雲端專用(藍色雲朵)、完整同步(綠勾勾)兩種正常狀態。
- **雲端端確認**：dropbox.com網頁版檔案列表裡，設定忽略的測試資料夾完全沒有出現，證實真的從雲端/其他裝置移除。
- 測試資料夾(`Game\_dropbox_ignore_test\`)已清除。
- **附帶發現**：驗證過程中觀察到`Sikulix.dota.v1.4`、`Ankulua`這些現役工作資料夾平常顯示的是☁️線上專用狀態(不是綠勾勾完整同步)，只有被存取時才臨時下載內容——這跟一直懷疑的root cause(頻繁寫入 vs 佔位檔虛擬化的race condition)吻合，是額外佐證。

**待實作項目、`com.dropbox.ignored`的已知限制(跟script單向拉進通道仍未設計)完整清單記錄在`TODO.md`對應項目，這裡不重複列。**

## Log 機制

Sikulix + Ankulua **兩套系統的 log 統一存在同一位置**（[[home/project_sikulix_game_automation|本檔]]，使用者刻意這樣設計方便查找）：
- `Ankulua\0AutoLog\` — 基本log（給人讀）
- `Ankulua\0AutoLog\Detail\` — 詳盡內容，debug用：文件記錄+錯誤截圖+詳細log，單張截圖2~4MB，累積快。**重要**：`common.write_log(level="detail")`只寫這個資料夾，不寫基本log——`pic_click`每一次Found/Not Found/Failed、`run_flow`/`detect_stage`/`StepsRun`的stage訊息全部只在這裡，基本log看不到。檔名規則`<Project>_<yyyy-MM-dd>_Log.txt`（跟基本log同名同資料夾邏輯，只是多一層Detail\）。
- `Ankulua\0AutoLog\Keep\` — 固定設定/狀態留存，**含密碼等敏感資訊**，不可進Git

因為 Dropbox 容量有限，`Game\MoveLog.bat` 會在 script 觸發時自動用 `robocopy /mov` 把 `0AutoLog` 和 `0AutoLog\Detail` 搬到 NAS：`<NAS-SMB>\OldData\00 Old Game Log\Record{\Detail}`（來源實際路徑是掛載磁碟 `R:\CloudData\...` 對應同一個Dropbox位置）。

舊 log 到了 NAS 後，使用者目前手動用壓縮軟體依分類壓縮節省空間。

另外發現兩處散落、不在規劃內的log，暫不處理，待研究留存或封存：
- `Sikulix-new\debug.log`、`hs_err_pid*.log`（使用者確認沒在用）
- `Ankulua\` 根目錄下的 `0AutoLog2025-10-31_Log.txt` 等——疑似舊資料被Dropbox重新同步塞回來沒清乾淨

## Git備份（2026-07-20完成）

`<DROPBOX-ROOT>\Game\` 已建立git repo，工作目錄留在原地（Dropbox路徑完全不變，不影響任何腳本或Chrome Remote Desktop操作），但**git內部資料庫刻意搬到Dropbox監控範圍外**：

- 工作目錄：`<DROPBOX-ROOT>\Game\`（`.git`是一個指向外部路徑的文字檔，不是資料夾）
- git-dir實際位置：`<GIT-DATA-ROOT>\game-automation.git`（用 `git init --separate-git-dir` 建立）
- 為什麼要分開：Dropbox的Smart Sync機制會把頻繁寫入的資料夾即時轉成雲端reparse point，若`.git`留在Dropbox裡，git自己的物件資料庫寫入會隨機失敗（`Permission denied`）。工作目錄仍在Dropbox內是刻意的（保留遠端編輯同步+即時看log的原始需求），只有git的內部bookkeeping搬離。
- 遠端（雙重備份，比照workflow-backup模式）：
  - GitHub私人repo：`git@github.com:<GITHUB-ACCOUNT>/game-automation.git`
  - NAS bare repo：`<NAS-WORK-SHARE>\claude-game-automation.git`
- `.gitignore`範圍：只保留Sikulix-new所有`.sikuli`資料夾+libs自己的code(不含引擎binary)+SKL打包輸出(不含引擎環境)、Ankulua自己的lua code+image(不含0AutoLog/0ld Store/AllVersion舊版archive)、AutoHotkeyScript整個資料夾(排除debug.log)。約108MB。
- 過程中意外發現：Dropbox的線上專用(Smart Sync)佔位檔在Dropbox本身沒開的情況下讀取會失敗甚至產生損毀的複製結果（已實測），重開Dropbox後問題消失——呼應「Dropbox作為同步層的已知問題」章節。
- **重要限制（2026-07-27發現）**：git commit時**絕對不要用`git add -A`/`git add .`**——這個repo裡永遠有其他遊戲腳本的進行中修改混雜在working tree（例如某天檢查時同時有`Nikke.html`/`PokeCard.py/html`/`GirlsFrontline`圖片等處於modified/untracked狀態，都跟當下任務無關），一律只`git add`當次真正改到的檔案。

## 待處理TODO（本次對話建立，跨session可能遺失，之後對話需要時可參考此記錄重建）

1. **把 Game 資料夾整套按鍵系統備份到 Git**（因目前只靠本機+Dropbox備份，可靠度不足）
   - 納入：所有 `.sikuli` 資料夾（含非現役的留存用途）、`libs\common.py`+`utility.sikuli`（不含引擎binary）、`Ankulua\` 自己寫的lua code、整個 `AutoHotkeyScript\`
   - 排除：SikuliX引擎binary（jar/dll）、所有log（含Keep）
   - 子項：未來考慮把自己的共用code從「libs」這個沿用引擎資料夾名稱的位置，搬到獨立位置
   - 待確認：repo位置、remote選擇、.gitignore設定

2. **NAS舊Game Log依分類自動壓縮**（`<NAS-SMB>\OldData\00 Old Game Log`），取代目前手動壓縮流程。細節（分類邏輯、壓縮工具/格式、觸發時機）未定。

3. **清查並封存用不到的圖片資源**——遊戲改版後部分圖片已無引用但未清理。Ankulua那邊問題嚴重，Sikulix那邊可能有。細節（比對方式、封存位置）未定。

## common lib 兩代點擊函式現況（2026-07-20）

`common.py` 裡有新舊兩代點擊輔助函式並存：

- **新一代 `pic_click()`**：統一點擊函式，`find`/`exist`/`while` 方法找到/沒找到都會寫log（`while`模式「一次都沒找到」的缺口已於2026-07-20補上，detail層級）。**未來只保留這一代**。2026-07-20新增兩個模式擴充多匹配能力：`method="find_all"`（`findAll`包裝，不點擊，回傳match list或`return_count=True`時回傳數量）、`method="click_all"`（找出全部符合的圖依序點擊一輪，預設間隔1秒）——這是為了取代`safe_find_all`/`safe_click_all`（語意是「一次找/點所有符合的圖」，跟`pic_click`原本「找一個/點一個」不同，無法直接套代，所以擴充pic_click本身而非另外保留）。**簽名**：`pic_click(pic, sec=0, method="exist", random_click=True, region=None, max_click=10, delay=None, similarity=None, click_away=False, return_count=False)`（`common.py:212`）。`method="exist"`/`"wait"`底層呼叫SikuliX的`reg.exists(target,sec)`/`reg.wait(target,sec)`——這兩者都是「阻塞輪詢到timeout」語意，`sec`給大值時圖片真的不存在會死等滿`sec`秒，這是後面「Nikke加速計畫」的根因分析基礎。
- **舊一代**（`ExistClick`、`WaitClick`、`WhileClick`、`ExistClickRandom`、`WaitClickRandom`、`WhileClickRandom`、`safe_find_all`、`safe_click_all`）：決定**直接棄用**，不投資改善log，全部遷移成呼叫`pic_click`。`WhileClick`（死碼）、`ExistClick`、`WhileClickRandom`、`safe_find_all`、`safe_click_all` 已於階段A/B確認零呼叫後從`common.py`刪除。`WaitClick`、`ExistClickRandom`、`WaitClickRandom` 因為還有大量呼叫者（後續階段C~G）尚未刪除。

**⚠️重要發現（2026-07-20階段A）**：`Nikke.sikuli/Nikke.py`、`Nikke.sikuli/RebootV4.py`、`Nikke.sikuli/Nikke_Rumi_1813R_Nov-16-033136-2024_Conflict.py`、`GF2.sikuli/SevenKnightsReBirth.py`（此檔已封存，見下）這幾個檔案**自己在地重複定義了**`ExistClickRandom`/`WaitClickRandom`（Nikke.py還多了`WhileClickRandom`），根本沒呼叫common lib。這代表階段F執行前，掃描範圍不能只看`common.函式名`的呼叫次數，還要包含這些本地重複定義函式本身+呼叫它們的次數，真實工作量比原掃描估計的更大。

## SevenKnight/SevenKnightsReBirth 退坑封存（2026-07-20）

使用者確認SevenKnight跟SevenKnightsReBirth都已經退坑不玩，原本規劃的[遷移階段D]（184處random click遷移）取消，改為直接封存整套，全部用`git mv`保留歷史（commit `51d51e2`）：

- `Sikulix-new/SevenKnightsReBirth.sikuli/`（含SevenKnight.py+SevenKnightsReBirth.py+圖片）→ `Sikulix-new/_archived/SevenKnightsReBirth.sikuli/`
- `SKL/`裡的`SevenKnight.skl`、`SevenKnightsReBirth.bat`+`.skl`、`RunSevenKnight.bat` → `Sikulix-new/_archived/SKL/`
- 過程中發現的殘留副本（誤放在`GF2.sikuli/`和`RebootV4.sikuli/`資料夾裡的`SevenKnightsReBirth.py`/`.html`，跟GF2/RebootV4本身的現役檔案完全無關）→ `Sikulix-new/_archived/residual-copies/`
- `AutoHotkeyScript/`的`7KReboot.ahk`、`7KStop.ahk` → `AutoHotkeyScript/_archived/`

**確認安全**：封存過程完全沒有動到`GF2.py`/`GF2.html`/`SKL/GF2.skl`本身，GF2（現役少女前線）維持原封不動持續運作。[遷移階段C]範圍也因此縮減（移除`GF2.sikuli/SevenKnightsReBirth.py`那21次呼叫，因為整個檔案已經封存不需要遷移）。

`Ankulua/0ld Store/`裡舊版7Knights安裝檔、`Sikulix.dota.v1.4/`根目錄下的`SevenKnightPath.txt`+BlueStacks reg檔本來就不在git備份範圍內（前者已被gitignore排除、後者從一開始就不屬於Sikulix-new），不需要額外處理。

## 工具性質 .sikuli 資料夾逐一審核（2026-07-20）

依最新log活動時間+圖片檔名時間戳比對，把「非現役但保留」清單裡的工具腳本（非遊戲）一個一個跟使用者確認去留：

| 資料夾 | 最後活動 | 決定 |
|---|---|---|
| `GF.sikuli` | 2025-12-11 | 留存 |
| `MobiDownload.sikuli` | 2025-01-15 | 留存 |
| `Mp3Edit.sikuli` | 2017-06-27 | 留存 |
| `RebootSyno.sikuli`（+SKL打包） | 2023-10-16 | **封存** |
| `RouterFTI.sikuli` | 2023-02-21 | **封存** |
| `SynoHelp.sikuli` | 無圖片 | **封存** |
| `module.sikuli` | 無圖片 | 留存 |
| `sample.sikuli` | 無圖片 | 留存 |
| `tempV4.sikuli` | 2022-10-02 | **封存** |

封存前逐一確認過這4個都沒被其他現役腳本（尤其`RebootV4.py`）引用，全部用`git mv`保留歷史（commit `b784eb4`）。`RebootV4.sikuli`本身（24hr監測核心）不算「專案」，不在審核範圍內。

## Nikke.py 完整遷移 + 本地重複定義問題徹底解法（2026-07-20，遷移階段F）

原掃描只算`common.X`前綴呼叫，Nikke.py顯示23次。實際掃描後發現`Nikke.py`本地重複定義了`ExistClickRandom`/`WaitClickRandom`（該檔案內還重複定義了兩次`WaitClickRandom`，Python只認最後一個，屬於潛藏舊bug）/`WhileClickRandom`，光是bare呼叫（不透過common前綴）就有207次，真實規模是**226處**（10倍於原估）。

使用者決定不走「本地函式改寫成pic_click薄包裝」的省事捷徑，而是**229處全部直接改寫成`common.pic_click(...)`**，不留任何本地別名或中間層。

**技術做法**：這台機器沒有真的Python環境（`python`指向Windows Store假stub，只有Blender內建的一份，不適合用），改用**PowerShell寫一個括號/字串感知的掃描器**（不是天真regex）：
- 逐字元掃描找出呼叫的括號起訖（正確處理`Pattern("x.png").targetOffset(1,2)`這種巢狀括號當第一參數的狀況）
- 在頂層逗號切分參數
- 分兩輪處理：bare呼叫（本地版本行為：`click`+`sleep(2)`+額外點`(100,100)`）→ `delay=2,click_away=True`；`common.`前綴呼叫（呼叫的是共用版本，行為不同：`sleep(3)`、沒有額外點擊）→ `delay=3`無click_away——**兩種呼叫語法看起來像同一支函式，但底層實作行為不同，migrate時參數不能套同一組**，這是這次最容易出錯、也最重要的細節
- 套用前逐一驗證：行數前後一致（確認沒有多行呼叫被誤判）、19處line-targeted修改前逐行比對原文字完全吻合才動手（不吻合就丟例外中止，不會猜）

**過程中順便封存**了`Nikke_Rumi_1813R_Nov-16-033136-2024_Conflict.py`——檔名是典型Dropbox同步衝突留下的複本，確認零引用後封存。

**⚠️對階段G(GF2.py)的提醒**：GF2.py是現役+呼叫量最大的檔案(115次common前綴呼叫)，執行前務必先比照這次的方法**檢查是否也有本地重複定義函式**（本地bare呼叫可能讓真實規模遠大於115），不能直接沿用原掃描數字。如果也有同樣狀況，這次寫的PowerShell掃描器技術（括號/字串感知parser）可以直接複用調整。

`Nikke.py` 遷移完成後commit+push（`2f6bbfb`、`99283af`），**24hr觀察期進行中，尚未確認是否穩定**。

## GF2.py 完整遷移，7階段(A~G)遷移計畫全數完成（2026-07-20）

好消息：GF2.py**沒有**像Nikke.py那樣的本地重複定義問題，全部呼叫都乖乖走`common.`前綴，遷移單純很多，直接沿用階段F那支括號/字串感知PowerShell掃描器（regex改成專找`common.`前綴、參數對應改成「共用版本行為」：`delay=3`無click_away、`WaitClick`用`random_click=False`）。

- `common.ExistClickRandom`(34)+`common.WaitClickRandom`(78) → `method="exist"/"wait",delay=3`
- `common.WaitClick`(8) → `method="wait",random_click=False`
- 實際120處（比原估115略多）

**過程中抓到的潛藏bug**：第596行有一處裸呼叫`WaitClickRandom(...)`完全沒有`common.`前綴、GF2.py也沒有本地定義或`from common import *`，這個code path如果被觸發到會直接`NameError`。已一併修正遷移（等同順手修好一個從沒被抓到的舊bug）。

**踩到的陷阱（下次操作GF2.py要記住）**：`GF2.py`檔案最下面「今天要跑哪個任務」的區塊（`BackTitle()`/`LimitEvent()`/`exit(0)`等），是使用者自己手動用註解切換控制執行哪個任務，**不是固定不變的**。因為這是`GF2.py`第一次被commit（之前都因為「活著在跑會一直變動」被排除在每次commit之外），`git diff`比對基準是好幾小時前最初備份那個commit，會顯示這段「改變了」——**這是正常的，不是資料遺失或誤蓋**，純粹是因為之前從沒commit過這段的中間狀態。之後如果再看到這段顯示diff，先確認是不是使用者自己在切換，不要誤判成錯誤自己嘗試「修正」。

已commit+push（`1f8f9e6`），**24hr觀察期進行中**（GF2.py是遷移範圍裡量最大、最活躍的檔案，觀察期特別重要）。

**至此，2026-07-20當天決定的7階段(A~G)舊一代random click遷移到`pic_click`計畫全數完成**：A(死碼刪除)、B(低量函式+pic_click擴充find_all/click_all)、C(部分完成，GF.py依使用者指示排除)、D(取消，SevenKnight已封存)、E(RebootV4監測核心)、F(Nikke.py，含本地重複定義問題)、G(GF2.py)。`common.py`裡舊一代函式僅剩`WaitClick`、`ExistClickRandom`、`WaitClickRandom`因為還有`GF.py`(使用者指示不動)在用，暫不刪除定義。

## GF.py補做遷移 + Nikke.sikuli/RebootV4.py殘留稿封存 + common.py舊函式全數退役（2026-07-20，同日後續）

使用者改變主意，決定`GF.py`也一起遷移（原本階段C排除）。掃描確認GF.py跟GF2.py一樣沒有本地重複定義問題，21處呼叫（`common.WaitClick`11+`common.WaitClickRandom`7+`common.ExistClickRandom`3）用同一支階段F/G的括號感知掃描器直接完成（commit `db29061`）。

**順手做全專案掃描**，確認`common.py`剩下的`WaitClick`/`ExistClickRandom`/`WaitClickRandom`是否還有呼叫者時，**意外發現`Nikke.sikuli/RebootV4.py`（879行）也有跟`Nikke.py`一樣的本地重複定義問題**（`ExistClickRandom`59次+`WaitClickRandom`116次裸呼叫，規模跟Nikke.py本體相當）。這個檔案有自己的`common.init_paths(BasePath, "Nikke", reset_hour=4)`，內容跟現役`RebootV4.sikuli/RebootV4.py`差異達1153行，一度以為是Nikke專用的獨立監測腳本、需要跟Nikke.py同等規模的遷移工程。**跟使用者確認後，這個檔案其實從未被執行，是殘留/實驗稿**——已連同`.html`一起用`git mv`封存到`_archived/residual-copies/`（commit `d380c6b`），不需要遷移，省下一大筆工程量。

**教訓**：看到「內容跟現役版本差很多、有自己的init_paths」不代表就是活的——這個專案裡「放錯資料夾的殘留副本」比想像中常見（SevenKnight那邊已經抓到2個、這次又1個），之後遇到類似「看起來像但找不到執行入口」的檔案，優先問使用者確認，不要直接假設要花力氣遷移。

確認全專案（排除`_archived/`）已無任何現役呼叫後，`common.py`裡的`WaitClick`、`ExistClickRandom`、`WaitClickRandom`、`ExistClickRandomGo`四個函式定義已刪除（commit `18e730c`）。**舊一代點擊函式全數退役，`pic_click`是唯一入口**。

## common.py刪除4個舊函式後的24hr觀察：Nikke一次性crash + game-log-query.ps1工具（2026-07-20晚間~07-21）

刪除`common.py`裡4個舊函式後（20:49 commit），Nikke的下一輪執行（21:47:32 Start）在2分鐘後（21:49:35）撞到`Exception Error: 'module' object has no attribute 'ExistClickRandom'`後崩潰。**根因推測**：24hr常駐的行程在編輯前就已經把舊版`common`模組載入記憶體，Python/Jython的`import`同一行程只執行一次不會因檔案變動重新讀取，所以那個「記憶體裡還是舊版」的行程撞到已刪除的函式就炸了。**RebootV4的看門狗機制2分鐘內偵測到並自動重啟**（21:51:40），新行程正確讀到新版檔案，之後一路正常運作到23:43:12`Nikke_End`，沒有造成實質影響。

**教訓**：熱編輯24/7運作中的共用程式庫（`common.py`）有觸發這類一次性crash的固有風險，現有看門狗機制已經能自動處理，但下次類似的大範圍common.py異動後，要記得主動檢查一輪log確認有沒有類似的過渡期crash，不要只看「最新一輪有沒有跑完」就打包票。

**GF2.py後續確認（07-21）**：GF2當晚23:48:35那輪只跑19秒就中斷重啟，過程沒有任何Exception/Traceback，原因不明（可能是正常重啟循環，也可能跟改動有關，證據不足以下定論）；但緊接著23:48:54那輪已確認在隔天01:09:52正常跑到`GF2_End`，零錯誤。**Nikke和GF2都已各自驗證過至少一輪完整乾淨的執行，今天的7階段遷移+common.py舊函式清理目前判斷穩定。**

**建了 `game-log-query.ps1`**（`<WORK-SCRIPT>\game-log-query\`，家用機專屬，因為寫死了本機Dropbox路徑，不進workflow-backup共用工具）：查詢/篩選`Ankulua\0AutoLog`的log，把手動`grep`/`head`分析這套log時會踩到的地雷封裝起來——**最重要的一點：新記錄是插在檔案最前面（不是append），「最新」在檔案開頭不是結尾**，還有「`pic_click`的Failed/Not Found是正常記錄、不是錯誤，要跟真的Exception分開算」。原本6個action：`list-runs`(列出Start/End時間軸)、`show-run`(抓一輪完整內容)、`tail`(最新N筆)、`errors`(過濾真錯誤)、`search`(regex搜尋)、`summary`(健康度總覽：跑了幾輪/幾輪正常結束/真錯誤數)。2026-07-27新增第7個action`hotspots`（見下方「Nikke加速計畫」章節）。已用今天的Nikke log實測驗證，`summary`一個指令重現了上面這整段手動分析的結論。

**2026-07-20全專案掃描結果**（排除純註解行）：366處舊函式呼叫，分布10個檔案：

| 函式 | 次數 |
|---|---|
| `WaitClickRandom` | 235 |
| `ExistClickRandom` | 87 |
| `WaitClick` | 35 |
| `safe_find_all`/`safe_click_all` | 5+5 |
| `ExistClick` | 3 |
| `WhileClickRandom` | 1 |
| `WhileClick` | 0（純死碼）|

依檔案：`SevenKnightsReBirth.sikuli/SevenKnightsReBirth.py`(131,非現役)、`GF2.sikuli/GF2.py`(115,**現役**)、`SevenKnight.py`(53,非現役)、`Nikke.py`(23,**現役**)、`GF2.sikuli/SevenKnightsReBirth.py`(21,疑似殘留副本)、`GF.py`(13,已被GF2取代)、`RebootV4.sikuli/RebootV4.py`(9,**現役監測核心**)、`PokeCard.py`(4,**現役**開發中)、`Nikke.sikuli/RebootV4.py`(1,疑似殘留副本)、`utility.py`(1)。

遷移拆成7個風險分階段TODO（`TODO.md`裡 `[遷移階段A~G]`），依「死碼→低量函式→非現役檔案→現役小檔→現役大檔」排序，現役的`GF2.py`(佔全部呼叫31%)放最後。

## common lib 兩代點擊函式現況（2026-07-20）

`common.py` 裡有新舊兩代點擊輔助函式並存：

- **新一代 `pic_click()`**：統一點擊函式，`find`/`exist`/`while` 方法找到/沒找到都會寫log（`while`模式「一次都沒找到」的缺口已於2026-07-20補上，detail層級）。**未來只保留這一代**。2026-07-20新增兩個模式擴充多匹配能力：`method="find_all"`（`findAll`包裝，不點擊，回傳match list或`return_count=True`時回傳數量）、`method="click_all"`（找出全部符合的圖依序點擊一輪，預設間隔1秒）——這是為了取代`safe_find_all`/`safe_click_all`（語意是「一次找/點所有符合的圖」，跟`pic_click`原本「找一個/點一個」不同，無法直接套代，所以擴充pic_click本身而非另外保留）。
- **舊一代**（`ExistClick`、`WaitClick`、`WhileClick`、`ExistClickRandom`、`WaitClickRandom`、`WhileClickRandom`、`safe_find_all`、`safe_click_all`）：決定**直接棄用**，不投資改善log，全部遷移成呼叫`pic_click`。`WhileClick`（死碼）、`ExistClick`、`WhileClickRandom`、`safe_find_all`、`safe_click_all` 已於階段A/B確認零呼叫後從`common.py`刪除。`WaitClick`、`ExistClickRandom`、`WaitClickRandom` 因為還有大量呼叫者（後續階段C~G）尚未刪除。

**⚠️重要發現（2026-07-20階段A）**：`Nikke.sikuli/Nikke.py`、`Nikke.sikuli/RebootV4.py`、`Nikke.sikuli/Nikke_Rumi_1813R_Nov-16-033136-2024_Conflict.py`、`GF2.sikuli/SevenKnightsReBirth.py`（此檔已封存，見下）這幾個檔案**自己在地重複定義了**`ExistClickRandom`/`WaitClickRandom`（Nikke.py還多了`WhileClickRandom`），根本沒呼叫common lib。這代表階段F執行前，掃描範圍不能只看`common.函式名`的呼叫次數，還要包含這些本地重複定義函式本身+呼叫它們的次數，真實工作量比原掃描估計的更大。

## RebootV4 Dropbox鏡像robocopy移除 + SKL部署流程固化為SKILL（2026-07-24）

使用者發現 `RebootV4.sikuli/RebootV4.py` 裡有一段背景執行緒（每30秒跑一次 `robocopy /MIR` 把整個 `Game` 資料夾單向鏡像推送到 `<DROPBOX-REAL-ROOT>\Game`），懷疑干擾本機夜神(Nox)模擬器運作，已移除。

**確認的技術事實**：`SKL\<Name>.skl` 是對應 `<Name>.sikuli\` 資料夾內容打包成zip、改副檔名的輸出（實測位元組完全一致）。改動流程必須是：改 `.sikuli` 原始碼 → 用PowerShell `Compress-Archive`（這台機器沒裝`zip`指令）重新打包覆蓋 `.skl` → 解壓驗證 → git commit(只加真正改到的檔案，不能`-A`) → push `origin`+`nas`雙遠端。

這套流程已固化成SKILL `game-sikulix-skl-deploy`（`~/.claude/skills/game-sikulix-skl-deploy/`），之後改RebootV4/GF2/Nikke這類已打包SKL的現役腳本時直接呼叫，不用重新推導。呼應待處理TODO第1項「Git備份」——git repo本身2026-07-20已完成，這次是補上「改完之後怎麼正確部署回SKL」這塊當時沒記錄的操作細節。

## Nikke 加速計畫（2026-07-27，第一輪試行）

使用者2026-07-21定義的長期工程「改善遊戲腳本執行效率」正式啟動第一輪試行。核心問題：`pic_click(method="exist"/"while")`的`sec`參數若給大值、圖片又真的不存在，SikuliX的`reg.exists(target,sec)`底層是阻塞輪詢到timeout而非立即回傳，會空等浪費時間；`pic_click(method="wait")`失敗後，Nikke.py多處（`GetRewardOpen`/`FrontlineBaseEnterBase`/`InfiniteEnter`/`MissionSpeEnter`等）目前是整段重跑`BackTitle()`（全域重試），而非只重試失敗那一步。

**`game-log-query.ps1`新增`hotspots` action（第7個action）**：讀`Detail\<Project>_<date>_Log.txt`（不是基本log，見上方「Log機制」章節的更正說明），計算相鄰事件時間差找出耗時缺口Top N、統計`Failed`/`Not Found`次數排行。實作時發現**必須排除跨run閒置時間、以及`Semaphore detected, waiting for it to be released...`這類鎖排隊訊息**，否則排行榜會被「晚上沒在跑」「等鎖」這類非真實效能問題的雜訊淹沒——已在regex加`$BOUNDARY_LINE_PATTERN`排除。`-Top`/`-MinGapSeconds`為新增參數。

**實測結果排除`BackTitle()`/`EnterGame()`鏈**（使用者2026-07-27決定：這輪先不碰BackTitle，它是全域最常被呼叫的復原路徑，牽動面最大，即使量測顯示是熱點也留到下一輪）後，選定`FrontlineBaseRecycleRoomUpdateEnter`/`FrontlineBaseRecycleRoomUpdate`（`Nikke.py:519-541`）當第一輪試行目標：這是全檔案**唯一**已用`StepsRun`（較弱的全域重試機制）的地方，且被`FrontlineBaseRecycleRoom()`每天呼叫8次（Elysion/Missilis/Tetra/Pilgirm/Abnormal/Att/Def/Sup各一次，`Nikke.py:569-583`），改善效益會放大8倍。

**改寫內容**：`FrontlineBaseRecycleRoomUpdateEnter`(`Nikke.py:519`)把原本3步驟`StepsRun`（含`FrontlineBaseEnterBase()`+2張固定圖）改成`common.run_flow(FLOW, lambda: FrontlineBaseEnterBase())`，3個stage（`Enter_recycle_room`/`Enter_upgrade_tab`/`Select_category`）各自對應一張只在該畫面出現的特徵圖。**`FrontlineBaseRecycleRoomUpdate`外層自己的`StepsRun`維持不動**——它的steps裡有兩個stage共用同一張圖片(`Item`)，`detect_stage`無法安全區分，不符合PokeCard.py先例的「每個stage要有獨立特徵圖」前提，勉強拆開風險大於效益。`BackTitle()`本身完全沒改，只是原封不動被當`recover()`呼叫，跟PokeCard.py既有4處用法（`PokeCard.py:427-594`）一致。

**部署方式**：依`game-sikulix-skl-deploy`SKILL標準流程，git commit `f187a67`，已push origin+nas。**部署當下(2026-07-27 16:56)尚未經過任何排程實跑驗證**——commit時當天稍早兩輪排程(08:30/11:14)用的都還是舊版`StepsRun`（log裡有`[StepsRun][FrontlineBaseRecycleRoomUpdateEnter] step failed`可證實），新版要等下一輪排程(當晚21-24或隔天04-08)才會第一次真正執行，需要之後用`game-log-query.ps1 -Action search -Pattern "Enter_recycle_room|Enter_upgrade_tab|Select_category"`確認Detail log出現這些`run_flow`專屬的stage名稱（代表新程式碼真的跑到），而不是再看到`[StepsRun][FrontlineBaseRecycleRoomUpdateEnter]`字樣。

**⚠️重要教訓：即時連遠端環境測試的方法本身不安全**。2026-07-27嘗試用`game-sikulix-screen-capture`SKILL的模式建一支`NikkeRecycleProbe.sikuli`探測腳本（`utility.OpenRemote()`+截圖），依SOP正確取得`RemoteRun_lock.txt` semaphore鎖後執行，**但semaphore只保護「誰在操控畫面點擊」，不保護「同時寫檔案到`Ankulua\0AutoLog\Detail\`」**。第二次嘗試執行時（08:22-08:27），跟24hr常駐的`RebootV4`監控腳本自己對同一個Detail資料夾的寫入產生檔案鎖衝突，導致`RebootV4`在08:24:53、08:25:24兩次`CapturePic Error: [Errno 13] Permission denied`（可查`Ankulua\0AutoLog\Bahamut_2026-07-27_Log.txt`對應時間點的Exception記錄）。`RebootV4`本身在08:30:41自行復原，Nikke排定的執行接著在08:30:57開始，研判使用者當時察覺「排程的沒跑到」的異狀就是這次干擾造成的短暫延誤，沒有造成永久性損壞。**教訓**：任何會呼叫`common.CapturePic()`或其他寫入`Ankulua\0AutoLog\`（含Detail子資料夾）的探測腳本，即使正確走了semaphore鎖流程，仍可能跟`RebootV4`自己的監控寫入產生race condition——這類探測方式之後應避免使用，改成「部署後被動等真實排程跑、事後查log」這種零干擾的驗證方式。

**驗證結果（2026-07-28）：改動已生效且運作正常**。跨兩輪排程（04:02起跑、07:12watchdog重啟後那輪）的Detail log都出現`run_flow`/`detect_stage`專屬訊息：
```
check Enter_recycle_room / check Enter_upgrade_tab / check Select_category
detect Enter_recycle_room / current stage = Enter_recycle_room
run Enter_upgrade_tab / run Select_category
```
兩次都正確從`current stage = Enter_recycle_room`往後執行，全天**完全沒有出現`[StepsRun][FrontlineBaseRecycleRoomUpdateEnter]`字樣**，證實新程式碼確實執行、未觸發StepsRun回退路徑，也沒有任何跟這段相關的Exception。第一輪試行驗證成功。

**同一天log裡另外發現兩個跟這次改動無關的既有問題**（如實記錄，尚未處理）：
1. `07:11:09_Exception Error: global name 'InfinitePassGetCheck' is not defined`——`InfinitePass()`(`Nikke.py:262`)呼叫一個從未被定義過的函式，這個pre-existing bug 07-27當天也出現過一次，07-28第一輪(04:02起跑)因此在快跑完時崩潰，watchdog於07:12自動重啟後第二輪正常跑完，沒有造成資料損失。
2. 07-28凌晨04:22、04:30各出現4次`CapturePic Error: Permission denied`，檔名疑似路徑被錯誤拼接成畸形字串（如`042215_D:\Dropbox\Imag.png`）——這次使用者沒有跑任何探測腳本，跟上面「即時遠端探測」那次的成因不同，根因尚未查證。

**下一步（尚未完成，需要之後接手）**：
1. 比照GF2.py/Nikke.py遷移的24hr觀察慣例，再持續觀察1-2天確認長期穩定（目前只驗證了跨兩輪的單日結果）。
2. 記錄「如何判斷某段是否適合套用run_flow/detect_stage」的通用判斷準則（目前只知道「每個stage需要獨立特徵圖」這個PokeCard.py既有前提，`FrontlineBaseRecycleRoomUpdate`外層那個「兩stage共用一張圖」的反例也值得記錄），供之後套用到其他候選段落（`GetRewardOpen`/`FrontlineBaseEnterBase`/`InfiniteEnter`/`MissionSpeEnter`，以及留到下一輪評估的`BackTitle()`本身）。
3. 上述兩個新發現的既有bug（`InfinitePassGetCheck`未定義、`CapturePic`路徑拼接錯誤）跟Nikke加速計畫本身無關，尚未列入TODO追蹤，待使用者決定是否要另開項目處理。

## game-scheduler bat 修復 + finish semaphore 機制（2026-08-04）

### 事故根因
2026-08-04 凌晨排程 Nikke（04:00）、GF2（05:00）、Bahamut 全未啟動。

**雙重根本原因**：

1. **`cd` 未加 `/d` 旗標**：game-scheduler 以 `Start-Process cmd.exe` 呼叫 bat，cmd.exe 繼承 PowerShell 的 CWD（C: 磁碟）。舊寫法 `cd D:\...\SKL\` 只改 D: 的當前目錄，不切換作用磁碟，bat 繼續在 C: 跑，找不到 `runsikulix.cmd`，~1 秒結束。

2. **Dropbox Smart Sync 路徑短名執行問題**：即使 `cd /d` 成功，cmd.exe 仍無法以短名 `runsikulix.cmd` 在 Dropbox 路徑執行 .cmd 檔；必須用完整引號路徑。

**觸發時點**：commit `18be879`（2026-08-03 13:09）把 bat 從 `.skl` 格式改成 `..\Nikke.sikuli` 資料夾格式。舊 `.skl` 呼叫方式剛好繞開了這兩個問題。

### 修復內容（commit ba7e914，2026-08-04）

所有 6 個 bat（Nikke/GF2/Bahamut/Ankulua/PokeCard/RebootV4）統一改為：
```
cd /d <DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\SKL\
"<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\SKL\runsikulix.cmd" -r ..\<Name>.sikuli
```
注意：Nikke.bat/GF2.bat 另有 `echo [%date% %time%] Done. >> D:\GF2.txt`；RebootV4.bat 用 `call` 關鍵字呼叫。

### 診斷工具：D:\GF2.txt

Nikke.bat 和 GF2.bat 在 bat 結束後追加 `[timestamp] Done.`。  
**1 秒內出現 Done** = SikuliX 從未啟動（bat 中途失敗）；正常執行歷時數十分鐘。

### Finish Semaphore 機制（RebootV4.py 原始定義）

**檔案路徑**：`Ankulua\0AutoLog\Detail\<Project>_<Project>_<date>_Log.txt`  
例：`Nikke_Nikke_2026-08-04_Log.txt`、`GF2_GF2_2026-08-04_Log.txt`

**建立時機**：由 `common.Semaphore(path, "lock")` ONLY 在**遊戲 session 完整跑完**時寫入。不是 running log，不會在開始或進行中建立。

**辨識關鍵**：檔名 project 名稱**重複兩次**（`<Project>_<Project>_<date>`），一般 detail log 是 `<Project>_<date>_Log.txt`（不重複）。

**觸發邏輯（RebootV4.py check_project_need_start + game-scheduler Get-FinishSemPath 公式完全一致）**：
- Semaphore 不存在 → 今天尚未完成 → 觸發啟動
- Semaphore 存在 → 今天已跑完 → 跳過

RebootV4 裡 Nikke/GF2 的觸發是先確認 `RemoteRun_lock` 閒置，再確認 finish semaphore 不存在，才呼叫對應 bat。

## Semaphore deadlock 修復 + 設計刷新（2026-08-08）

### 事故根因（deadlock）

**根本原因**：`Invoke-Bat` 在 `Start-Process` 啟動 cmd.exe 之前，就已先執行 `Set-Content -Path $SemFile`（寫鎖）。
遊戲 script 啟動後會在最開頭呼叫 `Semaphore("wait")`，看到鎖 → 無限等待；同時 scheduler 等 process exit → deadlock。
Ankulua 當天卡了 66 分鐘（701 行 `Semaphore detected, waiting for it to be released...`），Nikke/GF2 實質上沒跑。

### 修復：Phase 1（scheduler 端）

`Invoke-Bat` 改為：
1. 移除 `Set-Content`（deadlock 根源）
2. 開頭加 `Test-SemFree` 守衛（防手動觸發疊跑）
3. 加 `try/catch` 包 `Start-Process`
4. 鎖的生命週期改由 scheduler 透過 `$script:RunningProcess` process tracking 管理

### 修復：Phase 2（5 個 game script 端）

移除 Nikke / GF2 / PokeCard / Ankulua / Bahamut 所有 `semaphore_file` 的 `wait`/`lock`/`release` 呼叫。

**技術陷阱**：
- Nikke/GF2/PokeCard 的 `finally:` 子句只有 release 一行 → 刪 release 後會留空 `finally:` → Jython SyntaxError，必須連 `finally:` 關鍵字一起刪。
- Ankulua/Bahamut 有巢狀 `try:` 結構（外層管 semaphore，內層跑遊戲邏輯）。移除外層 finally 後，內層 `try:` 缺少 `except`/`finally` → SyntaxError。修法：移除內層 `try:` 關鍵字，把整塊 code 從 8 格縮排改回 4 格。
- Bahamut 的 `common.Semaphore(finish_path, "lock")` **保留**——這是 finish semaphore（不同變數 `finish_path`，追蹤每日完成狀態），跟 running-lock 完全無關。

### Ankulua semaphore 設計邏輯（重要）

Ankulua 每輪的 semaphore 需求取決於情境：

| 情境 | 執行時間 | Semaphore 重要性 |
|------|---------|----------------|
| Nox 已在跑 → 直接點擊 | ~12 秒 | 低（鎖快速釋放） |
| Nox 未在跑 → `restartNox_inner()` | ~3-4 分鐘 | 高（重啟期間絕不能讓其他 script 動 Nox） |

目前設計（scheduler 持有鎖直到 process exit）天然處理兩種情況——快速跑完立即釋放，重啟跑完才釋放。Ankulua.py 本身不需要自己管鎖，scheduler 在 `Invoke-Bat` 呼叫前就已拿鎖。

**「後面再運作不需要 semaphore」是正確的描述**：Ankulua 只有在重啟 Nox 時（3-4 分鐘）才會真正「佔用」semaphore 讓其他遊戲排隊等；正常的快速點擊跑 12 秒內就釋放，不會對其他遊戲造成阻塞。

### RebootV4 完全退役

RebootV4 已從所有設計考量中移除：
- game-scheduler SKILL.md 無任何 `RebootV4` 參照
- `Watch-RunningProcess` 的 orphan lock 偵測不再過濾 RebootV4 行程
- RebootV4.py 的 `restartNox()` 舊版 semaphore 邏輯：**保留不動（純舊版參考，完全退役，不影響現行設計）**

### 驗證結果

- `12:44:25_Ankulua_Script start.`（無 "waiting for semaphore"）✓
- `12:48:44_Ankulua_Script done.`（完整跑完）✓
- `[12:49:17] Ankulua finished (PID=12296)`（Watch-RunningProcess 正確偵測）✓
- 第二輪 PID=2816 在 12 秒內完成（Nox 已在跑，快速退出）✓
- commit 66221b6，7 個檔案（SKILL.md + game-scheduler.ps1 + 5個 game script）