---
name: creditcard-statement-sync
description: 把 <CREDITCARD-DIR> 資料夾內的信用卡帳單 PDF 解密、判讀消費明細並寫入 Google Sheet 記帳試算表，同時支援每月新增分頁與更新公式參照。當使用者要求「處理信用卡帳單」「記帳」「匯入信用卡消費」或「新增下個月分頁」時使用。也支援讀取使用者已登入的網路銀行頁面（目前驗證：玉山），把存款帳戶當月異動記入Sheet。也支援信用卡繳款核對：繳款前確保交易紀錄完整、繳款後比對Sheet應繳金額與實際銀行轉帳記錄是否一致。同時會把資料夾內非信用卡帳單的保單/電信類PDF依檔名樣式歸檔到對應的Dropbox資料夾（保費／保費餘額／電信）。
license: MIT
metadata:
  hermes:
    tags: [finance, google-sheets, pdf, automation, powershell]
    category: productivity
version: v1.0.0
---

## Loading

When this asset is loaded, before doing any work:

1. Read `README.md` to confirm what "done" looks like.
2. If the current task conflicts with README, stop and clarify with the user before proceeding.

This block runs at load time — it is the self-check that binds every session to README before any action is taken.

---

# creditcard-statement-sync

## 觸發條件

- **手動**：使用者說「處理信用卡帳單」/「幫我記帳」/「匯入 <CREDITCARD-DIR> 的帳單」→ 執行完整判讀寫入流程
- **手動**：使用者說「新增下個月分頁」/「開新月份」→ 只呼叫 `creditcard-sync.ps1 -Action new-month`
- **手動**：使用者說「幫我把玉山網銀這個月的進出記到文件」/ 已登入某銀行網銀並要求記帳 → 走「網銀讀取流程」
- **手動**：使用者說「我轉帳繳完信用卡費了，幫我對一下」/「核對繳款」→ 走「信用卡繳款核對流程」階段2
- 不自動觸發、不排程，見 README「使用限制」

---

## 執行前置需求 — 一次性集中確認（重要，v1.3.0起）

開始執行本 SKILL 任何流程前，**一次性列出所有需要使用者配合的前置條件**，不要分好幾輪一次問一件事——網銀有登出倒數計時，來回等待容易導致逾時被登出、要重新登入。

常見前置條件（依實際要跑的流程挑相關項目一次問完）：
- 信用卡PDF流程：`<CREDITCARD-DIR>` 資料夾內的PDF是否都已放好？
- 網銀讀取流程：使用者是否已經登入該銀行網銀、且已切換到「交易明細」頁面？在哪個瀏覽器分頁？

若使用者已經在對話中主動提供這些資訊（例如直接說「登入了」「同一個Chrome視窗的另一個分頁」），直接採用，不要為了走流程形式而重複確認已知資訊；只問還缺的部分。

---

## 網銀讀取流程（純存款帳戶，如玉山，v1.3.0起）

跟信用卡PDF流程共用同一套「Claude判讀、Script機械寫入」分工與同一個 `write-transactions` 寫入介面，差別只在資料來源改成 Claude in Chrome 讀取使用者已登入的網銀頁面，而非PDF文字。

**適用範圍**：Sheet表頭F:AA裡屬於「存款帳戶」的欄位（現金/玉山/永豐/台新/匯豐/郵局/中信等），不是信用卡欄位。目前只實測驗證過玉山（E.SUN），其他銀行網銀介面未測試，遇到時要重新摸索該行網站結構（無法假設跟玉山一樣）。

**流程**：
1. **使用者自行登入**：Claude不做也不能做網銀登入（帳密輸入必須使用者自己操作）。玉山網銀（https://ebank.esunbank.com.tw/index.jsp）的session**綁定單一瀏覽器分頁**，不透過cookie跨分頁共享——若在既有登入分頁之外另開新分頁導向同網址，會顯示「您可能已在其它頁籤或相同瀏覽器上登入」而非已登入畫面。**做法**：用`tabs_create_mcp`開一個新分頁，請使用者在**這個分頁裡**登入，登入後的session才會被Claude in Chrome看到。
2. **導航到交易明細頁**：玉山網銀實測路徑「臺幣存匯 → 選帳戶(如台幣綜存) → 右側下拉選單 → 交易明細」，查詢期間選「最近一個月」較穩妥（涵蓋月初的少量前一月交易，供比對）。
3. **讀取內容**：玉山網銀是舊式frame/iframe架構，`read_page`/`get_page_text`對iframe內容讀不到（回傳空或報錯），**一律改用`computer`的`screenshot`+`scroll`組合肉眼讀取**，逐段捲動擷取「交易日期時間/摘要/提/存/帳戶餘額/對方銀行代碼帳號/轉帳留言」欄位的完整表格內容。網銀有登出倒數（畫面上方顯示剩餘秒數+「重新計時」按鈕），操作間隔較長時要先點「重新計時」續命再繼續讀取。
4. **判斷哪些是新交易**：先讀該帳戶欄位（如玉山=G欄）當月分頁的row2(總計)/row3(上月帳款總計)/row4(本月已記加總)。**不要用「是否已有其他形式的紀錄」判斷是否跳過**——第5-19列固定項目（信用卡繳款追蹤/房貸/保費/薪水）只存在D欄（顯示/備查用途），完全不會加進row4的`SUM(第5列:第96列)`。真實金流若從沒被寫進第20-96列的交易列，row2永遠對不上真實網銀餘額；除非能證明row3的基準值本身已經涵蓋這筆金流效果（見下一點會計月份規則），否則要以交易列寫入。**驗證方式**：試算`row3 + Σ(準備寫入的交易)`，跟使用者提供/截圖看到的網銀「當下實際餘額」比對，應分毫不差；對不上要如實回報差異金額，不要悶著頭猜測或跳過。
5. **會計月份歸屬（重要，不能只憑交易日期）**：使用者記帳採「會計月份」概念，不是嚴格依日曆日期。實測案例：7/1房貸扣款(-40,000)、7/2房貸分擔入帳(+20,000)日期都在7月，但使用者仍記在6月(2606)分頁。**判斷原則**：遇到月初(通常1-3號內)且金額對應「還款/房貸/保費/月結型」性質的交易，要主動跟使用者確認「這筆算上個月還是這個月？」，不要自行假設用日曆月份分頁。
6. **分類判斷經驗（網銀特有）**：ATM提款（不論同行/跨行/跨提優）沒有其他更明確線索時，使用者慣例分類為「吃飯」（提領現金多半用於現金消費場景），除非使用者另外說明用途；轉帳留言/對方帳號欄位若有清楚描述（如「房貸分擔」）可直接採信作為merchant欄位內容，無法判斷用途的要問使用者。
7. **寫入**：整理成跟信用卡流程相同格式的JSON（`date/merchant/amount/card/category`，`card`填帳戶名稱如「玉山」），批次預覽給使用者確認後，呼叫`creditcard-sync.ps1 -Action write-transactions -Month <月份代碼> -BodyFile <path>`——寫入機制完全共用，不需要改script。

