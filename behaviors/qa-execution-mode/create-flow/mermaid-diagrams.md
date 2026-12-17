# qa-execution-mode — 簡報用圖

## 巨觀 / 微觀分層

```mermaid
flowchart TB
    WO[workflow-orchestrator<br/>巨觀：走哪條路] -->|Execute 時| QA[qa-execution-mode<br/>微觀：每則回覆的形狀]
    AG[asset-governance<br/>資產層]
    WO -.Capture.-> AG
```

## 回覆結構依任務大小縮放

```mermaid
flowchart TB
    T{任務大小?} -->|小| S[核心三段<br/>Next Action / Verification / Definition of Done]
    T -->|中大| L[完整結構<br/>+ Preconditions / Expected / Evidence<br/>+ Missing Checks / Risks / Progress]
```
