# Architecture Overview

This document explains how the secure ad‑hoc VPN server handles traffic and enforces security.

---

## 1. High‑Level Flow

```
[ Laptop ] –(VPN Tunnel: WireGuard/OpenVPN)–> [ VPN Server ] –(DNS-over-HTTPS)–> [ Internet ]
```

- **VPN Tunnel**  
  All laptop traffic is encrypted before leaving the local network.
  
- **VPN Server**  
  Runs WireGuard or OpenVPN, firewall rules, and Fail2ban.

- **DNS‑over‑HTTPS**  
  Encrypts DNS queries from the VPN server to a trusted resolver (e.g., Cloudflare, Quad9).

---

## 2. Security Layers

1. **Laptop**
   - VPN client configured for full‑tunnel routing
   - DoH client to encrypt DNS queries

2. **VPN Server**
   - Key‑only SSH on non‑standard port
   - Minimal inbound firewall (VPN + SSH only)
   - Fail2ban for brute‑force defense
   - NAT masquerading for outbound traffic

3. **Internet**
   - All requests appear from VPN server’s IP
   - DNS queries travel over DoH, not visible to local network

---

## 3. Threat Mitigations

| Threat | Mitigation |
|--------|------------|
| Local Wi‑Fi sniffing | VPN tunnel encryption |
| Rogue DNS server | DNS‑over‑HTTPS |
| Port scanning | Minimal firewall rules |
| SSH brute force | Fail2ban + key‑only auth |

---

## 4. Limitations

- Does not protect against local device compromise
- Does not prevent phishing or social engineering
- Does not hide traffic from your VPN provider (in this case: you)

---

## 5. Diagram

![Traffic Flow Diagram](../assets/diagrams/traffic-flow.svg)
