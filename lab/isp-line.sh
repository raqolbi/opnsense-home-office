#!/bin/bash
# Breaks the line of a practice provider behind its own box, and mends it again.
# The box of the provider keeps answering. Only the internet behind it is gone.
#   sudo bash isp-line.sh cut 1     nothing gets beyond ISP 1
#   sudo bash isp-line.sh cut 2     nothing gets beyond ISP 2
#   sudo bash isp-line.sh mend      both lines work again
# It also gives you an address that is "somewhere on the internet": http://192.0.2.1
set -e
mapfile -t cards < <(sed -n 's/^interface=//p' /etc/dnsmasq.d/isp.conf)
ip addr replace 192.0.2.1/32 dev lo
nft delete table ip line 2> /dev/null || true
case $1 in
  cut)
    card=${cards[$(($2 - 1))]}
    nft -f - << X
table ip line {
  chain here {
    type filter hook input priority -10;
    iifname "$card" ip daddr 192.0.2.1 drop
  }
  chain beyond {
    type filter hook forward priority -10;
    iifname "$card" drop
    oifname "$card" drop
  }
}
X
    echo "The line of ISP $2 is broken." ;;
  mend) echo "Both lines work." ;;
  *) echo "cut 1, cut 2 or mend?"; exit 1 ;;
esac