---

### 玉山新版網銀（2026/9/22 改版後，2026-10-01 實測，**取代上面第 2、3 點的舊做法**）

舊版是 frame/iframe、`get_page_text` 讀不到、只能截圖捲動；**新版已改成一般頁面，可以直接讀文字，不需要截圖捲動**。
1. 使用者在 Claude 開的分頁（`navigate` 到 `https://ebank.esunbank.com.tw/index.jsp`）登入後，首頁會顯示臺幣活存餘額。
2. 導航：右上「所有服務」→「臺/外幣存匯 → 帳戶總覽與明細 → **交易明細**」（網址 `https://ebank.esunbank.com.tw/esb/deposit/transaction-enquiry/tw`），預設就是「臺幣綜存」帳戶、「近3個月交易明細」，不用另外選期間。
3. **讀取：`get_page_text` 一次拿到近 3 個月全部交易**（日期時間、摘要、提/存、金額），照時間倒序排列；頁面頂端有「臺幣帳戶總額」＝當下實際餘額。
4. **對方帳號／轉帳留言／每筆交易後餘額** 在「展開」按鈕裡：用 `find` 找「<摘要> expand button」取得 ref → `computer left_click ref=...` 展開 → `javascript_tool` 讀 `document.body.innerText` 取出（展開後會多出「轉帳留言／存摺備註／銀行代號/帳號／帳戶餘額」）。**「帳戶餘額」讓你能直接驗證分頁起點**：例如 `2609!G3`(=231,956) 剛好等於「9/3 13:22 轉出 470」之後的餘額 231,486 加回 470。
4b. **展開列的操作心得（2026-10-01）**：`find` 回傳的 ref 用 `left_click ref=` 常常沒反應；改用**座標點箭頭**（螢幕截圖座標＝0.6 縮圖座標 ÷0.6）。展開有動畫，點完要 `wait` 1-2 秒才讀得到內容，且展開後下方列會被往下擠，**由下往上點**或每點一列就重新截圖；列在畫面外要先 `scroll` 再點。展開後用 `javascript_tool` 讀 `document.body.innerText`，以兩筆交易時間字串為頭尾 `slice` 出該段即可。登入首頁的「所有服務」選單開啟後要等 2 秒再點「交易明細」。
5. **⚠️ 使用者登入後，Claude 只能用「頁面內點擊」導航（所有服務 → 交易明細），絕對不要用 `navigate` 直接載入網銀深層網址**（2026-10-01 踩到）：玉山把這視為第二個登入，顯示「您的網路銀行無法登入…您可能已在其他頁籤或相同瀏覽器上登入」，使用者的登入被踢掉，要重新登入一次（頁面上的「按此登出」是登出使用者帳號，Claude 不點，請使用者自己處理）。回到首頁再點選單就是安全的。
6. 登出倒數 300 秒（頁面上「N 秒後自動登出，點擊重新計時」）；取完文字再慢慢分析即可，不用在網銀頁面停留。
7. **驗證方式（取代人工對帳）**：`G3 + Σ(寫入的 G 欄交易 + 固定區塊 G16-18)` 必須等於頁面頂端的「臺幣帳戶總額」，分毫不差（2609 實測：231,956 → 153,801）。
8. **固定區塊填法（2609 驗證，與 2608 同一模式）**：房貸／保費／薪水填 `G16`/`G17`/`G18`（`B` 欄填發生日，如「10月1日」「9月30日」），**不要另開交易列**；月薪的第二筆（如 9/24 的 30,037）才用交易列記，兩邊不重疊。當月分頁涵蓋「該月 29 日後的薪水」＋「下個月 1 日的房貸/保費」；下個月 2 日的房貸分攤（+20,000）與 2 日的信用卡繳款，若今天還沒發生就先不記，發生後再補。

---

## 信用卡繳款核對流程（v1.4.0起）

信用卡繳款這件事分兩個階段，各自要做的事不同：

### 階段1（繳款前）：確保應繳金額正確

前提條件（都是既有SKILL能力，繳款核對前必須先確認已完成）：
- 該卡本期消費已完整記入Sheet（透過『完整流程（信用卡帳單匯入）』或其他方式），使該卡欄位row4(=SUM(row5:96))正確反映本期新增消費
- 使用者要繳款的來源帳戶（如玉山）當月交易也已經是最新狀態（透過『網銀讀取流程』）

這階段本身不是新流程，只是強調：階段2的核對建立在這兩個前提資料都準確的基礎上，資料不準時階段2的核對結果沒有意義。

### 階段2（繳款後）：核對是否正確繳款

**Sheet結構關鍵發現（『對角儲存格』機制，先前完全沒被記錄）**：月分頁第5-15列的「信用卡繳款追蹤」區塊，每張卡在『自己的欄位』跟『自己在這份清單中對應的列號』的交會格，是使用者手動填入「已繳金額」（正數）的地方，填入後會讓該卡`row4=SUM(該欄col5:col96)`歸零（因為已繳金額跟本期消費金額互相抵銷），代表這期已繳清。列號與欄位對照（依D5:D15標籤順序）：

| 卡別 | 列號 | 欄位 | 對角儲存格 |
|---|---|---|---|
| 匯豐信用卡 | 5 | Q | Q5 |
| 國泰信用卡 | 6 | V | V6 |
| 星展信用卡 | 7 | R | R7 |
| 第一信用卡 | 8 | U | U8 |
| 中信信用卡 | 9 | S | S9 |
| 富邦信用卡 | 10 | T | T10 |
| KGI信用卡 | 11 | X | X11 |
| 元大信用卡 | 12 | Y | Y12 |
| 台新信用卡 | 13 | W | W13 |
| 渣打信用卡 | 14 | Z | Z14 |
| 玉山信用卡 | 15 | AA | AA15 |

