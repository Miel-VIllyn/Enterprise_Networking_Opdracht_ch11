```yaml
services:
  jellyfin:
    image: jellyfin/jellyfin:10.11.0
    container_name: jellyfin
    # Optional - specify the uid and gid you would like Jellyfin to use instead of root
    env_file:
      - .env
    user: ${UID}:${GID}
    ports:
      - ${TRAEFIK_IP}:8096:8096/tcp
      - ${TRAEFIK_IP}:7359:7359/udp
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
```
