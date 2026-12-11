# Setup guide PixelPeak Studios

Dec 8, 2026

## Waar eerst aan werken

Volgens de eindcheck in je opdrachtbestand staat de basis al, en ontbreken vooral enrollment, isolatie, bewijs en afwerking. Werk in deze volgorde:

- [ ] Backendpoorten, database, RCON en management afschermen (stap 4)
- [ ] Uitnodigingspagina op media01, lokaal en via Tailscale (stap 6)
- [ ] Enrollment met uitnodiging naar pp-pending-players (stap 5)
- [ ] Goedkeuring en offboarding aantonen (stap 5)
- [ ] Alle positieve en negatieve tests met context en bewijs (stap 7)
- [ ] Repository controleren op secrets, media en persoonsgegevens (stap 7)
- [ ] Elk teamlid oefent uitleg en demo (stap 7)

Stappen 1 tot 6 beschrijven ook de afgevinkte onderdelen, zodat je ze kunt controleren. Vervang HOOFDLETTERWAARDEN door je eigen waarden. De voorbeelden zijn niet in jullie lab getest.

## 1. Plan: adressen, VM's en repository

Leg adressen en resources vast vóór je iets installeert. Alle VM's hangen aan vmbr0 met masker /16 en de labgateway.

| Machine | Adres | vCPU | RAM (GB) | Disk (GB) |
| --- | --- | --- | --- | --- |
| Proxmox | 10.20.27.X0 | 5 totaal | 15 totaal | 75 totaal |
| edge01 | EDGE\_IP | 1 | 1,5 | 10 |
| media01 | MEDIA\_IP | 2 | 5,5 | 28 |
| game01 | GAME\_IP | 2 | 3,5 | 12 |

1. Controleer elk adres op conflicten, bv. `arping -D -I vmbr0 -c 3 ADRES`.
2. Maak de mappenstructuur uit sectie 9 van de opdracht.
3. Zet `.env`, `*.key`, `acme.json`, volumes, werelden en media in `.gitignore`.
4. Maak issues per mijlpaal en noteer elke ontwerpkeuze in `docs/architecture/decisions/`.

## 2. VM-baseline en Docker (op elke VM)

Elke VM krijgt dezelfde basis: sudo-gebruiker, SSH-sleutels, updates, tijdsync en Docker.

```bash
sudo hostnamectl set-hostname edge01
sudo apt update && sudo apt full-upgrade -y
sudo apt install -y openssh-server ca-certificates curl
timedatectl status
sudo ss -tulpn   # bewaar als listenerinventaris 'voor'
```

Kopieer je sleutel met `ssh-copy-id`. Zet daarna in `/etc/ssh/sshd_config.d/10-hardening.conf`:

```
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
```

Test met `sudo sshd -t`, herlaad SSH en hou je oude sessie open tot een nieuwe login werkt.