**核對步驟**：
1. 用Google Sheets API `values:batchGet`一次讀取上表11個對角儲存格（`'<月份>'!Q5`、`'<月份>'!V6`...），非零的代表使用者這次要繳的卡，該值就是「應繳/已填的繳款金額」
2. 同時讀該卡欄位的row2(=row3+row4)確認填入後確實變成0（代表Sheet內部帳已經自洽：已填金額=本期應繳金額）；若填入後row2不是0，要先跟使用者釐清差異在哪裡，不要跳過直接進到下一步
3. 依SKILL『網銀讀取流程』章節的方式，讀使用者實際轉帳的來源帳戶（如玉山）當下的交易明細（`computer`截圖+捲動），逐筆比對：
   - 轉帳金額是否等於該卡在步驟1讀到的已填金額
   - 轉帳的『對方銀行代碼』是否對應到該卡的發卡銀行（見下方銀行代碼對照表）
4. 全部吻合 → 用表格清楚列出每張卡的「應繳/實際轉帳/對方銀行/結果」回報使用者；有落差（金額不符或銀行代碼對不上發卡行）→ 明確指出是哪一筆、差在金額還是對方銀行，不要含糊帶過或自行判斷『應該沒事』

**銀行代碼對照表（實測驗證過的，2026-07-29）**：

| 發卡銀行 | 銀行代碼 | 驗證狀態 |
|---|---|---|
| 匯豐(台灣) | 081 | 已驗證 |
| 國泰世華 | 013 | 已驗證 |
| 台北富邦 | 012 | 已驗證 |
| 元大銀行 | 806 | 已驗證 |
| 台新銀行 | 812 | 已驗證 |
| 星展/中信/第一/KGI/渣打/玉山 | 未知 | 尚未實測，遇到時直接查詢該轉帳記錄上顯示的銀行代碼，不要憑猜測比對，核對後可以補進這張表 |

**不做的事**：核對結果只回報，不擅自修改使用者手動填入的已繳金額；不會自動執行轉帳，轉帳本身必須使用者自己操作完成後才能核對。

---

## 依賴

- Google Sheet：`<FINANCE-SHEET>`（<FINANCE-SHEET-URL>）
- 腳本本體：`<WORK-SCRIPT>\creditcard-statement-sync\creditcard-sync.ps1`
- PDF 帳單資料夾：`<CREDITCARD-DIR>\`（使用者自行把每月各銀行 PDF 放入）
- 密碼：Windows 本機 DPAPI 加密檔 `<WORK-SCRIPT>\creditcard-statement-sync\bank-passwords.enc.json`（銀行名稱 → 加密字串，不含明碼），由獨立腳本 `set-bank-password.ps1` 建立/更新（見下方「密碼設定」）
- OAuth：`client_secret.json`/`token.json`（scope=`https://www.googleapis.com/auth/spreadsheets`）
- **Poppler 版本務必用 `v24.08.0-0`**（下載自 https://github.com/oschwartz10612/poppler-windows/releases/download/v24.08.0-0/Release-24.08.0-0.zip ，解壓縮 `Library\bin\` 底下全部檔案到 `bin\poppler\`）。**不要用最新版**：實測 `v26.02.0-0` 對這批真實信用卡帳單 PDF，只要密碼錯誤（甚至 `pdfinfo.exe` 連密碼都還沒驗證）就會直接 access violation 崩潰（exit code -1073741819），不會印出任何「Incorrect password」訊息；`v24.08.0-0` 則行為正常（exit code 1 + 清楚的錯誤訊息）。之後若要升級 Poppler 版本，先用同樣的「故意給錯密碼」測試法（見下方「已知地雷」）確認沒有回歸，再實際套用。解壓縮出來的 `pdffonts.exe`/`pdftoppm.exe` 也要跟 `pdftotext.exe` 放在同一個 `bin\poppler\` 資料夾（同一個 zip 就有，不用另外下載），OCR 備援會用到這兩支。
- OCR 備援：Windows 內建「繁體中文(台灣)」OCR 語言套件（`Windows.Media.Ocr`），免安裝，見下方「OCR 自動備援」說明。
- 網銀讀取流程依賴 Claude in Chrome（`tabs_create_mcp`/`navigate`/`computer`），使用者需自行登入目標銀行網銀
- 信用卡繳款核對流程依賴使用者已在Sheet對角儲存格填入本期已繳金額，且已完成實際銀行轉帳

---

## 試算表結構（判讀與寫入時的依據）

月分頁（如 `2607`）：
- 第2列「總計」= 第3列+第4列
- 第3列「上月帳款總計」跨分頁參照上月同欄第2列，如 `F3 ='2606'!F2`
- 第4列「本月帳款總計」= `SUM(第5列:第96列)`
- 第5-19列為固定項目（信用卡繳款追蹤/房貸/保費/薪水/被動收入），**本 SKILL 不動這個範圍**
- 第20-96列為空白交易列：B=日期、C=商家說明、D=人物（留空不處理）、E=分類（下拉選單）、消費金額填在該筆消費所屬信用卡對應欄位（依表頭文字比對），金額為負數，A欄自動加總
- **第101-117列為分類統計區塊**（v1.2.1 補記，此結構原本沒被記錄過）：`A101:A117` 用 `='總表'!A5`~`A21` 拉分類名稱，`B101:B117` 用 `=SUMIF(E:E,A101,A:A)` 依分類彙總**整份分頁**所有交易列的金額（`E:E`/`A:A` 是整欄範圍，不限 20-96 列，但因為第5-19列固定項目通常不會用到跟20-96列相同的分類值來源，實務上等同彙總交易區）。這個區塊本 SKILL 不用去寫它（公式已經在，複製月分頁時會自動帶過去），但**總表分頁要記得去參照它**，見下方說明

