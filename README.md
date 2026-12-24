# A network for a home and a small office, with OPNsense

**English** · [Bahasa Indonesia](README.id.md)

The files behind the series *[OPNsense from Scratch](https://raqolbi.my.id/notes/opnsense-from-scratch/)*: a firewall of your own, practised in a network that only exists on your computer.

| File | What it is for | From part |
| --- | --- | --- |
| `lab/isp.sh` | turns a small Debian machine into two internet providers | 2 |
| `lab/isp-cgnat.sh` | lets practice provider 1 share one address among all its customers | 16 |
| `vps/doorkeeper.sh` | a rented server that passes on your VPN without being able to read it | 16 |
| `lab/isp-line.sh` | breaks the line of a practice provider, and mends it | 18 |
| `lab/isp-speed.sh` | gives the line of practice provider 1 a speed limit and a long queue | 19 |
| `lab/isp-bad-page.sh` | a harmless page with one suspicious line, to test Suricata | 21 |
| `scripts/where-is-it.sh` | walks from your cable to a web page, and stops at the first step that fails | 23 |
| `scripts/redact.py` | takes the passwords and keys out of a configuration before you show it to anyone | 25 |
| `scripts/check-rules.py` | looks for risky rules in a configuration | 25 |

The addresses `203.0.113.0/24` and `198.51.100.0/24` are set aside for documentation and do not exist on the internet.

There are no passwords or keys in this repository.

Each part of the series that changes a file has a tag, `part-NN`.

## License

[MIT](LICENSE)
