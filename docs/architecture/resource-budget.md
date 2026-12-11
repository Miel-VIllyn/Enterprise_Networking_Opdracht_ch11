# Resourcebudget

Harde grens: 5 cores, 15 GB RAM, 75 GB opslag, minstens 15 GB vrij.

| VM | vCPU | RAM (GB) | Disk (GB) |
| --- | ---: | ---: | ---: |
| edge01 | 1 | 1,5 | 10 |
| media01 | 2 | 5,5 | 28 |
| game01 | 2 | 3,5 | 12 |
| **Totaal** | **5** | **10,5** | **50** |

Dit zijn de richtwaarden uit de opdracht; controleer ze tegen de werkelijke VM-configuratie (test PVE-01).

| Containerlimiet | Ingesteld |
| --- | --- |
| Minecraft | 2560 MB RAM, 2 GB heap; geen CPU-limiet |
| Jellyfin | geen limiet (risico R-07) |
| BlueMap | in de Minecraft-container, geen aparte limiet |

> 📸 **SCREENSHOT S-01:** Proxmox-overzicht met per VM vCPU, RAM en disk.
>
> 📸 **SCREENSHOT S-02:** `qm list`, `free -h`, `df -h` tijdens een Jellyfin- en Minecrafttest.
