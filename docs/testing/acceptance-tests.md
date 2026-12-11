# Acceptatietests

Volledige testronde: **09/12/2026**. Uitvoerder: Miel Villyn.

**Statussen:** PASS = resultaat zoals verwacht (ook als "geweigerd" verwacht was). FAIL = wijkt af. BLOCKED = test kon niet uitgevoerd worden.

In de oorspronkelijke notities stond BLOCKED bij geslaagde weigeringen; dat is hier PASS. **PASS\*** betekent: resultaat genoteerd, maar het bewijs dekt de test nog niet volledig. Herhaal die en zet PASS of FAIL vóór indiening.

| ID | Identiteit / preconditie | Actie | Verwacht | Werkelijk | Status | Bewijs | Opmerking / issue |
| --- | --- | --- | --- | --- | --- | --- | --- |
| PVE-01 | admin | Proxmox-resources controleren | binnen budget | binnen budget | PASS* | observatie, S-02 | cijfers toevoegen |
| SEC-01 | client zonder rechten, firewall aan | curl naar VM-poort | timeout | timeout | PASS* | `curl -I --max-time 10 10.20.27.213:8100` → (28), S-16 | firewall stond eerst af; ook SSH en 8006 testen |
| SEC-02 | gebruikers per rol | bindings nagaan, beheer proberen | geweigerd | geweigerd | PASS* | S-17 | |
| MGT-01 | admin met SSH-sleutel | `ssh -i SLEUTEL edge01@10.20.27.211` | verbinding | verbinding | PASS | S-18 | |
| VPN-01 | tailnetgebruiker | `curl -I -H "Host: jellyfin.pixelpeak.test" 100.106.198.115` | Traefik antwoordt, login vereist | HTTP/1.1 302 Found | PASS* | curl, S-19 | Traefik luisterde eerst niet op het Tailscale-adres; Authentik-login tonen |
| VPN-02 | playtester in Tailscale-groep | game01:25565 via Tailscale | verbinding | verbinding | PASS | S-20 | |
| VPN-03 | media-gebruiker, niet in groep | Minecraft verbinden | niet bereikbaar | niet bereikbaar | PASS* | S-21 | netwerk los van whitelist testen met `nc -vz GAME_TS_IP 25565` |
| VPN-04 | playtester | proxy, Jellyfin, SSH | proxy ja; rest nee | niet uitgevoerd | BLOCKED | | nog uitvoeren |
| DNS-01 | tailnetclient | jellyfin, map, mc opvragen | juiste adressen | niet uitgevoerd | BLOCKED | | Split DNS nog aantonen |
| PRX-01 | iedereen | alle hostnames openen | juiste backend | juiste backend | PASS* | `curl -I join.pixelpeak.test` → 200, S-22 | bewijs voor alle vijf routes; config- en headerproblemen opgelost |
| PRX-02 | eindgebruiker | `curl -I 10.20.27.212:8096` | timeout | timeout | PASS | (28) na 133469 ms | |
| PRX-03 | eindgebruiker | database, 8000, 8100, dashboard | niet bereikbaar | gecontroleerd met `docker ps -a` | PASS* | `docker ps -a` | onvoldoende; van buitenaf testen, ook `Host: traefik.localhost` (R-02) |
| WEB-01 | zonder login | `curl -I join.pixelpeak.test` | 200 | 200 OK | PASS* | curl | ook via Tailscale |
| WEB-02 | eindgebruiker | directe aanvraag naar backend | timeout | timeout op 8080 | PASS* | `curl -I 10.20.27.212:8080` → timeout | **verkeerde poort**: join draait op 8000 |
| JEL-01 | media-gebruiker | OIDC-login en afspelen | login en afspelen | login geslaagd | PASS* | S-23 | afspelen aantonen |
| JEL-02 | playtester | OIDC-login | geweigerd | geweigerd | PASS* | S-24 | |
| IAM-01 | it.admin en andere gebruiker | adminapp openen | TOTP; anderen geweigerd | TOTP-prompt | PASS* | S-11 | weigering tonen |
| IAM-02 | anoniem | `curl -I -H "X-authentik-username: akadmin" http://admin.pixelpeak.test` | redirect naar login | login gevraagd | PASS* | S-25 | uitvoer toevoegen |
| IAM-03 | geldige uitnodiging | registreren | account in pp-pending-players | zoals verwacht | PASS | S-26 | |
| IAM-04 | gebruikte uitnodiging | link hergebruiken | geweigerd | geweigerd | PASS* | S-27 | eerst nog geldig, na flowaanpassing opgelost; ook verlopen en verzonnen token |
| IAM-05 | nieuw account | groepen en toegang | geen dienstrechten | alleen pp-pending-players | PASS* | S-26 | elke dienst proberen |
| IAM-06 | testmedewerker | goedkeuren en offboarden | alleen bedoelde rechten | rechten vervallen | PASS* | S-12 | Tailscale-groep, whitelist, sessies aantonen |
| MAP-01 | map.viewer | map.pixelpeak.test | kaart zichtbaar | zichtbaar | PASS | S-28 | |
| MAP-02 | gebruiker zonder groep | map.pixelpeak.test | geweigerd | geweigerd | PASS* | S-29 | |
| MAP-03 | eindgebruiker | `curl -I 10.20.27.213:8100` | timeout | timeout | PASS* | (28) na 134105 ms | headerspoof op map toevoegen |
| FAIL-01 | Authentik gestopt | join, map, admin, Jellyfin | beschermd dicht, join bereikbaar | join 200, map 500 | PASS* | curl, S-30 | admin en nieuwe/bestaande Jellyfin-sessie testen |
| MC-01 | gewhiteliste playtester | joinen | verbonden | verbonden | PASS | S-20 | |
| MC-02 | externe niet-playtester | 25565 via Tailscale en 25575 | geweigerd | 25565 timeout | PASS* | S-31 | 25575 testen; RCON staat nog aan (R-03) |

## Screenshots

Bewaar in [evidence/](evidence/) als `S-xx.png`. Redigeer tokens, codes, uitnodigingslinks, spelersnamen en publieke IP-adressen. S-01 tot S-15 staan beschreven in de documenten.

| Nr. | Inhoud |
| --- | --- |
| S-16 | Guest-client geweigerd op SSH, 8006 en backends |
| S-17 | gewone gebruiker geweigerd op beheer |
| S-18 | SSH-login met sleutel |
| S-19 | Jellyfin via Tailscale met Authentik-login |
| S-20 | playtester verbonden met Minecraft |
| S-21 | media-gebruiker kan niet verbinden |
| S-22 | alle webroutes, incl. join-pagina |
| S-23 | Jellyfin aangemeld, video speelt |
| S-24 | playtester geweigerd bij Jellyfin |
| S-25 | headerspoofingtest |
| S-26 | nieuw account met alleen pp-pending-players |
| S-27 | hergebruikte uitnodiging geweigerd |
| S-28 | kaart voor map.viewer |
| S-29 | kaart geweigerd |
| S-30 | gedrag met Authentik gestopt |
| S-31 | MC-02 timeout en gesloten 25575 |
