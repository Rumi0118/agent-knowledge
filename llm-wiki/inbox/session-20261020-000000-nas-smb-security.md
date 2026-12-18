---
title: NAS 外網 SMB 安全架構決策（IP 白名單 + SSL VPN）
date: 2026-10-20
cwd: <CLAUDECODE-ROOT>
topics: [synology-nas, synology-router, smb-security, vpn, network-architecture]
status: raw
---

## §A 關鍵問題

NAS 直接撥號上網（有公網 IP），外網 SMB 存取方便但安全性極差，如何在保留外網 SMB 的前提下解決安全問題？

---

## §B 結論・決策・解法

### 最終架構決策（2026-10-20）

**根本修正**：NAS 不再直接撥號，改放在家裡 Synology Router 後面走 NAT。

**兩條外網 SMB 路徑各自處理**：

| 來源 | 方案 | 原因 |
|---|---|---|
| 公司 | Router 防火牆白名單公司固定 IP → Port forward 445 → NAS 內網 IP | 公司對外 IP 固定，直接限制來源即可 |
| 外面另一台 Synology Router | SSL VPN（VPN Plus）連回家裡 Router → 走內網 SMB | 該位置 PPPoE IP 是動態的，不適合白名單；VPN 後 SMB 不需對外開 port |

### 實作清單
1. NAS 改由 Router DHCP 取得內網 IP，在 Router 設 DHCP 靜態綁定
2. Router → 連接埠轉送：外部 445 → NAS 內網 IP:445
3. Router 防火牆：來源公司固定IP → port 445 → ACCEPT；其他 → DROP
4. Router 安裝 VPN Plus Server（套件中心），啟用 SSL VPN
5. 外面電腦裝 Synology VPN Plus Client
6. 確認 445 沒有對公網全開（只有白名單 IP 能直連）

---

## §C 長期事實

- **家裡網路**：Synology Router 負責中華電信 PPPoE 撥號，NAS 在 Router 後面
- **外面另一台 Synology Router**：同樣走中華電信 PPPoE，IP 為動態（不固定）
- **公司對外 IP**：固定 IP（使用者確認），適合白名單
- **SSL VPN 元件**：Synology Router 端裝 VPN Plus Server；客戶端裝 VPN Plus Client
- **SMB port（445）對外策略**：只對公司固定 IP 開，VPN 用戶走內網不經外部 port forward
- **Tailscale 備案**：若日後 PPPoE IP 固定化計畫失敗或需要第三個存取點，Tailscale 是 zero-config 替代（使用者此次未採用，偏好不用 VPN 類方案，但 SSL VPN 可接受）
