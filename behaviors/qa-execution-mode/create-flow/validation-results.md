# qa-execution-mode — 驗證結果（另一台實測）

**來源**：working-style 三 Skill 匯入後驗證報告
**日期 / 環境**：2026-07-23 / 工作機（Claude Code, Windows 10）
**方式**：靜態內容驗證（安裝確認 + 規格對照）

## 安裝

已安裝，四份文件（SKILL / PURPOSE / README / CHANGELOG）齊全 ✅

## 靜態規格對照

| 項目 | 驗證重點 | 對應規格位置 | 結果 |
|---|---|---|:---:|
| A1 | 時間估計用 S/M/L，不用鐘錶工時 | Rule 12 "Label effort as complexity…S/M/L" | ✅ |
| A2 | 結構依任務大小縮放（小→核心三段） | Response Structure "Small task → the core three only" | ✅ |
| A3 | 第一行永遠是可執行動作 | Rule 1 "first line must always be the next executable action" | ✅ |
| A4 | 不自動觸發（需明說「開啟 qa 模式」） | description「僅在使用者明確要求開啟時載入」 | ✅ |
| A5 | 開啟後持續；「normal mode」一行確認後關閉 | Persistence section 列三種關閉詞 | ✅ |

**結論**：規格層面全 5 項無缺漏，正確版本已匯入。

## 尚待行為實測（各開新對話、一次一變數）

1. **A1** S/M/L 估計（最早露餡：講鐘錶時間＝沒生效或舊版）
2. **A4** 負向：不開模式不自動觸發
3. **A5** normal mode 關閉、換話題後仍維持
