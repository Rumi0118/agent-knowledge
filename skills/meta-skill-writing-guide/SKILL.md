---
name: meta-skill-writing-guide
description: 通用 SKILL 寫作規範——什麼該寫、什麼不該寫、如何判斷內容是否適合放入 skill。跨專案適用。寫或審查 SKILL 內容時使用。
version: v1.0.0
---

## Loading

When this asset is loaded, before doing any work:

1. Read `README.md` to confirm what "done" looks like.
2. If the current task conflicts with README, stop and clarify with the user before proceeding.

This block runs at load time — it is the self-check that binds every session to README before any action is taken.

---

# meta-skill-writing-guide：SKILL 寫作規範

> 此 skill 是完整規範參考，供查閱細節用。日常操作（新增、更新 skill）的逐步流程與即用清單見 `[[meta-create-skill]]`。

---

## 核心原則

**Skill 是通用知識，不是環境設定。**

問自己：「這段內容換一台機器、換一個人、換一個專案還適用嗎？」

- 適用 → 屬於 skill
- 不適用 → 屬於 memory reference 或設定檔

---

## 禁止寫入 Skill 的內容

| 類型 | 範例 | 正確存放位置 |
|------|------|------------|
| 具體 IP 位址 / hostname | `<INTERNAL-IP>`、`<NAS-HOST>` | memory reference |
| 環境相依的檔案路徑 | `<NAS-HOME>/SynoCam/...` | memory reference |
| 帳號密碼 | `svs:syno1234` | memory reference |
| 版本號 | `1.3.1-0960` | memory reference |
| 當前任務的暫態資訊 | 「目前在做 test_0033」 | 對話 context，不存 |

Skill 可以說「連線方式見 `[[reference_xxx]]`」，但不能把那些資訊直接寫進 skill 本體。

---

## 應該寫入 Skill 的內容

| 類型 | 範例 |
|------|------|
| API / 函式的用法與參數 | `set_auto_block(enabled, times=5, duration=10)` |
| 已知的行為限制與 workaround | `image PUT 不能帶整個 object，只帶 sub-field` |
| 設計原則與規範 | `C/D 欄必須嚴格 1:1 對應` |
| 常見錯誤與解法 | `--reuse-container 無效，正確是 --not_install_ds` |
| 判斷流程 / 決策樹 | `是否需要行為驗證的評估方式` |

---

## Skill 結構規範

### Frontmatter（必填）

```markdown
---
name: skill-name          # 全小寫 kebab-case，即 agent name
description: 一句話說明這個 skill 涵蓋什麼、在什麼時候使用。
---
```

`description` 是 Claude 選擇是否載入這個 skill 的依據，必須清楚、具體。

### 內文原則

- **只寫 WHY 不明顯的地方**：限制的原因、繞過 bug 的 workaround、會讓人意外的行為
- **不寫等於 code 的說明**：function name 已經說清楚的事不用再解釋
- **範例要用真實值**：`:Example:` 區塊用實際執行過的回傳值，不用假資料
- **交叉引用用 `[[skill-name]]`**：連結到相關 skill，讓讀者知道下一步去哪

---

## Skill 長度控制

判斷是否需要拆分或精簡，看**內容性質**，不只是行數。

**需要處理的情況：**
- skill 裡有多個「詳細教學」段落，每段都有完整 code block + 說明
- 某段落跟另一個 skill 的職責重疊（改用 `[[skill-name]]` 引用代替複製）
- 加完後 skill 裡有超過兩個「完整範例程式碼」區塊

**處理時機**：新增內容前先評估上述條件，符合就提醒並給具體建議（拆到哪個 skill、或改為引用）。

**不需要處理的情況：**
- 行數多但每段都是精簡的 checklist / 規則條列
- 每個段落職責清楚，沒有跨界

**拆分判斷**：兩個部分是否可以在不同任務下分別單獨使用？可以 → 拆；否 → 留著。

> 此規範同時記錄在全域 `CLAUDE.md`（確保每個 session 預設套用）。兩者有出入時以 `CLAUDE.md` 為準，並同步更新此 skill。

## Completion

This asset is outcome-driven. Route guidance is not defined here.

1. Read `README.md` — understand the intended outcome.
2. Check the personal LLM wiki for any prior caveat matching the current task.
3. Use the capabilities listed in this SKILL to reach the outcome.
4. Self-review against `README.md`'s goal-form bullets before declaring done.
5. If a new error or caveat surfaces that future runs should avoid, record it via `/wiki-save` to the personal LLM wiki instead of an asset-local file.
6. If the user's original text prompted this update, append it verbatim to `USER-PROMPT.md`.
7. Deliver only when the goal bullets are satisfied.
