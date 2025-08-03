# Quickstart in 10 Commands

For experienced users who just want the essentials.

---

## 1. Provision a VPS
Choose a VPS provider close to your travel location (Linode, DigitalOcean, Vultr).  
Smallest plan is fine for 1–3 clients.

---

## 2. Update system packages
```bash
sudo apt update && sudo apt upgrade -y
```

3. Create a non-root user

```bash
adduser vpnuser
usermod -aG sudo vpnuser
```

4. Harden SSH

```bash
sudo vi /etc/ssh/sshd_config
# Change: 
# Port 31337
# PermitRootLogin no
# PasswordAuthentication no
sudo systemctl restart ssh
```

5. Install WireGuard + OpenVPN

```bash
sudo apt install wireguard openvpn -y
```

6. Apply firewall rules

```bash
sudo cp config/iptables.rules /etc/iptables.rules
sudo iptables-restore < /etc/iptables.rules
```

7. Install fail2ban

```bash
sudo apt install fail2ban -y
sudo cp config/fail2ban-jail.local /etc/fail2ban/jail.local
sudo systemctl enable --now fail2ban
```

8. Set up DNS-over-HTTPS on laptop

Follow [docs/setup.md](./setup.md) instructions for your OS.

9. Pull client configs & test

```bash
scp vpnuser@your_vps_ip:~/client-configs/* config/
./scripts/vpn-health.sh
```

10. Connect to VPN

```bash
./scripts/vpn_switch.sh --on
```

---

## Post-Conference Cleanup

See the [README](../README.md#postconference-cleanup) “Post‑Conference Cleanup” section.

