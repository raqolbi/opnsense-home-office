#!/usr/bin/env python3
"""Looks for risky rules in an OPNsense configuration. It changes nothing.

    python3 check-rules.py config.xml

It knows the mistakes that are made most often, not all mistakes.
"""
import sys
import xml.etree.ElementTree as ET

root = ET.parse(sys.argv[1]).getroot()
name = {node.tag: (node.findtext("descr") or node.tag).upper() for node in root.find("interfaces")}
outside = {tag for tag, label in name.items() if label.startswith("WAN")}
problems = 0


def report(level, text):
    global problems
    problems += 1
    print(f"{level:7} {text}")


def get(rule, field):
    return (rule.findtext(field) or "").strip()


rules = [r for r in root.iterfind("./OPNsense/Firewall/Filter/rules/rule") if get(r, "enabled") == "1"]
rules.sort(key=lambda r: int(get(r, "sequence") or 0))

for tag in name:
    everything = None
    for rule in (r for r in rules if tag in get(r, "interface").split(",")):
        label = f'{name[tag]}: "{get(rule, "description") or "no description"}"'
        passes = get(rule, "action") == "pass"
        whole = all(get(rule, f) in ("any", "") for f in ("destination_net", "destination_port", "protocol"))
        if everything and not passes:
            report("DANGER", f'{label} is never reached. "{everything}" stands above it')
        if passes and tag in outside:
            if whole:
                report("DANGER", f"{label} lets the whole world in")
            elif get(rule, "destination_net") in ("wanip", "(self)", tag + "ip") and \
                    get(rule, "destination_port") in ("", "any", "22", "80", "443", "ssh", "http", "https"):
                report("DANGER", f"{label} opens the login page or SSH of the firewall")
        if passes and whole and tag not in outside and not everything:
            everything = get(rule, "description") or "no description"
        if not get(rule, "description"):
            report("untidy", f"{label}: in a year nobody knows why it is there")

if root.findtext("./system/webgui/protocol") == "http":
    report("DANGER", "the web page of the firewall works without https")
if root.findtext("./system/ssh/enabled") == "enabled":
    if root.findtext("./system/ssh/passwordauth") is not None:
        report("DANGER", "SSH accepts passwords")
    if root.findtext("./system/ssh/permitrootlogin") is not None:
        report("careful", "root may log in with SSH")

print(f"{len(rules)} rules looked at, {problems} remarks")