總表分頁：每欄一個月，最新在最左。
- 第2列「結餘」= `='2607'!A2`
- 第3列「可運用資金」= `='2607'!D2`
- 第4列「當月收支」= `=SUM(B5:B21)`（加總**總表自己同一欄**第5-21列，不是跨分頁參照）
- 第5-21列（薪水/分紅/其他/吃飯/日用品/帳單/交通/娛樂/轉帳提款/股票/貸款/保費/醫療/家人/非薪水收入/特殊1/特殊2，順序固定對應月分頁 A101:A117）= `='2607'!B101` 一路到 `='2607'!B117`
- **`-Action new-month` 建立新月份時，會把「來源月份」總表欄位的第1-21列公式整欄複製到新欄再代換月份字串**（`CopyPasteRequest` 沒有限制列範圍），所以只要來源月份這 21 列都是正確公式，新月份會自動繼承正確；**如果來源月份本身這幾列是空的（例如更早以前手動維護時漏填），新月份複製過去也會是空的**——這不是 `new-month` 的邏輯錯誤，是資料本身的缺口，要往前找哪個月份開始漏、把那個月補上，之後的月份才會連鎖修好

---

## 完整流程（信用卡帳單匯入）

1. **掃描**：`creditcard-sync.ps1 -Action scan` → 回傳 `<CREDITCARD-DIR>\*.pdf` 中尚未出現在 `state\processed-manifest.json`（依 SHA256 hash 比對）的檔案清單
2. **判斷銀行別（Claude）**：
   - 判斷依據：檔名關鍵字（如 `Yuanta`→元大、`第一銀行`→第一銀行）、PDF 若有可讀取的頁首/浮水印文字亦可輔助判斷
   - 判斷準則：銀行別必須同時存在於 `bank-passwords.enc.json` 的 key，以及 Google Sheet 表頭的信用卡欄位；兩邊有一邊對不到 → 先走下方「非信用卡帳單PDF歸檔」判斷該檔是否根本不是信用卡帳單（常見：保單類、電信帳單），是的話歸檔即可、不用 hard-stop；真的兩邊都對不到、也不符合已知的非信用卡帳單樣式，才 **hard-stop**，不猜、回報使用者確認
3. **解密抽字（Script）**：Claude 把判斷出的銀行名稱交給 `creditcard-sync.ps1 -Action decrypt-extract -PdfPath <path> -Bank <銀行名稱>`
   - Script 內部：讀 `bank-passwords.enc.json` 取得該銀行的加密字串 → 用 DPAPI（`ConvertTo-SecureString` + `Marshal.SecureStringToBSTR`，只綁定本機本帳號才能解）還原成明碼 → `pdftotext.exe -upw <密碼> -layout -enc UTF-8 <path> _staging\extracted\<pdf名>.txt`
   - **密碼字串只在 Script 內部記憶體流轉，不回傳給 Claude、不寫進任何 log 或 staging 檔、不曾經過 Claude 的輸入/輸出**——**這是靠既有 `-Action` 介面（`decrypt-extract` 等）的程式碼設計做到的自律邊界，不是 Claude 在技術上絕對讀不到**。2026-09-02 實測驗證過：`bank-passwords.enc.json` 用 DPAPI 加密，綁定的是「這台機器＋這個 Windows 帳號」，不是「有沒有互動式輸入」；Claude 用同一個 Windows 帳號跑 PowerShell，呼叫 `Get-BankPassword` 內部函式一樣能成功解密拿到明碼（測過，故意只印長度沒印明碼字元）。**真正結構性擋住 Claude 的，只有「設定新密碼」這個操作**（`set-bank-password.ps1` 需要 `Read-Host` 互動輸入，Claude 工具 stdin 是 null，讀不到值，會直接報錯，這個有實測驗證過）。所以「Claude 不經手密碼明碼」這句話的準確意思是：**Claude 只透過既有 `-Action` 介面操作、不寫程式碼去印出/回傳解密結果，是行為紀律，不是做不到**——往後任何情境都不要寫程式碼把 `Get-BankPassword`／`Unprotect-DpapiString` 的回傳值印出來或回傳給自己看，即使技術上做得到。
   - **玉山信用卡帳單（`ESUN_Estatement_*.pdf`）沒有加密，不需要密碼**（使用者 2026-10-01 確認：點開 PDF 不會問密碼）。`bank-passwords.enc.json` 本來就沒有「玉山信用卡」這個 key，**不要請使用者設定、不要拿其他銀行密碼逐一嘗試**。`decrypt-extract` 會因為找不到 Bank key 而失敗，改成直接呼叫 poppler 不帶密碼抽字：`bin\poppler\pdftotext.exe -layout -enc UTF-8 <PDF> _staging\extracted\<pdf名>.txt`。**遇到「解不開」的 PDF，先不帶密碼試一次（`pdfinfo`／`pdftotext`），再考慮是不是密碼問題。**
   - 密碼錯誤（`pdftotext` 回非0結束碼 + `Incorrect password`）→ Script 回報失敗，**不重試其他密碼**，hard-stop 請使用者重新執行 `set-bank-password.ps1` 確認密碼是否正確
   - **OCR 自動備援（v1.2.0起）**：Script 抽字前會先用 `pdffonts.exe -upw <密碼> <path>` 檢查有沒有 Type 3 + Custom 編碼的字型（`Test-HasUnextractableFonts`，這種字型只記錄圖形畫法沒有記錄對應字元，`pdftotext` 永遠讀不出來，實測案例：匯豐 HSBC 信用卡帳單的交易說明欄位）。有的話自動改用 `pdftoppm.exe` 把每頁轉成 300dpi PNG，餵給 Windows 內建的「繁體中文(台灣)」OCR 引擎（`Windows.Media.Ocr`，免安裝，這台機器已確認有語言包）辨識，輸出寫到同一個 `_staging\extracted\<pdf名>.txt`。**Claude 完全不用做任何特殊處理**，正常往下讀這個檔案即可，只是要留意 OCR 輸出的已知誤差：中文字/數字/日期辨識準確度高，少數拉丁字母會誤判（`O`↔`0`、`I`↔`1`、`工`↔`I`，例如「ANTHROPIC」可能變成「ANTHR○P工C」），判讀商家名稱時看到這類明顯是英文品牌/服務名稱但夾雜奇怪符號的字串，要用常識校正回正確拼字，不要照抄。
