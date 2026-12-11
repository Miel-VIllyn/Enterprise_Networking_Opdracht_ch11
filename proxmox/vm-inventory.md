# VM-inventaris

| VM | VMID | OS | vCPU | RAM | Disk | Adres | Diensten |
| --- | --- | --- | ---: | ---: | ---: | --- | --- |
| edge01 | 100 | Debian | 1 | 1,5 GB | 10 GB | 10.20.27.211 | Traefik, Tailscale |
| media01 | 101 | Debian | 2 | 5,5 GB | 28 GB | 10.20.27.212 | Jellyfin, Authentik, PostgreSQL, adminapp, join |
| game01 | 102 | Debian | 2 | 3,5 GB | 12 GB | 10.20.27.213 | Minecraft, BlueMap, Tailscale |

Resources zijn richtwaarden uit de opdracht: controleren met `qm config VMID`.
