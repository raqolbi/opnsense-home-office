# Jaringan untuk rumah dan kantor kecil, dengan OPNsense

[English](README.md) · **Bahasa Indonesia**

File-file di balik seri *[OPNsense dari Nol](https://raqolbi.my.id/id/notes/opnsense-from-scratch/)*: firewall milik sendiri, dilatih di jaringan yang hanya ada di komputer Anda.

| File | Kegunaannya | Mulai bagian |
| --- | --- | --- |
| `lab/isp.sh` | mengubah mesin Debian kecil menjadi dua penyedia internet | 2 |
| `lab/isp-cgnat.sh` | membuat penyedia latihan 1 membagi satu alamat untuk semua pelanggannya | 16 |
| `vps/doorkeeper.sh` | server sewaan yang meneruskan VPN Anda tanpa bisa membacanya | 16 |
| `lab/isp-line.sh` | memutus jalur sebuah penyedia latihan, dan memperbaikinya | 18 |
| `lab/isp-speed.sh` | memberi jalur penyedia latihan 1 batas kecepatan dan antrean panjang | 19 |
| `lab/isp-bad-page.sh` | halaman tak berbahaya dengan satu baris mencurigakan, untuk menguji Suricata | 21 |
| `scripts/where-is-it.sh` | berjalan dari kabel Anda sampai sebuah halaman web, dan berhenti di langkah pertama yang gagal | 23 |
| `scripts/redact.py` | mengeluarkan kata sandi dan kunci dari berkas pengaturan sebelum Anda memperlihatkannya kepada siapa pun | 25 |
| `scripts/check-rules.py` | mencari aturan berisiko di sebuah berkas pengaturan | 25 |

Alamat `203.0.113.0/24` dan `198.51.100.0/24` disisihkan untuk dokumentasi dan tidak ada di internet.

Tidak ada kata sandi maupun kunci di repo ini.

Setiap bagian seri yang mengubah file punya tag, `part-NN`.

## Lisensi

[MIT](LICENSE)
