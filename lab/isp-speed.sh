#!/bin/bash
# Gives the line of ISP 1 a speed limit, with the kind of long queue that many
# boxes of providers have.
#   sudo bash isp-speed.sh 50 20    50 Mbit/s down, 20 Mbit/s up
#   sudo bash isp-speed.sh off
set -e
card=$(sed -n 's/^interface=//p' /etc/dnsmasq.d/isp.conf | head -1)
tc qdisc del dev "$card" root 2> /dev/null || true
tc qdisc del dev "$card" ingress 2> /dev/null || true
ip link del ifb0 2> /dev/null || true
[ "$1" = off ] && { echo "No limit."; exit 0; }
[ -n "$2" ] || { echo "Two numbers, or off."; exit 1; }
# down: what leaves this card. up: what comes in is sent through a second queue first
tc qdisc add dev "$card" root handle 1: netem delay 1ms limit 10000
tc qdisc add dev "$card" parent 1:1 handle 2: tbf rate "$1"mbit burst 64kb latency 400ms
modprobe ifb numifbs=0
ip link add ifb0 type ifb
ip link set ifb0 up
tc qdisc add dev "$card" handle ffff: ingress
tc filter add dev "$card" parent ffff: matchall action mirred egress redirect dev ifb0
tc qdisc add dev ifb0 root tbf rate "$2"mbit burst 64kb latency 400ms
echo "ISP 1 now does $1 Mbit/s down and $2 Mbit/s up."
