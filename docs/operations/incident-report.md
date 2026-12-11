# Incidentrapport - Jellyfin OIDC blijft hangen op "Logging in..."

Keten: DNS → edge01 → Traefik → OIDC → Authentik → Jellyfin

## 1. Symptoom en impact
Na aanmelden bij Authentik bleef Jellyfin op "Logging in..." staan; SSO-login was onmogelijk.

## 2. Verwachte werking
Authentik stuurt terug naar de callback, die `/web/index.html` in een verborgen frame laadt, waarna de gebruiker aangemeld is.

## 3. Hypothesen
> Zet deze in de volgorde waarin je ze echt onderzocht.
1. Redirect URI komt niet overeen.
2. Jellyfin kan `auth.pixelpeak.test` niet oplossen of bereiken.
3. De gebruiker mist de juiste rol.
4. De browser blokkeert een onderdeel van de callback.

## 4. Commando's, logs en events
```bash
curl -sI http://jellyfin.pixelpeak.test/web/index.html | grep -i x-frame-options
curl -s http://auth.pixelpeak.test/application/o/jellyfin/.well-known/openid-configuration
```
In het Network-tabblad had `index.html` de status `(blocked:other)`.

## 5. Root cause
`frameDeny: true` stuurde `X-Frame-Options: DENY`, waardoor het verborgen frame geblokkeerd werd.

## 6. Oplossing
Eigen middleware `jellyfin-headers` met `customFrameOptionsValue: "SAMEORIGIN"`, daarna een harde refresh omdat de browser het oude antwoord in cache had.

## 7. Postchecks
- Header toont `X-Frame-Options: SAMEORIGIN`.
- Login in een nieuw privévenster slaagt.
- Andere routes houden `frameDeny: true`.

> 📸 **SCREENSHOT S-14:** de blokkering (indien te reproduceren) en de header na de fix.

## 8. Preventieve maatregel
Headers per applicatie testen voor ze centraal worden toegepast.

## 9. Preventieve opvolging
Na elke wijziging van middleware of Jellyfin-versie de headercontrole en SSO-login herhalen.

---

# Tweede probleem - Debian-updates falen op een ongeldige cdrom-repository

| Onderdeel | Beschrijving |
| --- | --- |
| Symptoom | `apt update` faalde op een ongeldige (cd-rom-)repository |
| Waarschijnlijke oorzaak | de installatie-ISO stond nog als apt-bron |
| Oplossing | _bevestig: `deb cdrom:`-regel uitgecommentarieerd in `/etc/apt/sources.list`_ |
| Postcheck | `sudo apt update` zonder fouten |
| Preventie | apt-bronnen controleren in de VM-baseline |

> 📸 **SCREENSHOT S-15:** foutmelding en geslaagde `apt update`.