4. **判讀消費明細（Claude）**：讀 `_staging\extracted\<pdf名>.txt`（純文字，可能是原生文字層或 OCR 輸出），逐筆判斷日期/商家/金額/信用卡別/分類
   - **分類判斷準則**：先呼叫 `creditcard-sync.ps1 -Action get-category-history -Months <前3個月月份代碼，逗號分隔>` 取得歷史「商家→分類」對照；同店家優先套用歷史分類，維持一致性；沒有歷史紀錄的商家依關鍵字判斷（例：「全聯/家樂福/超市」→日用品，餐廳/小吃店名→吃飯，「捷運/加油/停車」→交通，藥局/診所→醫療）
   - **卡別判斷準則**：必須精確對應 `-Action get-sheet-context` 回傳的信用卡表頭清單其中一個字串，對不到 → hard-stop，不猜
   - **回饋/繳款判斷準則（重要，容易判斷錯）**：帳單裡常見兩種非消費項目，處理方式不同——
     - 「繳款/轉帳」類（如「ATM繳款」「他行提款機繳款(轉帳)」「跨行ATM轉帳繳款」）：這是繳清帳款的動作，**排除、不寫入**，這類金流已經由 Sheet 第5-15列的信用卡繳款追蹤機制處理，本 SKILL 不重複記錄
     - 「現金回饋/紅利回饋」類（如「現金回饋○○卡自動折抵」「鑽金紅利回饋」）：這是**真正的被動收入**，要寫入，`category` 填 `非薪水收入`，`amount` 填**正數**（回饋會抵銷卡費、對整體資產是加分，跟消費扣款方向相反）。判斷關鍵字：出現「回饋」「折抵」且金額對應到卡片本身的獎勵機制（不是繳款轉帳）的，就是這一類
     - 只是「前期餘額」這種單純的餘額結轉參考列（沒有真正金流動作）→ 排除，不寫入
   - **蝦皮特例**：若商家判斷為蝦皮/SHOPEE 且卡別為國泰信用卡，需要比對實際購買品項，依優先順序嘗試（詳細方法與已知踩雷見 `_staging\shopee-matching-notes.md`）：
     1. **優先**：直接呼叫蝦皮內部 API 取得結構化訂單資料（`GET https://shopee.tw/api/v4/order/get_all_order_and_checkout_list?_oft=2064&limit=N&offset=M`，用 Claude in Chrome 的 `javascript_tool` 以「先 fire fetch 存到 window 變數、隔一輪再 poll 讀取」的兩段式呼叫，`await` 直接抓不到結果）。**注意**：帳單上顯示的商家代號通常是賣場的「登入帳號 username」，不是「賣場顯示名稱」，兩者常常完全是不同字串，不要嘗試用蝦皮網站內建的「賣家名稱」搜尋框搜這個代號，實測搜尋不到任何結果
     2. **次要**：API 欄位解不出來時，用 Claude in Chrome 開 `https://shopee.tw/user/purchase/`，在訂單列表捲動，用「訂單卡片底部顯示的總金額」（不是代號）跟帳單金額精確比對；捲動後要 `wait` 1-2 秒或小幅回捲再截圖，否則虛擬清單常常渲染成空白；金額吻合但訂單狀態是「已取消」的要排除
     3. **最後手段**：上述都找不到時，直接請使用者提供該筆訂單的截圖，不要無限捲動——這是合理的協作分工，不是失敗
     - 三種方法都比對不到 → 退回帳單原始的通用蝦皮說明，不阻斷流程
5. **產出結構化結果**：Claude 把整份 PDF 的判讀結果寫成 `_staging\transactions\<pdf名>.json`：
   ```json
   [
     { "date": "2026-07-05", "merchant": "全聯", "amount": -850, "card": "玉山信用卡", "category": "日用品", "confidence": "high" },
     { "date": "2026-07-18", "merchant": "現金回饋自動折抵", "amount": 55, "card": "玉山信用卡", "category": "非薪水收入", "confidence": "high" }
   ]
   ```
6. **批次預覽確認**：Claude 在對話裡列出這份 JSON 的精簡表格（日期/商家/金額/卡別/分類），`confidence: "low"` 的項目標註「建議事後複查」，請使用者一次性確認（不逐筆確認）
7. **寫入 Google Sheet（Script）**：使用者確認後，呼叫 `creditcard-sync.ps1 -Action write-transactions -Month <月份代碼> -BodyFile _staging\transactions\<pdf名>.json`
   - Script 驗證：`category` 落在允許清單（薪水/分紅/其他/吃飯/日用品/帳單/交通/娛樂/轉帳/提款/股票/貸款/保費/醫療/家人/非薪水收入/特殊1/特殊2）、`card` 對應到表頭清單 → 查 `'{月份}'!B20:B96` 找第一個空白列 → 一次 `values:batchUpdate` 原子性寫入整份 PDF 所有筆數
   - 驗證失敗 → halt，回傳明確錯誤讓 Claude 重新判斷該筆，不偷偷改成「其他」矇混
