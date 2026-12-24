#!/bin/bash
# Lets ISP 1 behave like a provider that shares one public address among many customers.
#   sudo bash isp-cgnat.sh on     customers get 100.64.0.x, and go out as 203.0.113.5
#   sudo bash isp-cgnat.sh off    every customer has a public address again
set -e
one=$(sed -n 's/^interface=//p' /etc/dnsmasq.d/isp.conf | head -1)
case $1 in
  on)
    ip addr replace 100.64.0.1/24 dev "$one"
    ip addr replace 203.0.113.5/32 dev "$one"
    sed -i 's/^dhcp-range=203.0.113.10,203.0.113.99/dhcp-range=100.64.0.10,100.64.0.99/' /etc/dnsmasq.d/isp.conf
    nft delete table ip cgnat 2> /dev/null || true
    nft -f - << X
table ip cgnat {
  chain out {
    type nat hook postrouting priority srcnat - 1;
    ip saddr 100.64.0.0/24 oifname "$one" snat to 203.0.113.5
  }
  chain here {
    type nat hook input priority srcnat;
    ip saddr 100.64.0.0/24 snat to 203.0.113.5
  }
}
X
    ;;
  off)
    nft delete table ip cgnat 2> /dev/null || true
    sed -i 's/^dhcp-range=100.64.0.10,100.64.0.99/dhcp-range=203.0.113.10,203.0.113.99/' /etc/dnsmasq.d/isp.conf
    ip addr del 100.64.0.1/24 dev "$one" 2> /dev/null || true
    ip addr del 203.0.113.5/32 dev "$one" 2> /dev/null || true
    ;;
  *) echo "on or off?"; exit 1 ;;
esac
systemctl restart dnsmasq
echo "CGNAT is $1. Restart the WAN of your firewall to get a new address."
