#!/usr/bin/env python3
"""Takes passwords, keys and certificates out of an OPNsense configuration.

    python3 redact.py config.xml clean.xml

Rules, addresses inside your house, names and descriptions stay, because
somebody who helps you needs them. Read the result yourself before you share it.
"""
import re, sys
import xml.etree.ElementTree as ET

SECRET = re.compile(r"pass(word|wd|phrase)?$|secret|psk|shared_?key|priv(ate)?_?key|^prv$|otp_seed|"
                    r"api_?key|authorizedkeys|statickey|token|community|^crt$|^key$", re.I)
LONG = re.compile(r"[A-Za-z0-9+/=_-]{40,}")

tree = ET.parse(sys.argv[1])
found = {}
for node in tree.iter():
    text = (node.text or "").strip()
    if len(node) or not text or text in ("0", "1"):
        continue
    if SECRET.search(node.tag) or LONG.search(text):
        node.text = "REMOVED"
        found[node.tag] = found.get(node.tag, 0) + 1
tree.write(sys.argv[2])
for tag, count in sorted(found.items()):
    print(f"{count:3}  {tag}")
print(f"{sum(found.values()):3}  removed in total")
