# Jellyfin SSO via authentik (OIDC over HTTP)

## 1. Overzicht

| Onderdeel | Waarde |
|---|---|
| Jellyfin (publiek) | `http://jellyfin.pixelpeak.test` |
| authentik (publiek) | `http://auth.pixelpeak.test` |
| Traefik | `10.20.27.211:80` (entrypoint `web`) |
| Jellyfin (backend) | `10.20.27.212:8096` |
| authentik (backend) | `10.20.27.212:9000` |
| Providernaam in de Jellyfin-plugin | `pixelpeak` |
| Application slug in authentik | `jellyfin` (controleren) |
| Plugin | SSO Authentication (K0lin-fork) |

> **Beveiliging:** via HTTP gaan wachtwoorden en tokens onversleuteld over het netwerk. Gebruik dit alleen op een vertrouwd netwerk en stel het niet bloot aan het internet.

**Loginverloop:** Jellyfin → authentik → callback op Jellyfin → de callbackpagina laadt `/web/index.html` in een verborgen frame → aangemeld.

## 2. authentik

### 2.1 Groepen
Maak onder **Directory → Groups**:

- `jellyfin-users`: mag aanmelden
- `jellyfin-admins`: krijgt beheerdersrechten (voeg beheerders aan beide groepen toe)

### 2.2 Application en provider
**Applications → Applications → Create with provider** (de naam van de knop verschilt per versie).

| Instelling | Waarde |
|---|---|
| Naam / slug | `jellyfin` |
| Providertype | OAuth2/OpenID |
| Authorization flow | `default-provider-authorization-implicit-consent` |
| Client type | Confidential |
| Redirect URI (Strict) | `http://jellyfin.pixelpeak.test/sso/OID/redirect/pixelpeak` |
| Redirect URI (Strict) | `http://jellyfin.pixelpeak.test/sso/OID/r/pixelpeak` |
| Signing key | `authentik Self-signed Certificate` |
| Encryption key | leeg |
| Scopes | `openid`, `profile`, `email` |

Toont jouw versie **Grant types**, schakel dan Authorization Code in. Noteer de Client ID en Client Secret. **Bewaar het secret in een wachtwoordkluis, niet in dit document.**

## 3. Jellyfin

### 3.1 Plugin installeren
1. **Dashboard → Plugins → Repositories**, voeg toe:
   ```
   https://raw.githubusercontent.com/K0lin/jellyfin-plugin-sso/manifest-release/manifest.json
   ```
2. Installeer **SSO Authentication** uit de catalogus.
3. Herstart Jellyfin.

Versies: Jellyfin 10.8 t/m 10.11 gebruikt plugin 5.0.x. Plugin 5.1 en hoger vereist Jellyfin 12; SSO werkt dan alleen in de webinterface of in clients met Quick Connect.

### 3.2 Plugin configureren

| Veld | Waarde |
|---|---|
| Provider Name | `pixelpeak` |
| OpenID Endpoint | `http://auth.pixelpeak.test/application/o/jellyfin/` |
| Client ID / Secret | uit authentik |
| Enabled | aan |
| Disable OpenID HTTPS Discovery | aan |
| Enable Authorization by Plugin | aan |
| Enable All Folders | aan (of kies bibliotheken) |
| Roles | `jellyfin-users` |
| Admin Roles | `jellyfin-admins` |
| Role Claim | `groups` |
| Scheme Override / Port Override | leeg |

Sla op en herstart Jellyfin.

> Houd een **lokaal beheerdersaccount met wachtwoord** achter de hand, met een andere gebruikersnaam dan je authentik-gebruikers.

### 3.3 Loginknop
**Dashboard → General → Branding → Login disclaimer** (in sommige versies direct onder **Branding**):

```html
<form action="http://jellyfin.pixelpeak.test/sso/OID/start/pixelpeak">
  <button class="raised block emby-button button-submit">Sign in with authentik</button>
</form>
```

## 4. Traefik (dynamic file)

Jellyfin heeft een eigen headers-middleware nodig. `frameDeny: true` stuurt `X-Frame-Options: DENY`, waardoor het verborgen frame van de SSO-plugin geblokkeerd wordt.

Alleen de relevante delen:

```yaml
http:
  routers:
    jellyfin:
      rule: "Host(`jellyfin.pixelpeak.test`)"
      entryPoints:
        - web
      service: jellyfin
      middlewares:
        - jellyfin-headers

  services:
    jellyfin:
      loadBalancer:
        servers:
          - url: "http://10.20.27.212:8096"

  middlewares:
    jellyfin-headers:
      headers:
        contentTypeNosniff: true
        customFrameOptionsValue: "SAMEORIGIN"
        referrerPolicy: "strict-origin-when-cross-origin"
```

De andere services blijven `security-headers` met `frameDeny: true` gebruiken.

## 5. Testen

- [ ] Header klopt:
  ```bash
  curl -sI http://jellyfin.pixelpeak.test/web/index.html | grep -i x-frame-options
  ```
  Verwacht: `X-Frame-Options: SAMEORIGIN`
- [ ] Discovery-document is bereikbaar vanaf de Jellyfin-server of -container:
  ```bash
  curl -s http://auth.pixelpeak.test/application/o/jellyfin/.well-known/openid-configuration
  ```
- [ ] Aanmelden via de knop werkt in een nieuw privévenster
- [ ] Lid van `jellyfin-admins` ziet het beheerdersdashboard
- [ ] Gewone gebruiker ziet het beheerdersdashboard niet
- [ ] Gebruiker zonder `jellyfin-users` (en zonder adminrol) wordt geweigerd

## 6. Problemen oplossen

### Blijft hangen op "Logging in..." (opgetreden bij deze installatie)

| | |
|---|---|
| Symptoom | `index.html` heeft status `(blocked:other)` in het Network-tabblad |
| Oorzaak | `frameDeny: true` op de Jellyfin-router |
| Oplossing | Eigen middleware met `SAMEORIGIN` (zie sectie 4) |
| Daarna nog steeds geblokkeerd | De browsercache bevatte nog het oude antwoord. Doe een harde refresh (Ctrl+Shift+R) op `/web/index.html` of wis de cache van de site |

### Andere mogelijke problemen

| Probleem | Controleren |
|---|---|
| Fout over redirect URI | URI in authentik moet exact overeenkomen met het adres in de browser |
| Fout bij discovery | Kan Jellyfin `auth.pixelpeak.test` resolven en bereiken? |
| Toegang geweigerd | Zit de gebruiker in `jellyfin-users`? |
| Fout over pushed authorization (PAR) | Zet **Disable Pushed Authorization** aan |
| `A user with the name ... already exists` | Bestaand account met dezelfde naam; test met een unieke gebruikersnaam |
| Hangt alleen in de mobiele app | Bekend probleem in de Android-app; gebruik de browser |

## 7. Bronnen

- https://github.com/K0lin/jellyfin-plugin-sso
- https://github.com/K0lin/jellyfin-plugin-sso/wiki/Provider-authentik
- https://github.com/K0lin/jellyfin-plugin-sso/wiki/Troubleshooting
- https://github.com/K0lin/jellyfin-plugin-sso/issues/79
