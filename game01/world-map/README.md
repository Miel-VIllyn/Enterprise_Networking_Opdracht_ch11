# Wereldkaart (BlueMap)

BlueMap draait in de Minecraft-container en is gebonden op `10.20.27.213:8100`. Publicatie via `map.pixelpeak.test` met forward auth.

Om binnen het resource budget te kunnen blijven werden volgende instellingen ingesteld:
```
enable-perspective-view: false
enable-flat-view: true
enable-free-flight-view: false
```
Deze instellingen zijn te vinden in `./plugins/BlueMap/maps/world.conf`, `./plugins/BlueMap/maps/world_the_end.conf` en `./plugins/BlueMap/maps/world_the_nether.conf`

En in de webapp.conf:
```
default-to-flat-view: true
```
