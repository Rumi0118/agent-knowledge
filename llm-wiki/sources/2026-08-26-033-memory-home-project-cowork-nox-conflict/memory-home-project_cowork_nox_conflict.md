---
name: project-cowork-nox-conflict
description: 家用機 Claude Desktop 的 Cowork 功能因缺少 HCS 服務無法使用，使用者已決定不修
metadata:
  type: project
---

家用機（<CLAUDECODE-ROOT> 所在機器）的 Claude Desktop **Cowork 功能目前無法使用**，畫面顯示「Missing HCS services: HNS, vmcompute」。

**根因（2026-07-18 診斷確認）：** 系統缺少 `vmcompute`／`hns` 這兩個 Windows 服務，因為 Windows 選用功能「Virtual Machine Platform」沒有啟用。硬體/韌體端沒問題（CPU 虛擬化擴充、韌體虛擬化開關、SLAT、DEP 四項皆通過），純粹是這個 Windows Optional Feature 沒開。

**Why 不修：** 開啟 Virtual Machine Platform（或更進一步的 Hyper-V）需要重開機才會生效，而這台機器同時安裝了 Nox（夜神 Android 模擬器）。Hyper-V／虛擬化層很容易跟 Nox 的虛擬化方式衝突，導致 Nox 開不起來或跑不穩。使用者評估後選擇**保留 Nox 正常運作，放棄修 Cowork**，明確表示「會影響到 Nox 那就不要動了」。

**現況：** 系統維持原狀未變更（`vmcompute`／`hns` 服務仍不存在，`HypervisorPresent` 仍為 False），Cowork 在這台機器上維持不可用。Claude Code（CLI）不受影響，正常使用。

**How to apply：** 之後若使用者提到「Cowork 打不開」或想在這台機器用 Cowork，直接引用此記錄說明已知原因與已做的取捨，不用重新診斷；除非使用者主動表示願意犧牲 Nox 或想重新評估，否則不要再建議開 Virtual Machine Platform／Hyper-V。
