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
 2   routers:
 3     jellyfin:
 4       rule: "Host(`jellyfin.pixelpeak.test`)"
 5       entryPoints:
 6         - web
 7       service: jellyfin
 8       middlewares:
 9         - security-headers
10
11     bluemap:
12       rule: "Host(`map.pixelpeak.test`)"
13       entryPoints:
14         - web
15       service: bluemap
16       middlewares:
17         - security-headers
18         - authentik-forward-auth
19
20     authentik:
21       rule: "Host(`auth.pixelpeak.test`)"
22       entryPoints:
23         - web
24       service: authentik
25       middlewares:
26         - security-headers
27
28     admin:
29       rule: "Host(`admin.pixelpeak.test`)"
30       entryPoints:
31         - web
32       service: admin
33       middlewares:
34         - security-headers
35         - authentik-forward-auth
36
37   services:
38     jellyfin:
39       loadBalancer:
40         servers:
41           - url: "http://10.20.27.212:8096"
42     bluemap:
43       loadBalancer:
44         servers:
45           - url: "http://10.20.27.213:8100"
46     authentik:
47       loadBalancer:
48         servers:
49           - url: "http://10.20.27.212:9000"
50     admin:
51       loadBalancer:
52         servers:
53           - url: "http://10.20.27.212:8080"
54
55   middlewares:
56     security-headers:
57       headers:
58         contentTypeNosniff: true
59         frameDeny: true
60         referrerPolicy: "strict-origin-when-cross-origin"
61
62     authentik-forward-auth:
63       forwardAuth:
64         address: "http://10.20.27.212:9000/outpost.goauthentik.io/auth/traefik"
65         trustForwardHeader: true
66         maxResponseBodySize: 4194304
67         authResponseHeaders:
68           - X-authentik-username
69           - X-authentik-groups
70           - X-authentik-entitlements
71           - X-authentik-email
72           - X-authentik-name
73           - X-authentik-uid
74           - X-authentik-jwt
75           - X-authentik-meta-jwks
76           - X-authentik-meta-outpost
77           - X-authentik-meta-provider
78           - X-authentik-meta-app
79           - X-authentik-meta-version
80           # Add the 'authorization' header to authResponseHeaders if you need proxy providers which
81           # send a custom HTTP-Basic Authentication header based on values from authentik
82           # - authorization
```




