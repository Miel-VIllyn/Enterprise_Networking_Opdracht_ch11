compose.yml
```yaml
services:
  jellyfin:
    image: jellyfin/jellyfin@sha256:fea863d0cd9ec445985d9c75fc6ed64e38a1d2766cf0c250a33d553f4fc1b771  # Jellyfin 12.4.0
    container_name: jellyfin
    # Optional - specify the uid and gid you would like Jellyfin to use instead of root
    env_file:
      - .env
    user: ${UID}:${GID}
    ports:
      - ${IP}:8096:8096/tcp
      - ${IP}:7359:7359/udp
    volumes:
      - ./config:/config
      - ./cache:/cache
      - type: bind
        source: ./media
        target: /media
      - type: bind
        source: ./media2
        target: /media2
        read_only: true
      # Optional - extra fonts to be used during transcoding with subtitle burn-in
      - type: bind
        source: ./fonts
        target: /usr/local/share/fonts/custom
        read_only: true
    restart: 'unless-stopped'
    # Optional - alternative address used for autodiscovery
    environment:
      - JELLYFIN_PublishedServerUrl=http://example.com
    # Optional - may be necessary for docker healthcheck to pass if running in host network mode
    extra_hosts:
      - 'host.docker.internal:host-gateway'
      - "auth.pixelpeak.test:10.20.27.211"
      - "jellyfin.pixelpeak.test:10.20.27.211"
```

.env (sanitized)
```
IP=10.20.27.212
UID=
GID=
```
