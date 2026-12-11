# IP-plan

Netwerk `10.20.0.0/16`, bridge `vmbr0`, groepsblok binnen `10.20.27.0/24`.

| Host | Labadres | Tailscale-adres |
| --- | --- | --- |
| Proxmox | 10.20.27.13/16 | n.v.t. |
| edge01 | 10.20.27.211/16 | 100.106.198.115 |
| media01 | 10.20.27.212/16 | 100.83.6.51 |
| game01 | 10.20.27.213/16 | 100.67.156.52 |

Gateway: 10.20.0.1

| Hostname | Lokaal antwoord | Backend |
| --- | --- | --- |
| jellyfin.pixelpeak.test | 10.20.27.211 | 10.20.27.212:8096 |
| map.pixelpeak.test | 10.20.27.211 | 10.20.27.213:8100 |
| auth.pixelpeak.test | 10.20.27.211 | 10.20.27.212:9000 |
| admin.pixelpeak.test | 10.20.27.211 | 10.20.27.212:8080 |
| join.pixelpeak.test | 10.20.27.211 | 10.20.27.212:8000 |
| mc.pixelpeak.test | 10.20.27.213 | poort 25565, niet via Traefik |

> 📸 **SCREENSHOT S-04:** `arping -D -I vmbr0 -c 3 ADRES` en `ip -br a` per VM.
