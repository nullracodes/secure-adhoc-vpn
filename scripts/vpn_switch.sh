#!/usr/bin/env bash
#
# vpn_switch.sh
#
# Simple VPN server control script for WireGuard and OpenVPN.
# Designed for ad-hoc, short-term secure deployments.
#
# Usage:
#   ./vpn_switch.sh --setup   # Install & configure VPN
#   ./vpn_switch.sh --on      # Start VPN services
#   ./vpn_switch.sh --off     # Stop VPN services
#   ./vpn_switch.sh --status  # Show VPN service status

set -e

WG_INTERFACE="wg0"
OVPN_SERVICE="openvpn-server@server"

function setup_vpn() {
    echo "[+] Installing VPN software..."
    sudo apt update
    sudo apt install -y wireguard openvpn easy-rsa iptables-persistent

    echo "[+] Applying firewall rules..."
    sudo cp config/iptables.rules /etc/iptables.rules
    sudo iptables-restore < /etc/iptables.rules
    sudo sh -c "iptables-save > /etc/iptables/rules.v4"

    echo "[+] Enabling IP forwarding..."
    sudo sysctl -w net.ipv4.ip_forward=1
    sudo sh -c "echo 'net.ipv4.ip_forward=1' >> /etc/sysctl.conf"

    echo "[+] Enabling services..."
    sudo systemctl enable wg-quick@${WG_INTERFACE}
    sudo systemctl enable ${OVPN_SERVICE}

    echo "[+] Installing Fail2ban..."
    sudo apt install -y fail2ban
    sudo cp config/fail2ban-jail.local /etc/fail2ban/jail.local
    sudo systemctl enable --now fail2ban

    echo "[+] Setup complete."
}

function start_vpn() {
    echo "[+] Starting WireGuard..."
    sudo systemctl start wg-quick@${WG_INTERFACE}

    echo "[+] Starting OpenVPN..."
    sudo systemctl start ${OVPN_SERVICE}

    echo "[+] VPN is now ON."
}

function stop_vpn() {
    echo "[+] Stopping WireGuard..."
    sudo systemctl stop wg-quick@${WG_INTERFACE}

    echo "[+] Stopping OpenVPN..."
    sudo systemctl stop ${OVPN_SERVICE}

    echo "[+] VPN is now OFF."
}

function status_vpn() {
    echo "[ WireGuard Status ]"
    sudo systemctl status wg-quick@${WG_INTERFACE} --no-pager || true
    echo
    echo "[ OpenVPN Status ]"
    sudo systemctl status ${OVPN_SERVICE} --no-pager || true
}

case "$1" in
    --setup)
        setup_vpn
        ;;
    --on)
        start_vpn
        ;;
    --off)
        stop_vpn
        ;;
    --status)
        status_vpn
        ;;
    *)
        echo "Usage: $0 --setup|--on|--off|--status"
        exit 1
        ;;
esac