8. **標記已處理**：呼叫 `creditcard-sync.ps1 -Action mark-processed -PdfPath <path>` 記錄 SHA256 hash + 時間戳到 `state\processed-manifest.json`
9. 全部 PDF 處理完後，跟使用者回報摘要（處理了幾張、寫入幾筆、哪些低信心項目待複查）
10. **歸檔已處理PDF（v1.6.0起，2026-09-02新增，當月全部處理完、使用者確認無誤後才做，不要中途做）**：把`<CREDITCARD-DIR>`裡本次已標記為`mark-processed`的PDF（含信用卡帳單、以及「非信用卡帳單PDF歸檔」章節處理過的保單/電信類PDF），整批搬移（不是複製、不是刪除）到`<CREDITCARD-DIR>\_processed\<月份代碼>\`（例如`_processed\2608\`）。**目的**：避免`<CREDITCARD-DIR>`裡新舊月份的PDF混在一起，下個月`-Action scan`結果才乾淨。**Claude不會執行「永久刪除」**（這是明文禁止的操作類別，即使使用者要求也一樣）——只搬移到歸檔子資料夾，資料完整保留、可回頭找，不是真的刪掉。搬移前用`test -e`/`Test-Path`確認目的地資料夾存在（不存在就先建立），搬移後可選擇性用`-Action scan`重跑一次確認`<CREDITCARD-DIR>`只剩未處理的檔案。

Claude 全程不直接呼叫 Google API，也不直接呼叫 `pdftotext.exe`，都包在 script 的 `-Action` 介面後面。密碼相關的所有機械動作（讀取/解密/餵給pdftotext）都在 script 內部完成，Claude 的輸入輸出從頭到尾不含密碼明碼字元。

---

## 新增月份分頁流程

呼叫：`creditcard-sync.ps1 -Action new-month`

100% 機械操作，Claude 不需要判斷，直接執行：
1. Script 用 `GET spreadsheets?fields=sheets.properties` 找出所有 `^\d{4}$` 分頁標題中數值最大者為來源月份（不用日期反推，避免曆法/年份代碼歧義）
2. `batchUpdate` → `DuplicateSheetRequest` 複製來源分頁、重新命名為新月份代碼
3. `FindReplaceRequest`（範圍限定新分頁第3列 F:AA）把舊參照月份代換成來源分頁自己的月份代碼
4. 總表分頁：`InsertDimensionRequest` 在最左欄插入新欄 → `CopyPasteRequest`(`PASTE_FORMULA`) 複製原本最左欄公式結構 → `FindReplaceRequest` 代換月份 → `values.update` 寫入新欄標題

---

## 密碼設定（Windows 本機 DPAPI 加密，v1.1.0起，取代原本的 LastPass CLI 設計）

**背景**：官方 `lpass`（LastPass CLI）在 Windows 上沒有現成執行檔，需要裝 Cygwin 並從原始碼編譯，過於繁瑣。改用 PowerShell/Windows 內建的 DPAPI（Data Protection API）：`ConvertTo-SecureString`/`ConvertFrom-SecureString` 把密碼加密成只有「這台機器 + 這個 Windows 帳號」能還原的字串，存成本機 JSON 檔，不需要安裝任何第三方軟體，且比 LastPass 設計更徹底——**使用者直接在自己的終端機輸入密碼，Claude 完全不經手這個輸入過程**。

**設定步驟（使用者一次性手動操作，Claude 不能代勞、也不會執行這支腳本）**：
1. 使用者自己開一個終端機（PowerShell 或雙擊執行皆可），對每一家銀行執行：
   ```powershell
   powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\creditcard-statement-sync\set-bank-password.ps1" -Bank "匯豐銀行"
   ```
   腳本會用 `Read-Host -AsSecureString` 提示輸入密碼（畫面不顯示字元），加密後存進 `bank-passwords.enc.json`
2. 每家銀行各執行一次，`-Bank` 的值必須跟 Google Sheet 表頭的信用卡名稱一致（如「匯豐信用卡」對應銀行別「匯豐銀行」，實際判斷邏輯見上方「判斷銀行別」）
3. 使用者可以自行決定 `-Bank` 要用的名稱字串，但要跟之後 Claude 判斷出的銀行名稱能對上；若不確定，可以先問 Claude「這張PDF我判斷是哪家銀行」再決定

**這一步 Claude 唯一能協助的**：讀 `<CREDITCARD-DIR>\電子帳單.txt` 現有內容（僅供參考密碼規則說明文字，例如「身分證字號後4碼+生日」這類描述），幫使用者確認每家銀行分別要跑幾次 `set-bank-password.ps1`、`-Bank` 名稱建議用什麼，但**不會讀出或複誦實際密碼數字**，密碼輸入本身完全由使用者在自己的終端機完成。

---

## OAuth 設定（使用者一次性手動步驟）

1. Google Cloud Console → `todo-claude-sync` 專案 → 額外啟用 **Google Sheets API**（不影響現有 Tasks API）
2. OAuth consent screen 的 scope 加入 `https://www.googleapis.com/auth/spreadsheets`
3. 複製一份 `client_secret.json` 到 `<WORK-SCRIPT>\creditcard-statement-sync\`
4. 執行 `creditcard-sync.ps1 -Action oauth-init` 觸發瀏覽器登入授權，產出本專案**獨立**的 `token.json`（不覆蓋、不共用其他 skill 的 token）

### token 失效時由 Claude 自己重新授權（2026-10-01 起的標準做法，不要叫使用者開終端機、找網址、貼網址）

**症狀**：任何 `-Action`（如 `get-sheet-context`）在 `creditcard-sync.ps1` 的 token 端點 `Invoke-RestMethod` 回 HTTP 400；`token.json` 修改時間遠早於今天（測試模式 OAuth 的 refresh token 約 7 天過期，隔月一定會碰到）。

**為什麼不能照上面第 4 點叫使用者自己跑**：`oauth-init` 靠 `Start-Process $authUrl` 開預設瀏覽器，在這台機器上會靜默失敗（沒有任何瀏覽器跳出），使用者看不到頁面，來回浪費很多 token（2026-09 與 2026-10-01 兩次都踩到）。

**標準流程（全程 Claude 執行，使用者只需要在需要時回應 Google 帳號選擇／同意畫面）**：
1. 背景啟動 `oauth-init`，輸出導到暫存檔（PowerShell 工具）：`Start-Process powershell -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-Command',"[Console]::OutputEncoding=[Text.Encoding]::UTF8; & '<script路徑>' -Action oauth-init *> '$env:TEMP\oauth-init.out'" -WindowStyle Hidden`，`Start-Sleep 4` 後讀暫存檔。
2. 暫存檔裡「開啟瀏覽器完成 Google 授權：」後面就是授權網址；輸出檔會在視窗寬度處斷行，**把斷行接回成一整串**（redirect_uri 的 port 每次執行都不同，不能沿用舊的）。
3. **用 Claude in Chrome 開網址**（使用者的真實 Chrome，已登入 Google）：`tabs_context_mcp(createIfEmpty:true)` → `navigate` 到授權網址。這一步取代失效的 `Start-Process`。
4. 畫面出現「選擇帳戶」→ 點使用者的帳號；若先前已同意過 scope，會直接導向 `http://127.0.0.1:<port>/?code=...`，監聽程序收到 code 後自動換 token，不會再出現同意畫面。若出現同意／「未經驗證」畫面，才請使用者自己點「允許」（授權 OAuth 權限由使用者決定）。
5. `tabs_close_mcp` 關掉自己開的分頁。
6. **驗證（三項都要，缺一不算完成）**：
   - 背景程序已結束（`Get-CimInstance Win32_Process` 找不到含 `oauth-init` 的 powershell；`Get-NetTCPConnection -LocalPort <port>` 沒有 Listen）；
   - `token.json` 的 `LastWriteTime` 是今天；
   - 重跑 `creditcard-sync.ps1 -Action get-sheet-context` 回傳表頭清單、沒有 400。

