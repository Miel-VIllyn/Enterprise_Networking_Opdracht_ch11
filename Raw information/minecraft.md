# Server Installeren via docker

docker command
```yaml
services:
  minecraft:
    image: itzg/minecraft-server:java25
    container_name: minecraft-paper
    hostname: minecraft

    restart: unless-stopped

    # Bluemap alleen bereikbaar via het LAN-adres van game01.
    ports:
      - "${GaME01_IP}:25565:25565/tcp"
      - "${GAME01_LAN_IP}:8100:8100/tcp"

    environment:
      # Expliciete EULA-aanvaarding
      EULA: "TRUE"

      # Serverimplementatie en vaste Minecraft-versie
      TYPE: "PAPER"
      VERSION: "26.2"
      PAPER_CHANNEL: "default"

      # Geheugen
      MEMORY: "2G"

      # Serverbeveiliging
      ONLINE_MODE: "TRUE"
      ENABLE_WHITELIST: "TRUE"
      MAX_PLAYERS: "5"
      ENABLE_RCON: "True"
      ENABLE_QUERY: "FALSE"

      # Beperkte serverbelasting
      VIEW_DISTANCE: "6"
      SIMULATION_DISTANCE: "4"

      # Basisinstellingen
      MODE: "survival"
      DIFFICULTY: "easy"
      PVP: "FALSE"
      MOTD: "Minecraft Lab - game01"

      # Java-optimalisatie
      USE_AIKAR_FLAGS: "TRUE"

      WHITELIST: "danktempest69"

    volumes:
      # Persistente wereld, configuratie en plugins
      - ./data:/data

    # Harde containerlimiet
    deploy:
      resources:
        limits:
          memory: 2560M

    # Geen onnodige capabilities
    security_opt:
      - no-new-privileges:true

    stdin_open: true
    tty: true
```

environment file
```env
# LAN-adres van game01
GaME01_IP=0.0.0.0
GAME01_LAN_IP=10.20.27.213
```

De server is beschikbaar op alle adressen maar 

# personen whitelisten
```sh
docker compose exec mc rcon-cli whitelist add [PlayerName]
```

# personen unwhitelisten
```sh
docker compose exec mc rcon-cli whitelist remove [PlayerName]
```

# commando's uitvoeren rechtstreeks op de server

```sh
docker compose exec mc rcon-cli [COMMAND]
```
