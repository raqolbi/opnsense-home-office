#!/bin/bash
# A web page on the internet of the practice network with one suspicious line:
# what a hacker sees after breaking into a server. It does nothing.
#   http://203.0.113.1:8088/    in plain text
#   https://203.0.113.1:8443/   the same page, encrypted
#   sudo bash isp-bad-page.sh           start (stops by itself after a restart)
#   sudo bash isp-bad-page.sh stop
set -e
systemctl stop bad-page 2> /dev/null || true
[ "$1" = stop ] && exit 0
d=/srv/bad-page
mkdir -p $d/www
echo 'uid=0(root) gid=0(root) groups=0(root)' > $d/www/index.html
openssl req -x509 -newkey rsa:2048 -nodes -days 30 -subj /CN=practice \
  -keyout $d/key.pem -out $d/cert.pem 2> /dev/null
cat > $d/serve.py << 'X'
import functools, http.server, ssl, threading
page = functools.partial(http.server.SimpleHTTPRequestHandler, directory="/srv/bad-page/www")
plain = http.server.ThreadingHTTPServer(("", 8088), page)
locked = http.server.ThreadingHTTPServer(("", 8443), page)
context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
context.load_cert_chain("/srv/bad-page/cert.pem", "/srv/bad-page/key.pem")
locked.socket = context.wrap_socket(locked.socket, server_side=True)
threading.Thread(target=plain.serve_forever, daemon=True).start()
locked.serve_forever()
X
systemd-run -q --unit=bad-page python3 $d/serve.py
echo "The page is there, on door 8088 and, encrypted, on door 8443."
