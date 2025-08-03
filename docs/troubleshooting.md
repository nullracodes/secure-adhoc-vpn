# Troubleshooting Guide

This guide covers common issues with your secure ad‑hoc VPN setup.

---

## 1. Can't SSH into the VPS

**Symptoms:**  
- Connection times out  
- "Connection refused"  
- Wrong port or firewall rules blocking

**Fix:**
1. Ensure you’re using the correct SSH port (default in this guide is `31337`):

```bash
ssh -p 10250 vpnuser@your_vps_ip
```

2.	Check provider console for the correct public IP.
3.	Temporarily allow port `22` in your firewall to regain access:

```bash
sudo iptables -A INPUT -p tcp --dport 22 -j ACCEPT
```

---

2. VPN Connects but No Internet

Symptoms:
- VPN shows as connected
- DNS resolution fails or sites time out

Fix:
1. Ensure IP forwarding is enabled:

```bash
sudo sysctl net.ipv4.ip_forward
```

If `0`, enable:

```bash
sudo sysctl -w net.ipv4.ip_forward=1
sudo sh -c "echo 'net.ipv4.ip_forward=1' >> /etc/sysctl.conf"
```

2. Verify NAT masquerading rule is in place:

```bash
sudo iptables -t nat -L -n -v
```

---

3. WireGuard Won’t Start

Symptoms:
- `wg-quick@wg0.service` fails
- Error about missing key or config

Fix:
1. Check for `/etc/wireguard/wg0.conf`.
2. Ensure correct permissions:

```bash
sudo chmod 600 /etc/wireguard/*.key
```
	
3. Restart service:

```bash
sudo systemctl restart wg-quick@wg0
```

---

4. OpenVPN b`lock-outside-dns` Warning

Symptoms:
- `Error: Unrecognized option or missing parameter: block-outside-dns`

Cause:
This option is Windows-specific and ignored on Linux/Mac.

Fix:
Remove the line from `.ovpn` config if it bothers you.
It’s harmless to leave in.

---

5. DNS Leaks

Symptoms:
- VPN works but DNS queries still go to ISP or local network

Fix:
1. Verify DNS-over-HTTPS (DoH) is configured on your laptop.
2. Test DNS path:

```bash
./scripts/vpn-health.sh
```

3.	Ensure VPN server pushes its own DNS server to clients.

---

6. Fail2ban Not Banning

Symptoms:
- Brute-force attempts visible in `auth.log`
- Fail2ban reports 0 bans

Fix:
1. Restart Fail2ban:

```bash
sudo systemctl restart fail2ban
```

2. Check jail status:

```bash
sudo fail2ban-client status sshd
```

---

7. Still Stuck?

If you’re completely locked out of the VPS, use your VPS provider’s web console to reset firewall rules or rebuild the server.

For anything else:
- Rerun `./scripts/vpn-health.sh`
- Check system logs:

```bash
sudo journalctl -xe
```
