# Reverse proxy (Traefik)

Static: [compose.yml](../../edge01/compose.yml). Dynamic: [dynamic.yml](../../edge01/traefik/dynamic.yml).

| Router | Host | Backend | Middlewares |
| --- | --- | --- | --- |
| jellyfin | jellyfin.pixelpeak.test | 212:8096 | jellyfin-headers |
| bluemap | map.pixelpeak.test | 213:8100 | security-headers, authentik-forward-auth |
| authentik | auth.pixelpeak.test | 212:9000 | security-headers |
| admin | admin.pixelpeak.test | 212:8080 | security-headers, authentik-forward-auth |
| join | join.pixelpeak.test | 212:8000 | security-headers |
| traefik (label) | traefik.localhost | api@internal | geen (R-02) |

`security-headers` zet nosniff, `frameDeny` en een referrer policy. Jellyfin krijgt `SAMEORIGIN` omdat de SSO-callback een verborgen frame gebruikt ([incidentrapport](../operations/incident-report.md)).

## Forward auth instellen

1. Authentik: maak een **Proxy Provider**, modus Forward auth (single application), externe host bv. `http://map.pixelpeak.test`.
2. Maak een applicatie met die provider en voeg group bindings toe.
3. Voeg de applicatie toe aan de embedded outpost.
4. Voeg in Traefik de middleware `authentik-forward-auth` toe aan de router.

## Open punten

- Geen aparte router voor `/outpost.goauthentik.io/` op map en admin met hogere prioriteit (eis 6.5).
- `trustForwardHeader: true` zonder gedocumenteerde reden.
- Geen accesslog (eis 6.5).
- Poort 443 is gepubliceerd zonder entrypoint.

## Troubleshooting

```bash
docker compose logs -f traefik
curl -sI -H "Host: jellyfin.pixelpeak.test" http://10.20.27.211
```

> 📸 **SCREENSHOT S-08:** Traefik als known proxy in Jellyfin (Dashboard → Networking).
