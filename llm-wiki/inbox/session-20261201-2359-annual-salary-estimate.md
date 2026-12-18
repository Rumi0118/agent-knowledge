---
title: 雜務「年薪估算」改為單一總額欄＋當年推估公式（Syno Pay 薪資構成）
date: 2026-12-01
cwd: <LEGACY-BACKUP-REPO>\project\repeatable\finance\creditcard-statement-sync\runtime
topics: [finance, google-sheet, salary-estimate, syno-pay]
status: raw
---

## §A 關鍵問題
Rumi財務 Google Sheet「雜務」頁的年薪估算區塊（A11:F23）只想看一個準確的總額，並讓當年推估比舊公式更準。

## §B 結論・決策・解法
- 版面：只留 E 欄「總額」，說明放 E11／E23 儲存格備註；F 欄標「實際值／推估值（已入帳 n/12 個月）」。
- 2019 年起總額＝總表「薪水」列（`'總表'!$A$5:$CZ$5`，年份看 `$A$1:$CZ$1` 的 YYMM）該年加總，是帳務實收。
- 當年推估公式（E16:E23，n＝該年已入帳月數）：
  `=SUMIFS(薪水列,年份)+MAX(0,12-n)*MINIFS(薪水列,年份)+((n<4)+(n<7)+(n<10))*C{r}+((n<6)+(n<9))*0.5*D{r}`
  n=12 時後兩項為 0，自動變實際值。2015–2018（E12:E15）仍用舊公式 `=(B/0.4)+C+(D*13)`。
- 使用者裁示（2026-12-01）：不含未休假折算；以固定月薪為基準；只看總額欄。
- 薪資構成（來源 `<NAS-DROPBOX-ROOT>\Work\Syno Pay\<年>\<YYMM>\` 的獎金與調薪明細表、留任金明細表、薪資單）：每月實領＝本薪＋伙食津貼 1,800−勞健保（2026：61,330+1,800−3,125＝60,005）；1 月＝年終 1 個月（前一年本薪）＋績效；4/7/10 月＝留任金（2022 起）；端午、中秋各約 0.5 個月；7 月另有未休假折算（2026＝32,618，變動，排除）；2 月起調薪。舊公式的 0.4 與 ×13 是猜的，2026 舊公式落差 33,277 ≈ 未休假折算。
- B/C/D 在各年意義不一致，只有「當年那列」可信；每年 1 月依新明細表填 B 績效、C 留任金每次、D 調整後本薪。
- 2027 做法：在最後一年列下方插入 1 列（其下緊接友邦保單表）→ A 填年份 → 只複製上一年 E、F 兩欄 → 1 月後填 B/C/D。
- 結果（2026-12-01）：2026 推估 1,075,847（已入帳 11/12），其中已入帳 1,015,842＋12 月預估 60,005。
- 已寫入：雜務 E11 備註、creditcard-statement-sync `agent/AGENT.md`「每年新增一列的做法」、`runtime/PROCESS_LOG.md`。

## §C 長期事實
- 雜務 sheetId 673414167；試算表 ID `1eYFb4H6FRMNcNSRGZteOsHb_w4AIIAejMdPnvBVA0To`。
- 總表範圍要涵蓋到 CZ 以後（約 2034 年）才不會漏月。
- 薪資文件位置 `<NAS-DROPBOX-ROOT>\Work\Syno Pay`（原 wiki 無此記載）；薪資單為影像 PDF，1 月獎金明細為文字 PDF（2022/2025/2026）。

## §D 踩雷
- Sheets API `values:batchClear` 帶純字串 body → 400 → 改逐一 `values/{range}:clear` 並 POST `{}`。
- PowerShell 5.1 組二維陣列用 `@(@(...))` 被攤平 → `values:batchUpdate` 400 → 用 ArrayList 包單一陣列。
- 以名稱搜尋「synopay」找不到目錄 → 現象：全磁碟遞迴搜尋很慢且無結果 → 修法：目錄實名是 `Syno Pay`（有空格），直接問使用者取得路徑。
