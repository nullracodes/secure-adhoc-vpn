# Setup Guide

This guide walks you through spinning up a hardened VPN server from scratch.  
It assumes basic Linux and SSH familiarity.

---

## 1. Provision a VPS

Choose a provider near your travel location (Linode, DigitalOcean, Vultr).  
**Recommended size:** smallest instance for 1–3 clients.  
**OS:** Debian 12.

---

## 2. Update system packages

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install curl gnupg lsb-release ca-certificates -y
```

3. Create a non-root user

```bash
adduser vpnuser
usermod -aG sudo vpnuser
```

---

4. Harden SSH

Edit `/etc/ssh/sshd_config`:

```bash
Port 31337
PermitRootLogin no
PasswordAuthentication no
PubkeyAuthentication yes
```

Restart SSH:

```bash
sudo systemctl restart ssh
```

5. Install VPN software

```bash
sudo apt install wireguard openvpn easy-rsa -y
```

6. Configure WireGuard

Example:

```bash
wg genkey | sudo tee /etc/wireguard/server_private.key | wg pubkey | sudo tee /etc/wireguard/server_public.key
```

Edit `/etc/wireguard/wg0.conf` using the example in [config/sample-wireguard.conf](../config/sample-wireguard.conf).

Enable on boot:

```bash
sudo systemctl enable wg-quick@wg0
```

7. Configure OpenVPN

Initialize PKI:

```bash
make-cadir ~/openvpn-ca
cd ~/openvpn-ca
./easyrsa init-pki
./easyrsa build-ca nopass
```

Generate server certs & keys:

```bash
./easyrsa build-server-full server nopass
./easyrsa gen-dh
openvpn --genkey --secret ta.key
```

Edit server config using [config/sample-openvpn.conf](../config/sample-openvpn.conf).

---

8. Apply firewall rules

```bash
sudo cp config/iptables.rules /etc/iptables.rules
sudo iptables-restore < /etc/iptables.rules
```

Persist across reboots:

```bash
sudo sh -c "iptables-save > /etc/iptables/rules.v4"
```

9. Install fail2ban

```bash
sudo apt install fail2ban -y
sudo cp config/fail2ban-jail.local /etc/fail2ban/jail.local
sudo systemctl enable --now fail2ban
```

---

10. Generate client configs

For WireGuard:

```bash
wg genkey | tee client_private.key | wg pubkey > client_public.key
```

For OpenVPN, use `easy-rsa` to build client certs.

---

11. Transfer client configs

```bash
scp vpnuser@your_vps_ip:~/client-configs/* config/
```

---

12. Test the VPN

```bash
./scripts/vpn-health.sh
```

If all checks pass, your VPN is ready for hostile networks.

---

Next:
- [Hardening Guide](./hardening.md)
- [Quickstart in 10 Commands](./quickstart.md)


