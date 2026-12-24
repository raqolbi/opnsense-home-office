#!/bin/bash
# Walks from your own cable to a web page, and stops at the first step that fails.
#   bash where-is-it.sh
gw=$(ip -4 route show default | awk '{print $3; exit}')

step() {
  printf '%-40s' "$1"
  if bash -c "$2" > /dev/null 2>&1; then echo "ok"; else echo "HERE IT IS"; echo "   $3"; exit 1; fi
}

step "1  I have an address and a gateway" "[ -n '$gw' ]" \
     "No cable, no Wi-Fi, or nobody who hands out addresses."
# A gateway may refuse a ping. That it is there, you also see in the list of neighbours.
step "2  my gateway $gw is there" "ping -c 2 -W 1 $gw || ip neigh show $gw | grep -q 'lladdr.*\(REACHABLE\|DELAY\|STALE\)'" \
     "Wrong gateway, wrong VLAN, or the firewall is off."
step "3  something far away answers" "ping -c 2 -W 1 1.1.1.1 || ping -c 2 -W 1 9.9.9.9" \
     "The provider, the WAN, or a rule."
step "4  names work" "timeout 10 getent ahostsv4 debian.org" \
     "DNS. The internet itself is fine."
step "5  a web page opens" "curl -s -m 8 -o /dev/null https://debian.org/" \
     "A rule for this door, or the clock of this computer is wrong."
echo "Everything works from here. Then it is that one page, or that one program."
