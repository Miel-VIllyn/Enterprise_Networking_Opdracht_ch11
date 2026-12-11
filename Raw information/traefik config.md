compose.yml
```yaml
services:
  traefik:
    image: traefik:v3
    container_name: traefik
    restart: unless-stopped

    command:
      # Docker provider
      - "--providers.docker=true"
      - "--providers.docker.exposedbydefault=false"
      - "--providers.docker.network=proxy"

      # File provider
      - "--providers.file.directory=/etc/traefik"
      - "--providers.file.watch=true"

      # HTTP entrypoint
      - "--entrypoints.web.address=:80"

      # Dashboard
      - "--api.dashboard=true"

      # Logging
      - "--log.level=INFO"

    ports:
      - "0.0.0.0:80:80"
      - "0.0.0.0:443:443"

    volumes:
      - "/var/run/docker.sock:/var/run/docker.sock:ro"
      - ./traefik/dynamic.yml:/etc/traefik/dynamic.yml:ro

    networks:
      - proxy

    labels:
      - "traefik.enable=true"

      # Dashboard routing
      - "traefik.http.routers.traefik.rule=Host(`traefik.localhost`)"
      - "traefik.http.routers.traefik.entrypoints=web"
      - "traefik.http.routers.traefik.service=api@internal"

networks:
  proxy:
    name: proxy
    external: false
```

dynamic file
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
