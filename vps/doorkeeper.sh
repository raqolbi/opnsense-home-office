#!/bin/bash
# A rented server with a public address that passes on one door to your firewall at home.
# The firewall calls the server and keeps that line open. Whoever knocks at UDP 51820
# of the server is led through that line to the VPN at home. The VPN itself stays
# encrypted from the phone to the house: this server cannot read along.
#   sudo bash doorkeeper.sh                      prints the public key of the server
#   sudo bash doorkeeper.sh PUBLIC_KEY_OF_HOME   and then lets the firewall in
set -e
DEBIAN_FRONTEND=noninteractive apt-get -o DPkg::Lock::Timeout=300 install -yqq wireguard-tools nftables < /dev/null > /dev/null || { echo "Installing failed. Does this server have internet?"; exit 1; }
umask 077
mkdir -p /etc/wireguard
[ -f /etc/wireguard/key ] || wg genkey > /etc/wireguard/key
echo "public key of this server: $(wg pubkey < /etc/wireguard/key)"
[ -n "$1" ] || exit 0

up=$(ip -4 route show default | awk '{print $5; exit}')
cat > /etc/wireguard/home.conf << X
[Interface]
Address = 10.10.50.1/24
ListenPort = 51821
PrivateKey = $(cat /etc/wireguard/key)

[Peer]
PublicKey = $1
AllowedIPs = 10.10.50.2/32
X

echo net.ipv4.ip_forward=1 > /etc/sysctl.d/90-doorkeeper.conf
sysctl -q --system
cat > /etc/nftables.conf << X
flush ruleset
table ip doorkeeper {
  chain in {
    type nat hook prerouting priority dstnat;
    iifname "$up" udp dport 51820 dnat to 10.10.50.2:51820
  }
  chain out {
    type nat hook postrouting priority srcnat;
    oifname "home" masquerade
  }
}
X
systemctl enable -q nftables wg-quick@home
systemctl restart nftables wg-quick@home
echo "Ready. UDP 51820 leads to your house."
