# secure-adhoc-vpn
**Security by Design. Clarity by Default.**

Spin up and harden a VPN gateway for hostile networks in under an hour.  
Built for security conferences, public Wi‑Fi, and travel security - with a developer‑first mindset.

---

## Quickstart

```bash
# Clone repo
git clone https://github.com/nullracodes/secure-adhoc-vpn.git
cd secure-adhoc-vpn

# Provision VPS (Linode/DigitalOcean/Vultr)
# Follow docs/setup.md for full steps

# Lock down SSH, apply firewall, install fail2ban
./scripts/vpn_switch.sh --setup

# Download client configs to your laptop

# Test VPN & DNS-over-HTTPS before connecting
./scripts/vpn-health.sh
```

---

## Security Conference / Hostile Network Checklist

You’re about to connect to one of the most hostile Wi‑Fi environments on Earth.
Here’s your rapid‑deploy hardening checklist:
	
1.	Provision fresh VPS close to your location.
2.	Install VPN (WireGuard + OpenVPN) using setup docs.
3.	Harden SSH (non‑root, key‑only, non‑standard port).
4.	Apply included firewall rules (VPN + SSH only).
5.	Install fail2ban with included jail config.
6.	Set up DNS-over-HTTPS on your laptop.
7.	Pull down client configs.
8.	Run:

```bash
./scripts/vpn-health.sh
```

9. All green? Safe to connect.

---

## Threat model

| Goal | MITRE ATT&CK Ref | Mitigation |
|------|------------------|------------|
| Intercepting traffic | T1040 Network Sniffing | VPN tunnel + DoH |
| Credential theft over Wi‑Fi | T1556 Input Capture | Encrypted tunnels, key‑only SSH |
| Opportunistic port scanning | T1046 Network Service Discovery | Minimal inbound firewall |
| Brute‑forcing SSH | T1110 Brute Force | Key‑only auth + fail2ban |


Not Covered:
- Local device compromise
- Social engineering
- Malicious VPN endpoints you don’t control

--- 

## Traffic flow

![Traffic Flow Diagram](assets/diagrams/traffic-flow.svg)

---

## Post‑Conference Cleanup

Once you’re done with the conference, or any hostile network engagement:

1.	Disconnect VPN:

```bash
./scripts/vpn_switch.sh --off
```

2.	Destroy VPS - remove all server configs/logs instantly.
3.	Remove local VPN configs (optional paranoia):

```bash
rm -rf ~/secure-adhoc-vpn/config/*.conf
```

4.	Rotate SSH keys if reused elsewhere.
5.	Restore normal DNS if you customized it for DoH.

---

## Documentation
- [Quickstart in 10 Commands](docs/quickstart.md)
- [Setup Guide](docs/setup.md)
- [Hardening Guide](docs/hardening.md)
- [Troubleshooting](docs/troubleshooting.md)
- [Architecture](docs/architecture.md)

---

## License

MIT License - free to use, modify, and share.


