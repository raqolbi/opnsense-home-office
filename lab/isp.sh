#!/bin/bash
# Turns a small Debian machine into the internet provider of the practice network.
#   first network card   the real internet, through VirtualBox
#   second network card  "ISP 1", 203.0.113.0/24
#   third network card   "ISP 2", 198.51.100.0/24
# Run it once, with sudo.
set -e
up=$(ip -4 route show default | awk '{print $5; exit}')
mapfile -t cards < <(ls /sys/class/net | grep -vxE "lo|$up" | sort)
[ ${#cards[@]} -eq 2 ] || { echo "I need three network cards, and found $((${#cards[@]} + 1))."; exit 1; }
one=${cards[0]} two=${cards[1]}

apt-get update -q > /dev/null
DEBIAN_FRONTEND=noninteractive apt-get -o DPkg::Lock::Timeout=300 install -yq nftables dnsmasq iperf3 python3 < /dev/null > /dev/null 2>&1 || true

echo net.ipv4.ip_forward=1 > /etc/sysctl.d/90-isp.conf
sysctl -q --system

# A desktop has its own network manager. It must leave these two cards alone.
if [ -d /etc/NetworkManager ]; then
  mkdir -p /etc/NetworkManager/conf.d
  printf '[keyfile]\nunmanaged-devices=interface-name:%s;interface-name:%s\n' "$one" "$two" > /etc/NetworkManager/conf.d/isp.conf
  systemctl reload NetworkManager 2> /dev/null || true
fi

cat > /etc/systemd/system/isp-addresses.service << X
[Unit]
Description=Addresses of the two practice providers
Before=dnsmasq.service
[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/bin/sh -c "ip link set $one up; ip addr replace 203.0.113.1/24 dev $one; ip link set $two up; ip addr replace 198.51.100.1/24 dev $two"
[Install]
WantedBy=multi-user.target
X

cat > /etc/nftables.conf << X
flush ruleset
table ip isp {
  chain out {
    type nat hook postrouting priority srcnat;
    oifname "$up" masquerade
  }
}
X

cat > /etc/dnsmasq.d/isp.conf << X
interface=$one
interface=$two
bind-interfaces
no-resolv
server=1.1.1.1
server=9.9.9.9
dhcp-range=203.0.113.10,203.0.113.99,12h
dhcp-range=198.51.100.10,198.51.100.99,12h
X

# A web page that only says who is asking.
cat > /usr/local/bin/who-is-asking << 'X'
#!/usr/bin/env python3
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

class Page(BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.end_headers()
        self.wfile.write(f"I see you as {self.client_address[0]}\n".encode())

ThreadingHTTPServer(("", 80), Page).serve_forever()
X
chmod +x /usr/local/bin/who-is-asking
cat > /etc/systemd/system/who-is-asking.service << X
[Unit]
Description=Tells visitors their own address
[Service]
ExecStart=/usr/local/bin/who-is-asking
Restart=always
[Install]
WantedBy=multi-user.target
X

systemctl daemon-reload
systemctl enable -q isp-addresses nftables dnsmasq who-is-asking
systemctl restart isp-addresses nftables dnsmasq who-is-asking
echo "ISP 1 is on $one, ISP 2 is on $two. Ready."
