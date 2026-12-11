# Identity en toegang

| Applicatie | Provider | Type | Group binding |
| --- | --- | --- | --- |
| jellyfin | Provider for jellyfin | OAuth2/OpenID | pp-media-users (te controleren) |
| admin portaal | admin portaal | Proxy | pp-it-admins |
| bluemap | bluemap | Proxy | pp-map-viewers |

| Account | Groep | TOTP | Jellyfin | Kaart | Admin |
| --- | --- | :---: | :---: | :---: | :---: |
| akadmin | authentik Admins | nee | - | - | - |
| it.admin | pp-it-admins | ja | nee | nee | ja |
| pending.players | pp-pending-players | nee | nee | nee | nee |
| media.user | pp-media-users | nee | ja | nee | nee |
| map.viewer | pp-map-viewers | nee | nee | ja | nee |
| playtester | pp-playtesters | nee | nee | nee | nee |

De toegangskolommen zijn de verwachte rechten. Minecraft hangt niet van Authentik af: extern de Tailscale-groep, altijd de whitelist.

## Te controleren inconsistenties

- Jellyfin-binding genoteerd als `pp-media-viewer`, de groep heet `pp-media-users`.
- De groepenlijst noemt `pp-map.viewers`, binding en gebruiker `pp-map-viewers`.
- De pluginhandleiding gebruikt rollen `jellyfin-users` en `jellyfin-admins`; die staan niet in de groepenlijst.

## Jellyfin OIDC

| Instelling | Waarde |
| --- | --- |
| Slug | jellyfin |
| Client type | Confidential |
| Redirect URI (strict) | `http://jellyfin.pixelpeak.test/sso/OID/redirect/pixelpeak` |
| Redirect URI (strict) | `http://jellyfin.pixelpeak.test/sso/OID/r/pixelpeak` |
| Scopes | openid, profile, email |
| Role claim | groups |
| Disable OpenID HTTPS Discovery | aan |
| Plugin-repository | `https://raw.githubusercontent.com/K0lin/jellyfin-plugin-sso/manifest-release/manifest.json` |

Loginknop (Branding → Login disclaimer):

```html
<form action="http://jellyfin.pixelpeak.test/sso/OID/start/pixelpeak">
  <button class="raised block emby-button button-submit">Sign in with authentik</button>
</form>
```

Break-glass: lokaal Jellyfin-beheerdersaccount met een andere naam dan de Authentik-gebruikers; wachtwoord in een kluis.

> 📸 **SCREENSHOT S-09:** group bindings van elke applicatie.
>
> 📸 **SCREENSHOT S-10:** embedded outpost met bluemap en admin portaal.
>
> 📸 **SCREENSHOT S-11:** TOTP-prompt (zonder code, seed of QR).
