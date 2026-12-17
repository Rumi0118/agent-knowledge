# qa-execution-mode — 設計決策與比較

## 定位

QA 工程師的**微觀回覆塑形**模式：每則回覆先給動作、拆可驗證步驟、暴露假設、定義預期與驗證、補遺漏、依風險排序，降低缺陷逃逸到 production。三層架構中的「微觀層」，也是唯一對外團隊共用的一份。

## 關鍵決策

1. **以 i-have-adhd 為底盤 + 疊 QA 層**：沿用其骨架（先給動作 / 編號步驟 / 恢復狀態 / 事實化錯誤 / when-to-break / pre-send check），疊上 QA 專屬 Verification、Definition of Done、Traceability、Risk-based、Blind spots、Confidence check。
2. **reader 改寫為 Senior QA Engineer**：純寫作口吻選擇；i-have-adhd 只是概念來源、逐字記在 PURPOSE，照常儲存分享，不當隱私排除。
3. **回覆結構依任務大小縮放**：小任務只出核心三段，避免簡單問題被十段式撐爆。
4. **時間估計改複雜度 S/M/L**：AI 給人類鐘錶工時易誤導；僅人工測試計畫才用具體工時。
5. **清單上限 5**：維持原樣。
6. **跨 surface**：拿掉 `disable-model-invocation`、description 改「明確要求才開」的 gated 觸發，讓 Chat/Cowork/Code 都叫得到。

## 與來源 i-have-adhd 比較

| 面向 | i-have-adhd | qa-execution-mode |
|---|---|---|
| reader | has ADHD | Senior QA Engineer |
| 核心 | 輸出可行動化 | + QA 驗證/把關層 |
| 時間 | 具體時長 | 複雜度 S/M/L |
| 結構 | 精簡 | 依任務縮放（小→三段）|
