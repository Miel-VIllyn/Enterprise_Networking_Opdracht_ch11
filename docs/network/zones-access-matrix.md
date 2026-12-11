# Zones en toegangsregelmatrix

| Zone | Inhoud |
| --- | --- |
| Staff | gewone medewerkers |
| IT | beheerderswerkstations |
| Media services | Jellyfin, Authentik, adminapp, uitnodigingspagina |
| Game | Minecraft, kaartbackend |
| Management | Proxmox, SSH, Traefik-dashboard |
| Guest | niet-vertrouwde toestellen |
| DMZ/edge | Traefik |

De zones zijn logisch: alle VM's zitten op hetzelfde laag-2-netwerk.

Dit is het **bedoelde** beleid. Vergelijk elke regel met de echte firewallregels en Tailscale-policy.

| # | Bron | Doel | Protocol/poort | Actie | Reden | Enforcement | Test |
| ---: | --- | --- | --- | --- | --- | --- | --- |
| 1 | Lokale labclient | edge01 | TCP/80 | toestaan | webtoegang, join | Proxmox-firewall | WEB-01 |
| 2 | Tailnetlid | edge01 | TCP/80, TCP+UDP/53 | toestaan | web en DNS | Tailscale-policy | VPN-01, DNS-01 |
| 3 | edge01 | media01 | TCP/8000, 8080, 8096, 9000 | toestaan | proxy naar backends | Proxmox-firewall | PRX-01 |
| 4 | edge01 | game01 | TCP/8100 | toestaan | kaartbackend | Proxmox-firewall | MAP-01 |
| 5 | Eindgebruiker | media01 | TCP/8096 | weigeren | alleen via Traefik | Proxmox-firewall | PRX-02 |
| 6 | Eindgebruiker | media01 | TCP/8000, 8080, 9000, 9443 | weigeren | geen omzeiling | Proxmox-firewall | WEB-02, PRX-03 |
| 7 | Eindgebruiker | game01 | TCP/8100 | weigeren | geen omzeiling van forward auth | Proxmox-firewall | MAP-03 |
| 8 | Iedereen | media01 | TCP/5432 | weigeren | database intern | geen `ports:` in Compose | PRX-03 |
| 9 | Authentik server/worker | PostgreSQL | TCP/5432 | toestaan | applicatiedata | Docker-netwerk | PRX-03 |
| 10 | Lokale speler | game01 | TCP/25565 | toestaan | lokaal spelen | firewall, whitelist | MC-01 |
| 11 | group:pp-minecraft | game01 (Tailscale) | TCP/25565 | toestaan | externe playtest | Tailscale-policy, whitelist | VPN-02 |
| 12 | Andere tailnetleden | game01 (Tailscale) | TCP/25565 | weigeren | least privilege | Tailscale-policy | VPN-03, MC-02 |
| 13 | Iedereen | game01 | TCP/25575 | weigeren | geen RCON | niet gepubliceerd (R-03) | MC-02 |
| 14 | IT | alle VM's | TCP/22 | toestaan | beheer met sleutel | firewall, sshd | MGT-01 |
| 15 | Staff, playtester, Guest | management | TCP/22, 8006 | weigeren | geen beheer | firewall, Tailscale-policy | SEC-01, SEC-02 |

> 📸 **SCREENSHOT S-05:** actieve firewallregels per VM.