Installeer Docker Engine en Compose v2 via de [officiële apt-repository voor Debian](https://docs.docker.com/engine/install/debian/). Controleer met `docker version` en `docker compose version`. Lidmaatschap van de groep `docker` is gelijk aan rootrechten, dus beperk dat tot beheerders.

## 3. Tailscale en DNS

Elke VM is een eigen getagde node, zonder subnetroutes of exit node.

```bash
curl -fsSL https://tailscale.com/install.sh | sh
sudo tailscale up --advertise-tags=tag:edge --hostname=edge01 --accept-dns=false
# media01: tag:media    game01: tag:game
```

Policy (vervang de standaard allow-all volledig):

```json
{
  "groups": { "group:pp-minecraft": ["PLAYTESTER_LOGIN"] },
  "tagOwners": {
    "tag:edge": ["autogroup:admin"],
    "tag:media": ["autogroup:admin"],
    "tag:game": ["autogroup:admin"]
  },
  "acls": [
    { "action": "accept", "src": ["autogroup:member"], "proto": "tcp", "dst": ["tag:edge:53,80,443"] },
    { "action": "accept", "src": ["autogroup:member"], "proto": "udp", "dst": ["tag:edge:53"] },
    { "action": "accept", "src": ["group:pp-minecraft"], "proto": "tcp", "dst": ["tag:game:25565"] }
  ],
  "tests": [
    { "src": "PLAYTESTER_LOGIN", "accept": ["tag:game:25565"], "deny": ["tag:game:22", "tag:media:8096"] },
    { "src": "MEDIA_LOGIN", "accept": ["tag:edge:80"], "deny": ["tag:game:25565"] }
  ]
}
```

Deze policy geeft geen SSH via Tailscale: beheer verloopt dan via het labnetwerk.

**DNS op edge01.** Lokale clients en tailnetclients hebben andere antwoorden nodig. Draai daarom twee dnsmasq-containers: één luistert op EDGE\_IP, één op EDGE\_TS\_IP.

| Naam | Lokaal antwoord | Tailnet-antwoord |
| --- | --- | --- |
| jellyfin, auth, admin, join, map (.pixelpeak.test) | EDGE\_IP | EDGE\_TS\_IP |
| mc.pixelpeak.test | GAME\_IP | GAME\_TS\_IP |

Stel in de Tailscale-console bij DNS een Split DNS-nameserver in: domein `pixelpeak.test`, server EDGE\_TS\_IP.

Analyseer het pad met `tailscale status` en `tailscale ping game01` (direct, peer relay of DERP).

## 4. Traefik en backendisolatie

Traefik is de enige weg naar de webdiensten, en de backends weigeren alle andere bronnen.

**edge01.** Pin een v3-versie, gebruik de file provider (geen Docker-socket nodig) en publiceer op EDGE\_IP en EDGE\_TS\_IP. Static config:

```yaml
entryPoints:
  web:
    address: ":80"
providers:
  file:
    directory: /etc/traefik/dynamic
api:
  dashboard: false
accessLog:
  fields:
    names:
      RequestPath: drop
      RequestLine: drop
```

Dynamic config (join en jellyfin zonder auth-middleware; admin zoals map):

```yaml
http:
  middlewares:
    headers:
      headers:
        contentTypeNosniff: true
        referrerPolicy: same-origin
    authentik:
      forwardAuth:
        address: http://MEDIA_IP:9000/outpost.goauthentik.io/auth/traefik
        trustForwardHeader: false
        authResponseHeaders: [X-authentik-username, X-authentik-groups, X-authentik-email, X-authentik-name, X-authentik-uid]
  routers:
    join: { rule: "Host(`join.pixelpeak.test`)", service: join, middlewares: [headers] }
    jellyfin: { rule: "Host(`jellyfin.pixelpeak.test`)", service: jellyfin, middlewares: [headers] }
    auth: { rule: "Host(`auth.pixelpeak.test`)", service: authentik }
    map: { rule: "Host(`map.pixelpeak.test`)", service: map, middlewares: [headers, authentik], priority: 10 }
    map-outpost: { rule: "Host(`map.pixelpeak.test`) && PathPrefix(`/outpost.goauthentik.io/`)", service: authentik, priority: 15 }
  services:
    join: { loadBalancer: { servers: [{ url: "http://MEDIA_IP:8081" }] } }
    jellyfin: { loadBalancer: { servers: [{ url: "http://MEDIA_IP:8096" }] } }
    authentik: { loadBalancer: { servers: [{ url: "http://MEDIA_IP:9000" }] } }
    map: { loadBalancer: { servers: [{ url: "http://GAME_IP:8080" }] } }
```

De opbouw volgt het [Traefik-voorbeeld van authentik](https://docs.goauthentik.io/add-secure-apps/providers/proxy/server_traefik/). De regel dat Authentik-beheer alleen voor IT is, test je met een gewone gebruiker.

**media01 en game01.** Bind poorten op het labadres, bv. `"MEDIA_IP:8096:8096"`. Dat alleen volstaat niet: ufw filtert [gepubliceerde Docker-poorten niet](https://docs.docker.com/network/packet-filtering-firewalls/). Gebruik de [DOCKER-USER-keten](https://docs.docker.com/engine/network/firewall-iptables/) (bij de standaard iptables-backend):

```bash
# media01: 8081 8096 9000 en de adminpoort indien gepubliceerd
# game01: 8080 (niet 25565)
for P in 8081 8096 9000; do
  sudo iptables -I DOCKER-USER -p tcp ! -s EDGE_IP -m conntrack --ctorigdstport $P --ctdir ORIGINAL -j DROP
done
```

Maak de regels persistent met een script en een systemd-unit die na `docker.service` start. Test na een reboot vanaf een andere client: `nc -vz MEDIA_IP 8096` moet falen, vanaf edge01 slagen.

PostgreSQL krijgt geen `ports:` en zit op een eigen netwerk met `internal: true`, enkel met Authentik server en worker.

## 5. Authentik: groepen, toegang, enrollment

Gebruik het [officiële compose-bestand](https://docs.goauthentik.io/install-config/install/docker-compose/), hou de versie vast gepind en zet secrets in `.env`.

**Groepen en testaccounts:** pp-pending-players, pp-playtesters, pp-map-viewers, pp-media-users, pp-it-admins, met minstens één testaccount per rol.

| Applicatie | Type | Toegelaten (group binding) |
| --- | --- | --- |
| Jellyfin | OAuth2/OIDC, strikte redirect URI | pp-media-users |
| Wereldkaart | Proxy, forward auth single application | pp-map-viewers (eventueel pp-it-admins) |
| Adminapp | Proxy, forward auth single application | pp-it-admins + TOTP |

Voeg beide proxy-apps toe aan de embedded outpost. Een app zonder binding is open voor elke aangemelde gebruiker, dus controleer elke app.

**TOTP.** Gebruik een Authenticator Validation stage met alleen TOTP, verplicht voor pp-it-admins. Test ook met een bestaande SSO-sessie dat de adminapp niet zonder TOTP bereikbaar is.

**Enrollmentflow** (designation Enrollment), stages in volgorde:

1. Invitation stage, met *Continue flow without invitation* uit.
2. Prompt stage: gebruikersnaam, naam, e-mail, wachtwoord tweemaal.
3. User Write stage: altijd nieuwe gebruiker aanmaken, groep `pp-pending-players`.
4. User Login stage.

Maak per kandidaat een uitnodiging onder Directory > Invitations: single use, korte vervaltijd, gekoppeld aan deze flow. Test een ontbrekend, verzonnen, verlopen en hergebruikt token.

**Lifecycle** (`docs/access/enrollment-lifecycle.md`):

| Overgang | Wie | Acties | Bewijs |
| --- | --- | --- | --- |
| uitgenodigd | IT | uitnodiging maken | event model created |
| naar pending | kandidaat | registreren | event user write; alle diensten geweigerd |
| naar goedgekeurd | IT | alleen nodige groep; apart Tailscale-groep en whitelist | event model updated; policytest |
| naar gedeactiveerd | IT | account uit, sessies verwijderen, groepen weg, Tailscale-groep, whitelist, kick | oude en nieuwe sessie getest |

Een bestaande Jellyfin-sessie blijft mogelijk geldig na deactivatie in Authentik. Onderzoek dat, en trek de sessie zo nodig in Jellyfin zelf in.

## 6. Applicaties

**Uitnodigingspagina (media01).** Statische HTML/CSS in een gepinde nginx-container:

```yaml
  join:
    image: nginx:${NGINX_TAG}
    ports: ["MEDIA_IP:8081:80"]
    volumes: ["./join-page:/usr/share/nginx/html:ro"]
    restart: unless-stopped
```

Zet erop: voorstelling, voorwaarden en gedragsregels, uitleg over de persoonlijke uitnodiging, een knop "Ik heb een uitnodiging" en de melding dat registratie nog geen toegang geeft. De knop legt uit dat je de ontvangen link opent; plaats nooit een token op de pagina.

**Jellyfin (media01).** Media read-only, geheugen- en CPU-limiet, EDGE\_IP als known proxy, een lokaal break-glassaccount. Zorg dat de container `auth.pixelpeak.test` kan oplossen (bv. via `extra_hosts`).

Controleer je pluginversie. De [oorspronkelijke SSO-plugin van 9p4 is sinds mei 2026 gearchiveerd](https://github.com/voc0der/jellyfin-plugin-sso); versie 4.0.0.4 hoort bij Jellyfin 10.11. Op Jellyfin 12 laat die versie accounts achter met een leeg wachtwoord. Pin je versies en vraag de docent welke plugin goedgekeurd is.

**Minecraft (game01).**

```yaml
services:
  mc:
    image: itzg/minecraft-server:${MC_IMAGE_TAG}
    environment:
      EULA: "TRUE"
      VERSION: "${MC_VERSION}"
      MEMORY: "1800M"
      MAX_PLAYERS: "5"
      ONLINE_MODE: "TRUE"
      ENABLE_WHITELIST: "TRUE"
      ENFORCE_WHITELIST: "TRUE"
      ENABLE_RCON: "FALSE"
      CREATE_CONSOLE_IN_PIPE: "TRUE"
      VIEW_DISTANCE: "6"
      SIMULATION_DISTANCE: "4"
    ports: ["GAME_IP:25565:25565", "GAME_TS_IP:25565:25565"]
    volumes: ["world:/data"]
    mem_limit: 2500m
    cpus: 1.5
    restart: unless-stopped
volumes:
  world:
```

Whitelist zonder RCON: `docker compose exec --user 1000 mc mc-send-to-console whitelist add NAAM`. Controleer na een reboot dat de binding op GAME\_TS\_IP lukt; Tailscale moet vóór de container actief zijn.

**Wereldkaart (game01).** Genereer één keer een kaart van de labwereld, serveer ze met nginx op `GAME_IP:8080` (max. 256 MB RAM) en stop de renderer.

**Adminapp (media01).** Een kleine app zoals `traefik/whoami` toont alle headers, ook cookies. Maak liever een eigen pagina die alleen gebruikersnaam en groepen toont.

## 7. Testen, documentatie en verdediging

Noteer elke test uit sectie 7 van de opdracht met datum, uitvoerder, identiteit, actie, verwacht en werkelijk resultaat, status, bewijs en issue.

| Controle | Commando of actie | Verwacht |
| --- | --- | --- |
| PRX-02, PRX-03 | `nc -vz MEDIA_IP 8096` vanaf een client | geweigerd of timeout |
| MC-02 | `nc -vz GAME_IP 25575` | gesloten |
| WEB-01 | `curl -I http://join.pixelpeak.test` | 200 zonder login |
| IAM-02, MAP-03 | `curl -I -H "X-authentik-username: akadmin" http://map.pixelpeak.test` | redirect naar login, geen inhoud |
| FAIL-01 | `docker compose stop server` voor Authentik | beschermde routes dicht, join bereikbaar |
| PVE-01 | `qm list`, `free -h`, `df -h` | binnen budget |

**Zones.** Alle VM's delen één laag-2-netwerk. Beschrijf eerlijk dat de zones logisch zijn, en noem per regel in de matrix (minstens 12) waar ze echt wordt afgedwongen. Test Guest vanaf een niet-vertrouwde client.

**HTTP.** Zonder TLS gaan wachtwoorden en cookies onversleuteld over het lokale netwerk. Neem dit op als restrisico, of voeg TLS met een interne CA toe (bonus).

**Afwerking**

- [ ] Incidentrapport met de negen onderdelen uit sectie 6.12
- [ ] Procesdossier, risicoregister en bijdragenota per teamlid
- [ ] Secrets zoeken in de hele Git-geschiedenis, bv. met gitleaks
- [ ] Vermelden welk materiaal en welke hulp (ook deze gids) je hergebruikte
- [ ] Git-tag voor de finale mijlpaal
- [ ] Demo van 8 minuten oefenen: enrollment, Jellyfin, kaart, Minecraft

**Kernantwoord voor de verdediging** (herschrijf in eigen woorden): Tailscale bepaalt of je een node en poort bereikt. Traefik bepaalt welke route naar welke backend gaat. Authentik bepaalt wie je bent en welke webapp je mag gebruiken. De Minecraft-whitelist bepaalt wie mag spelen. Geen van deze lagen vervangt een andere.
