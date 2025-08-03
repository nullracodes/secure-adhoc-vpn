#!/usr/bin/env bash
#
# server-status.sh
#
# Quick security conference readiness check for your VPN server.
# Confirms VPN services, firewall, fail2ban, and basic network health.
#

set -e

echo "=== VPN SERVER STATUS CHECK ==="

# 1. VPN Service Checks
echo "[+] Checking WireGuard status..."
if sudo systemctl is-active --quiet wg-quick@wg0; then
    echo "    [!] WireGuard is running."
else
    echo "    [X] WireGuard is NOT running."
fi

echo "[+] Checking OpenVPN status..."
if sudo systemctl is-active --quiet openvpn-server@server; then
    echo "    [!] OpenVPN is running."
else
    echo "    [X] OpenVPN is NOT running."
fi

# 2. Firewall Rules
echo "[+] Checking firewall rules..."
if sudo iptables -C INPUT -p udp --dport 51820 -j ACCEPT 2>/dev/null; then
    echo "    [!] WireGuard UDP port open."
else
    echo "    [^] WireGuard UDP port not found in firewall."
fi

if sudo iptables -C INPUT -p tcp --dport 10250 -j ACCEPT 2>/dev/null; then
    echo "    [!] SSH port open."
else
    echo "    [^] SSH port not found in firewall."
fi

# 3. Fail2ban
echo "[+] Checking Fail2ban status..."
if sudo systemctl is-active --quiet fail2ban; then
    echo "    [!] Fail2ban is running."
    sudo fail2ban-client status sshd | grep -E 'Currently banned|Total banned' || true
else
    echo "    [X] Fail2ban is NOT running."
fi

# 4. Network Health
echo "[+] Checking outbound connectivity..."
if ping -c 1 -W 2 1.1.1.1 >/dev/null 2>&1; then
    echo "    [!] Internet reachable."
else
    echo "    [X] No outbound connectivity."
fi

echo "[+] Checking DNS resolution..."
if getent hosts example.com >/dev/null 2>&1; then
    echo "    [!] DNS resolution works."
else
    echo "    [X] DNS resolution failed."
fi

echo "=== STATUS CHECK COMPLETE ==="
