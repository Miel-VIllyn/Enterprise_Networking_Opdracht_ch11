# PixelPeak Studios - enterprise-labomgeving

Integratieopdracht Enterprise Networks. Een kleine dienstenomgeving op Proxmox met Tailscale, Traefik, Authentik, Jellyfin, een uitnodigingspagina, een wereldkaart en een Minecraft-server.

## Overzicht

| VM | Adres | Rol |
| --- | --- | --- |
| edge01 | 10.20.27.211 | Traefik, Tailscale, interne DNS |
| media01 | 10.20.27.212 | Jellyfin, Authentik, PostgreSQL, adminapp, uitnodigingspagina |
| game01 | 10.20.27.213 | Minecraft (Paper), BlueMap, Tailscale |

| Dienst | Adres | Toegang |
| --- | --- | --- |
| Uitnodigingspagina | http://join.pixelpeak.test | zonder login |
| Authentik | http://auth.pixelpeak.test | login en enrollment |
| Jellyfin | http://jellyfin.pixelpeak.test | OIDC |
| Wereldkaart | http://map.pixelpeak.test | forward auth, pp-map-viewers |
| Adminapp | http://admin.pixelpeak.test | forward auth, pp-it-admins, TOTP |
| Minecraft | mc.pixelpeak.test:25565 | lokaal of Tailscale-policy, plus whitelist |

## Leeswijzer

1. [Architectuur](docs/architecture/overview.md), [resourcebudget](docs/architecture/resource-budget.md), [beslissingen](docs/architecture/decisions/)
2. [IP-plan](docs/network/ip-plan.md), [zones en toegangsmatrix](docs/network/zones-access-matrix.md)
3. [Tailscale](docs/access/tailscale-policy.md), [reverse proxy](docs/access/reverse-proxy.md), [identity](docs/access/identity-access-matrix.md), [enrollment en lifecycle](docs/access/enrollment-lifecycle.md)
4. [Installatierunbook](docs/operations/installation-runbook.md), [incidentrapport](docs/operations/incident-report.md)
5. [Procesdossier](docs/operations/process-dossier.md), [bijdragen en reflectie](docs/operations/contributions.md)
6. [Acceptatietests](docs/testing/acceptance-tests.md), [risicoregister](docs/testing/risk-register.md)

## Configuratie

- [edge01](edge01/compose.yml), [media01](media01/compose.yml), [game01](game01/compose.yml)
- Kopieer het juiste blok uit `.env.example` naar een lokale `.env`. Commit nooit een `.env`.

## Eindvraag: waarom verschillende beveiligingslagen?

Elke dienst heeft een ander soort gebruiker en een ander protocol. De uitnodigingspagina is statisch en bevat niets gevoeligs, dus ze heeft geen login nodig, maar haar backend blijft wel afgeschermd. Jellyfin heeft eigen sessies en gebruikt daarom OIDC. De wereldkaart heeft zelf geen groepscontrole en krijgt die van forward auth. Minecraft is geen HTTP-dienst: daar beperken de Tailscale-policy (extern) en de whitelist (altijd) de toegang.

Geen laag vervangt een andere. Tailscale bepaalt of je een node en poort bereikt, Traefik welke route naar welke backend gaat, Authentik wie je bent en welke webapp je mag gebruiken, en de whitelist wie mag spelen. Registratie levert alleen `pp-pending-players` op, en die groep geeft geen enkel dienstrecht.
