# Risicoregister

| ID | Risico | Kans | Impact | Maatregel | Status |
| --- | --- | --- | --- | --- | --- |
| R-01 | HTTP zonder TLS | middel | hoog | labwachtwoorden; TLS met interne CA | aanvaard |
| R-02 | Traefik-dashboard zonder login via `Host: traefik.localhost` | hoog | hoog | dashboard uitschakelen | open |
| R-03 | RCON staat aan (strijdig met 6.3 en 6.11) | middel | hoog | uitschakelen, console pipe | open |
| R-04 | Authentik, adminapp en join binden op alle interfaces | middel | hoog | op labadres binden; firewall controleren | open |
| R-05 | PostgreSQL deelt een netwerk met de adminapp | laag | hoog | apart intern netwerk | open |
| R-06 | Jellyfin-map `media` is beschrijfbaar | laag | middel | read-only mounten | open |
| R-07 | Geen limieten op Jellyfin, geen CPU-limiet op Minecraft | middel | middel | limieten instellen | open |
| R-08 | Images niet exact gepind | middel | middel | exacte tags of digests | open |
| R-09 | akadmin zonder TOTP | middel | hoog | TOTP instellen | open |
| R-10 | Jellyfin-sessie blijft mogelijk geldig na offboarding | middel | middel | sessie in Jellyfin intrekken | te onderzoeken |
| R-11 | Eén host en één instantie per dienst | laag | hoog | back-ups; productie: redundantie | aanvaard |
| R-12 | VM's delen laag 2 | middel | middel | firewall per VM; productie: VLAN's | aanvaard |
| R-13 | Docker-socket in Traefik | laag | hoog | Docker-provider verwijderen | open |
