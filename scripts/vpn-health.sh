#!/usr/bin/env bash
#
# vpn-health.sh
#
# Run from your laptop to verify VPN + DNS-over-HTTPS health.
# Checks:
#   1. VPN interface present
#   2. Public IP matches VPN server
#   3. DNS resolution works
#   4. DNS-over-HTTPS hides ISP/local resolver
#

set -e

VPN_INTERFACE="tun0" # Change to wg0 if using WireGuard
EXPECTED_VPN_IP="YOUR_VPN_SERVER_IP" # Set to public IP of VPS

echo "=== VPN HEALTH CHECK ==="

# 1. Check VPN interface
echo "[+] Checking VPN interface..."
if ip link show "$VPN_INTERFACE" >/dev/null 2>&1; then
    echo "    [!] Interface $VPN_INTERFACE found."
else
    echo "    [X] Interface $VPN_INTERFACE not found."
    exit 1
fi

# 2. Check public IP
echo "[+] Checking public IP..."
CURRENT_IP=$(curl -s https://ifconfig.co)
if [ "$CURRENT_IP" == "$EXPECTED_VPN_IP" ]; then
    echo "    [!] Public IP matches VPN server."
else
    echo "    [X] Public IP does not match VPN server."
    echo "       Current IP: $CURRENT_IP"
    echo "       Expected:   $EXPECTED_VPN_IP"
    exit 1
fi

# 3. Check DNS resolution
echo "[+] Testing DNS resolution..."
if getent hosts example.com >/dev/null 2>&1; then
    echo "    [!] DNS resolution works."
else
    echo "    [X] DNS resolution failed."
    exit 1
fi

# 4. Check for DNS leak (rough test)
echo "[+] Checking DNS leak..."
DNS_TEST=$(curl -s https://dnsleaktest.com | grep -i "Your IP")
if echo "$DNS_TEST" | grep -q "$EXPECTED_VPN_IP"; then
    echo "    [!] DNS requests appear to come from VPN."
else
    echo "    [^] Possible DNS leak — investigate."
fi

echo "=== HEALTH CHECK COMPLETE ==="
