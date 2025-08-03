# Hardening Guide

This guide helps you lock down your ad‑hoc VPN server for use in hostile network environments (e.g., security conference, hotel Wi‑Fi, public hotspots).

Goal:  
- Reduce attack surface  
- Limit exposure if compromised  
- Make brute‑forcing impractical

---

## 1. SSH Security

Edit `/etc/ssh/sshd_config`:

```
Port 31337
PermitRootLogin no
PasswordAuthentication no
PubkeyAuthentication yes
```

Restart SSH:

```bash
sudo systemctl restart ssh
```

Tip: Store your SSH key in a secure password manager or hardware token.

---

2. User Accounts
- Use a non‑root user for all administration.
- Remove unused accounts:

```bash
sudo deluser --remove-home username
```

- Ensure sudo requires your user account.

---

3. Firewall Lockdown

Apply the included rules:

```bash
sudo cp config/iptables.rules /etc/iptables.rules
sudo iptables-restore < /etc/iptables.rules
```

These rules:
- Allow inbound SSH (non‑standard port)
- Allow inbound VPN traffic (WireGuard/OpenVPN)
- Drop all other inbound connections

---

4. Fail2ban

Fail2ban monitors logs for repeated failed login attempts and bans offending IPs.

Install & configure:

```bash
sudo apt install fail2ban -y
sudo cp config/fail2ban-jail.local /etc/fail2ban/jail.local
sudo systemctl enable --now fail2ban
```

5. Minimal Service Footprint

List active listening ports:

```bash
sudo ss -tulpn
```

Stop any unnecessary services and disable them from starting at boot:

```bash
sudo systemctl disable --now servicename
```

6. System Updates

Keep system packages patched:

```bash
sudo apt update && sudo apt upgrade -y
```

Consider enabling automatic security updates:

```bash
sudo apt install unattended-upgrades -y
sudo dpkg-reconfigure --priority=low unattended-upgrades
```

7. Sudo NOPASSWD Trade‑Off

If your VPN automation scripts require sudo without a password, you can add:

```bash
vpnuser ALL=(ALL) NOPASSWD:ALL
```

to `/etc/sudoers` (edit with visudo).

Risk: If your account is compromised, the attacker gets root without further challenge.
Mitigation: Use strong SSH key passphrases and destroy the VPS after use.

---

8. Intrusion Detection (Optional)

For longer deployments, consider tools like `auditd` or `tripwire` to monitor system changes.
For short‑term security conference usage, this may be overkill.

---

9. Final Checklist
- Non‑root user only
- SSH key‑only auth
- Non‑standard SSH port
- Firewall locked to VPN + SSH
- Fail2ban running
- No unnecessary services running
- Latest security updates installed
