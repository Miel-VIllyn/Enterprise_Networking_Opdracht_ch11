#!/usr/bin/env bash
# Alleen-lezen controle. Draai vanaf een gewone labclient (niet edge01).
MEDIA=10.20.27.212; GAME=10.20.27.213; EDGE=10.20.27.211
date
echo "--- Moet gesloten zijn"
for t in $MEDIA:8000 $MEDIA:8080 $MEDIA:8096 $MEDIA:9000 $MEDIA:9443 $MEDIA:5432 $GAME:8100 $GAME:25575; do
  if timeout 5 bash -c "</dev/tcp/${t%:*}/${t#*:}" 2>/dev/null; then echo "FAIL open   $t"; else echo "OK   dicht  $t"; fi
done
echo "--- Routes"
for h in join auth jellyfin map admin; do
  echo "$h: $(curl -s -o /dev/null -m 10 -w '%{http_code}' -H "Host: $h.pixelpeak.test" http://$EDGE/)"
done
echo "--- Headerspoof (verwacht redirect of 401)"
for h in map admin; do
  echo "$h: $(curl -s -o /dev/null -m 10 -w '%{http_code}' -H "Host: $h.pixelpeak.test" -H 'X-authentik-username: akadmin' http://$EDGE/)"
done
echo "--- Dashboard (verwacht 404)"
curl -s -o /dev/null -m 10 -w '%{http_code}\n' -H 'Host: traefik.localhost' http://$EDGE/dashboard/
