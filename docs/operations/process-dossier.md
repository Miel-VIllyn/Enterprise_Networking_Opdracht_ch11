# Procesdossier

## Bouwvolgorde

VM's → VPN → reverse proxy → identity → netwerk (firewall) → applicaties → tests.

De opdracht plaatst het netwerk vroeger. Wij voerden die laag **na de identity-stap** uit door problemen met de firewall. Doorheen de opdracht testten we per onderdeel; op het einde volgde een volledige testronde (09/12/2026).

| Fase | Wat | Keuze | Problemen en bijsturing | Controle vóór de volgende stap | Datum / commit / issue |
| --- | --- | --- | --- | --- | --- |
| 1. VM's | drie Debian-VM's, sudo, vast IP, SSH-sleutels, Docker | [ADR 001](../architecture/decisions/001-drie-vms.md) | cdrom-repository bij updates; DNS voor de Docker-repository | SSH met sleutel (MGT-01) | 9/11/2026 |
| 2. VPN | Tailscale en Minecraft-groep | eigen node per VM, geen subnetroutes | Traefik luisterde niet op het Tailscale-adres (opgelost met de proxy) | curl over tailnet (VPN-01) | 7/12/2026 |
| 3. Reverse proxy | Traefik | [ADR 002](../architecture/decisions/002-traefik-file-provider.md), [006](../architecture/decisions/006-http-zonder-tls.md) | fouten in de eerste config | juiste routing (PRX-01) | 4/12/2026 |
| 4. Identity | Authentik, groepen, enrollment, OIDC, forward auth, TOTP | [ADR 004](../architecture/decisions/004-oidc-en-forward-auth.md), [005](../architecture/decisions/005-jellyfin-sso-plugin.md) | SSO hing door `frameDeny`; uitnodiging bleef bruikbaar tot de flow werd aangepast | JEL-01, IAM-01, IAM-03, IAM-04 | 5/12/2026 |
| 5. Netwerk | Proxmox-firewall | [ADR 003](../architecture/decisions/003-proxmox-firewall.md) | firewall stond eerst niet volledig aan | backendaanvragen lopen in timeout (SEC-01, PRX-02) | 7/12/2026 |
| 6. Applicaties | join-pagina, Jellyfin, Paper met BlueMap, adminapp | [ADR 007](../architecture/decisions/007-paper-bluemap.md) | Jellyfin had eigen headers nodig | WEB-01, MAP-01, MC-01 | 5/12/2026 - 6/12/2026 |
| 7. Tests | volledige acceptatietest | positief en negatief | VPN-04 en DNS-01 niet uitgevoerd | [testmatrix](../testing/acceptance-tests.md) | 8/12/2026 |

> De applicaties waren deels nodig om proxy en identity te testen. Pas de volgorde aan als fase 6 eerder gebeurde.

## Verworpen alternatieven

- Eén headerbeleid voor alle diensten: brak Jellyfin SSO.
- `DOCKER-USER`-regels: we kozen de Proxmox-firewall.

## Gebruikte bronnen

| Bron | Waarvoor |
| --- | --- |
| Opdracht ch11 | eisen en tests |
| Setup guide PixelPeak Studios | leidraad; niet alles is zo uitgevoerd |
| https://docs.docker.com/engine/install/debian/ | Docker-installatie |
| https://docs.goauthentik.io/install-config/install/docker-compose/ | Authentik |
| https://docs.goauthentik.io/add-secure-apps/providers/proxy/server_traefik/ | forward auth |
| https://github.com/K0lin/jellyfin-plugin-sso | Jellyfin SSO |
| Workshopmateriaal | Ch5 - Ch10 |
| AI-hulp (Claude) | structureren en uitschrijven van de documentatie |

## Reflectie
### Proxmox firewall
In het begin heb ik mezelf effen buitengesloten op de `Proxmox` interface door de firewall aan te zetten zonder te controleren of het webverkeer naar proxmox nog wordt toegelaten.
Dus misschien had ik beter eerst gecontroleerd dat de default in regel een `Drop` regel is.

### jellyfin SSO
Voor jellyfin moet er gebruik gemaakt worden van een plugin voor `SSO` met Authentik uit te kunnen voeren. Ik had enkele problemen met het werkend te krijgen. Later bleek het een combinatie van verschillende items te zijn.

Ik had namelijk een oudere versie van de jellyfin server geïnstalleerd waardoor de plugin niet correct werkte.
Vervolgens was ik nog niet op de hoogte dat je de knop voor naar Authentik gestuurd te worden **manueel** moet toevoegen aan jellyfin.

Daarna had ik enkele problemen met de headers die de jellyfin plugin nodig heeft om in te kunnen loggen, doordat traefik deze headers stript raakte de jellyfin server vast op het scherm `Logging in ...`, pas na het veranderen van de headers voor enkel de jellyfin server werkte de redirect van traefik zonder problemen.

### Screenshots
Tijdens de opdracht zelf heb ik zeer weinig screenshots genomen als direct bewijs dat wat ik had geïmplementeerd effectief werkte.

### Benamingen
Doorheen de opdracht kunnen benamingen wat verschillen, dus consistentie van namen is zeker een punt waaraan ik moet werken.

### Algemeen
Voor de rest van de onderdelen die zijn afgewerkt is de opdracht vlot verlopen.

### Niet Geïmplementeerde delen
- Tailscale split DNS