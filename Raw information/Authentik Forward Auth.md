# Authentik

## Provider

In authentik maak een nieuwe provider aan onder `directory >> Provider`.

Kies voor een `Proxy Provider` en geef deze een naam.

Bij de proxy kies voor de optie `Forward Auth` en vul het addres van de host in waarnaar er moet herleid worden na de authenticatie bv.`http://map.pixelpeak.test`.



## Applicatie

Maak nu een nieuwe Applicatie aan met een bestaande provider, geef het een naam en voeg de zonet aangemaakte provider eraan toe.

Druk op `Create`

Open de applicatie en ga naar het menu `Policy / Group / User Bindings`

Voeg de nodige groepen aan deze applicatie toe.



## Outpost

Vervolgens ga naar `Applications/Outposts` en open de standaard Outpost van authentic.

Druk op bewerken en onder applicaties voeg je de aangemaakte applicatie toe die via forward auth werkt.

# Traefik

Aan de kant van traefik moet er een nieuwe middleware worden toegevoegd.

Klik op de provider die net werd aangemaakt in authentik en scrol naar onder tot je het onderdeel **setup** ziet staan. Selecteer `Traefik (Standalone)` en kopiëer de authentik middleware onder `middlewares`. Plak deze middleware in de `dynamic.yml` van traefik.

> Let op! vervang de `outpost.company:9000` door het adres van de authentik provider.

Voeg nu de middleware toe aan de Hosts die volgens deze authenticatie moeten werken. Dan ziet de configuratie er iets uit zoals dit:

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

    bluemap:
      rule: "Host(`map.pixelpeak.test`)"
      entryPoints:
        - web
      service: bluemap
      middlewares:
        - security-headers
        - authentik-forward-auth

    authentik:
      rule: "Host(`auth.pixelpeak.test`)"
      entryPoints:
        - web
      service: authentik
      middlewares:
        - security-headers

    admin:
      rule: "Host(`admin.pixelpeak.test`)"
      entryPoints:
        - web
      service: admin
      middlewares:
        - security-headers
        - authentik-forward-auth

    join:
      rule: "Host(`join.pixelpeak.test`)"
      entryPoints:
        - web
      service: join
      middlewares:
        - security-headers

  services:
    jellyfin:
      loadBalancer:
        servers:
          - url: "http://10.20.27.212:8096"
    bluemap:
      loadBalancer:
        servers:
          - url: "http://10.20.27.213:8100"
    authentik:
      loadBalancer:
        servers:
          - url: "http://10.20.27.212:9000"
    admin:
      loadBalancer:
        servers:
          - url: "http://10.20.27.212:8080"
    join:
      loadBalancer:
        servers:
          - url: "http://10.20.27.212:8000"

  middlewares:
    security-headers:
      headers:
        contentTypeNosniff: true
        frameDeny: true
        referrerPolicy: "strict-origin-when-cross-origin"

    authentik-forward-auth:
      forwardAuth:
        address: "http://10.20.27.212:9000/outpost.goauthentik.io/auth/traefik"
        trustForwardHeader: true
        maxResponseBodySize: 4194304
        authResponseHeaders:
          - X-authentik-username
          - X-authentik-groups
          - X-authentik-entitlements
          - X-authentik-email
          - X-authentik-name
          - X-authentik-uid
          - X-authentik-jwt
          - X-authentik-meta-jwks
          - X-authentik-meta-outpost
          - X-authentik-meta-provider
          - X-authentik-meta-app
          - X-authentik-meta-version
          # Add the 'authorization' header to authResponseHeaders if you need proxy providers which
          # send a custom HTTP-Basic Authentication header based on values from authentik
          # - authorization
    jellyfin-headers:
      headers:
        contentTypeNosniff: true
        customFrameOptionsValue: "SAMEORIGIN"
        referrerPolicy: "strict-origin-when-cross-origin"
```