**不要做的事**：不要請使用者「找終端機視窗的網址」「複製網址貼回來」「看瀏覽器有沒有跳出來」；不要重複同一個指令叫使用者再試。

---

## 使用方式

```bash
powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\creditcard-statement-sync\creditcard-sync.ps1" -Action scan
powershell -ExecutionPolicy Bypass -File "<WORK-SCRIPT>\creditcard-statement-sync\creditcard-sync.ps1" -Action new-month
```

Windows 上一律用 **Bash 工具**呼叫（命中 auto-allow 規則），不用 PowerShell 工具直接呼叫。

`set-bank-password.ps1` 例外：這支腳本需要互動式輸入密碼，Claude 的 Bash/PowerShell 工具 stdin 是 null，**Claude 不會也不能執行這支腳本**，必須由使用者自己在自己的終端機執行。

---

## 已知地雷（實測踩過，v1.2.0）

1. **Poppler `v26.02.0-0` 對這批真實 PDF 密碼錯誤時會直接崩潰**，見上方「依賴」章節的版本 pin 說明。測試法：`& pdfinfo.exe -upw "隨便亂打的密碼" <任一張帳單.pdf>`，正常應該是 exit code 1 + `Incorrect password` 訊息；若整個程式 access violation（exit code `-1073741819`）就是踩到這個版本回歸。
2. **`Invoke-RestMethod` 讀單列範圍（如 `F1:AA1`）時，PowerShell 5.1 會把只有 1 個外層元素的陣列自動攤平**：`$resp.values`（1列22欄）若用 `return $resp.values` 直接回傳，呼叫端拿到的其實是「那一列」本身而不是「一個裝著那一列的陣列」，導致後續 `$header[0][$i]` 變成對字串逐字元索引（拿到 `System.Char` 而非欄位字串），寫進 Hashtable 當 key 時 `ConvertTo-Json` 會丟 `NonStringKeyInDictionary` 例外。**修法**：`Get-SheetValues` 用 `return ,@($resp.values)`（逗號運算子強制當成單一物件回傳），跟已退役的同步腳本的 `Normalize-Array`/`return ,$arr` 是同一類陷阱、同一套修法。
3. **欄位字母換算不能用 `[char](70+$i)` 這種單字母公式**：超過 Z 欄（第26欄）之後（例如這份試算表玉山信用卡在 AA 欄）會產生 `[`、`\` 這類非法字元，不是合法欄位代號。**修法**：用正確的 base-26 進位轉換（見 `creditcard-sync.ps1` 的 `Get-ColumnLetter` function），F 欄要換算成「從 A 欄算起的 0-index 是 5」再丟進去，不要直接拿 ASCII 碼位移量湊。
4. **`ProcessStartInfo.ArgumentList` 在這台機器的 PowerShell 5.1 下是 `Null`**（該屬性要新版 .NET Framework/.NET Core 才有），直接 `.Add(...)` 會丟 `InvokeMethodOnNull`。**修法**：統一改用 `Invoke-ExternalProcess` 這個共用 helper，組傳統的 `Arguments` 字串（自行加雙引號跳脫），相容性較好。**開發這個 helper 時又踩到第二個坑**：把參數命名為 `[string[]]$Args`，跟 PowerShell 的自動變數 `$args` 撞名，導致外部程式收到空參數（`pdftotext` 印出 usage 說明而非真的執行），**改名 `$ArgList` 才正常**。任何自訂 function 的參數名稱要避開 `Args`/`Input`/`Error` 這類 PowerShell 保留的自動變數名稱。
5. **Google Sheets `values:batchUpdate` 的每個 `data[i].values` 必須是二維陣列**（`[["值"]]`，代表「一列一欄」的儲存格範圍），不能是一維陣列（`["值"]`），否則 API 回 400 `Invalid value ... type.googleapis.com/google.protobuf.ListValue`。**根因**：PowerShell 的 `@()` 對「已經是陣列」的東西是 idempotent（不會再加深一層巢狀），所以 `@(@($x))`（$x 是純量）實際只會產生一維陣列 `[$x]`，不是預期的二維 `[[$x]]`。**修法**：用逗號運算子 `,@($x)` 才會真的多包一層，變成 `[[$x]]`。這是本專案第 4、5 次踩到「PowerShell 陣列自動攤平/不自動加深」這一整類陷阱（前三次見上面第 2 點），本質都是同一條規則：**PowerShell 的 `@()` 只在「原本不是陣列」時才會包一層，對「原本已經是陣列」的東西不會再加深，只有逗號運算子 `,` 才會強制多包一層**——之後任何要組 Sheets API 的 `values` 欄位、或任何需要精確控制陣列巢狀層數的地方，都要留意這條規則，寫完先用 `ConvertTo-Json -Compress` 印出來肉眼核對層數對不對，不要憑直覺假設 `@(@(x))` 一定是兩層。

## 非信用卡帳單PDF歸檔（v1.5.0起，v1.6.0新增「繳費紀錄」目的地）

`<CREDITCARD-DIR>` 裡除了信用卡帳單，長期混著保單類、電信類、其他雜項繳費文件——這些不進 Google Sheet，但也不能放著不管，要歸檔到使用者既有的 Dropbox 資料夾結構：

- `<NAS-DROPBOX-ROOT>\Work\保險理財\保費`（繳費/送金類文件）
- `<NAS-DROPBOX-ROOT>\Work\保險理財\保費餘額`（餘額/報告類文件）
- `<NAS-DROPBOX-ROOT>\Work\電信\帳單-<電信商>`（各電信商各自一個子資料夾，目前已知：中華電信/台灣大哥大/遠傳）
- `<NAS-DROPBOX-ROOT>\Work\繳費紀錄`（雜項繳費，車輛燃料稅/牌照稅/罰單/地價稅/特定保單等，沒有像電信那樣細分子資料夾）

**判斷準則（先比對檔名樣式，不用開檔）**：這幾個目的地資料夾裡已經累積多年歷史檔案，檔名樣式非常穩定，新檔案幾乎都能直接比對樣式判斯屬性，不需要每次都重新用常識猜：

| 檔名樣式 | 判斷 | 目的地 |
|---|---|---|
| `保險費送金單 (包含線上與批次)-*.pdf`、`保費送金單*.pdf` | 保費繳款類 | 保費 |
| `﹝傳統型﹞繳費通知單-媒體-*.pdf`、`﹝投資型﹞繳費通知單-媒體-*.pdf` | 保費繳款類 | 保費 |
| `傳統型週年日通知單-*.pdf` | 週年通知（同時報告繳費與餘額狀態） | **保費 + 保費餘額（兩邊都要存一份）** |
| `季報告-*.pdf`、`年報告-*.pdf`、`POS季報-*.pdf`、`POS季年報-*.pdf` | 帳戶餘額/績效報告類 | 保費餘額 |
| `我的帳單A*.pdf` | 台灣大哥大帳單（跟 `電信\帳單-台灣大哥大` 既有檔名樣式一致） | 電信\帳單-台灣大哥大 |
| `288-28211714_*_receipt.pdf`、`288-28211714_*_notification.pdf` | 中華電信帳單（跟 `電信\帳單-中華電信` 既有檔名樣式一致） | 電信\帳單-中華電信 |
| `CATHAY_FU*.pdf` | 國泰人壽保費通知（非國泰信用卡帳單，容易跟信用卡的 `CATHAY_FV*`/CUBE卡搞混，`FU`開頭是人壽） | 保費 |
| `DD-MM-YYYY.pdf`（純日期檔名，如`24-08-2026.pdf`） | 雜項繳費文件（車輛燃料稅/罰單類，跟資料夾裡既有的`23-12-2019.pdf`／`24-02-2020.pdf`同樣式） | 繳費紀錄 |
| `<ACCOUNT-EMAIL>(<POLICY-NO>)YYYYMM_[X].pdf` | 特定保單/帳戶編號`<POLICY-NO>`的定期文件（跟資料夾裡既有的`...202505_[C].pdf`／`...202507_[C].pdf`同編號系列，`[X]`字母尾綴可能隨批次不同） | 繳費紀錄 |
| `160963842081150XXXC.pdf`（`XXX`遞增的固定前綴數字序列） | 台電電費帳單（跟`繳費紀錄\台電\`資料夾裡既有的`...150116C`/`...150316C`/`...150516C`同序列，數字部分逐月遞增），密碼是「會員帳號」（手機門號格式），目前不在`bank-passwords.enc.json`範圍內（那個store只收信用卡銀行）——這類檔案光憑序列比對就能分類歸檔，**不需要解密驗證內容**；若之後真的需要解密判讀台電帳單內容，密碼要請使用者透過`set-bank-password.ps1 -Bank "台電"`存進DPAPI，不要把密碼明碼打在對話裡 | 繳費紀錄\台電 |

不確定樣式的檔案：不要用常識亂猜分類，先比對三個目的地資料夾裡「已有的檔名」找最像的樣式（`ls` 該資料夾即可），有明確樣式吻合才歸檔；完全沒有precedent可循的，維持原本「hard-stop，問使用者」的原則，不要因為有了這個歸檔流程就降低判斷門檻。

**執行方式**：
1. 複製（不是搬移）到目的地資料夾——`<CREDITCARD-DIR>` 是使用者的原始丟檔資料夾，維持所有信用卡PDF一樣「不刪除、只靠 manifest 記錄已處理」的慣例，不要砍掉原始檔案。
2. 複製前用 `Test-Path`/`test -e` 確認目的地沒有同名檔案，避免覆蓋既有歸檔（這些資料夾是使用者長期手動維護的檔案庫，覆蓋掉舊檔是不可逆的資料遺失風險）。
3. 複製完成後對來源檔呼叫 `creditcard-sync.ps1 -Action mark-processed -PdfPath <path>`，讓之後的 `-Action scan` 不再重複列出這批已歸檔的非信用卡帳單（跟信用卡PDF處理完會mark-processed是同一套機制，`CATHAY_FU02057642_08.PDF` 這個「非信用卡帳單但仍mark-processed」的案例就是先例）。
4. 這是每次跑「處理信用卡帳單」流程時都要做的固定步驟（`scan`結果裡凡是判斷成非信用卡帳單的檔案，除了原本的「排除」清單記錄，現在要多做這一步歸檔），不是一次性的整理，往後每個月新丟進 `<CREDITCARD-DIR>` 的保單/電信類文件都比照辦理。

## 明說不支援

- 不處理第16-19列（房貸/保費/薪水/被動收入），維持使用者手動填寫
- 不排程自動執行，PDF 判讀流程必須手動觸發（`-Action new-month` 因為 100% 機械，未來可獨立考慮排程）
- 不做逐筆確認，只做整批預覽確認
- 純掃描影像（無文字層，連 OCR 都沒有可辨識內容的圖）的 PDF 不支援；但**有文字層只是編碼讀不出來**的情況（Type 3 字型等）v1.2.0 起已支援自動 OCR 備援，不算不支援
- 新增信用卡卡片需先在 Google Sheet 手動加欄，本 SKILL 不自動加欄位
- 密碼綁定「這台機器 + 這個 Windows 帳號」，換機器需要使用者重新對每家銀行跑一次 `set-bank-password.ps1`
- OCR 備援依賴這台機器已安裝 Windows 內建的「繁體中文(台灣)」OCR 語言套件；換機器若沒有這個語言套件，`Invoke-OcrExtractPdf` 會丟出明確錯誤訊息，需要使用者到 Windows 設定補裝或改提供帳單截圖
- 網銀讀取流程目前只驗證玉山（E.SUN）一家，其他銀行網銀介面未測試；不做網銀登入自動化（使用者必須自己登入）
- **不做永久刪除**：已處理PDF的歸檔一律用搬移（`_processed\<月份>\`），不會真的刪除檔案，即使使用者明確要求刪除也一樣——這是Claude的操作規則明文禁止的類別，需要的話請使用者自己刪

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `README.md` — understand the intended outcome.
2. Check the personal LLM wiki for any prior caveat matching the current task.
3. Use the capabilities listed in this SKILL to reach the outcome.
4. Self-review against `README.md`'s goal-form bullets before declaring done.
5. If a new error or caveat surfaces that future runs should avoid, record it via `/wiki-save` to the personal LLM wiki instead of an asset-local file.
6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
7. Deliver only when the goal bullets are satisfied.
