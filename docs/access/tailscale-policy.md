# Tailscale

- Drie eigen nodes: edge01 (`tag:edge`), media01 (`tag:media`), game01 (`tag:game`).
- Geen subnetroutes, geen exit node.
- Eén gebruikersgroep voor Minecraft.

## Policy

> ⚠️ Dit is het **voorbeeld uit de setup guide**, geen export van onze tailnet. Vervang het door de echte policy (zonder e-mailadressen).

```json
{
  "groups": { "group:pp-minecraft": ["PLAYTESTER_LOGIN"] },
  "tagOwners": {
    "tag:edge": ["autogroup:admin"],
    "tag:media": ["autogroup:admin"],
    "tag:game": ["autogroup:admin"]
  },
  "acls": [
    { "action": "accept", "src": ["autogroup:member"], "proto": "tcp", "dst": ["tag:edge:53,80,443"] },
    { "action": "accept", "src": ["autogroup:member"], "proto": "udp", "dst": ["tag:edge:53"] },
    { "action": "accept", "src": ["group:pp-minecraft"], "proto": "tcp", "dst": ["tag:game:25565"] }
  ]
}
```

> 📸 **SCREENSHOT S-06:** Machines-pagina met de drie nodes en tags.
>
> 📸 **SCREENSHOT S-07:** Access controls (geredigeerd).

## Split DNS (nog aan te tonen)

Gepland: domein `pixelpeak.test` met de DNS op edge01 als nameserver, zie [edge01/dns](../../edge01/dns/README.md). Test DNS-01 is nog niet uitgevoerd.

## Padanalyse (nog uit te voeren)

`tailscale status` en `tailscale ping game01`

| Van | Naar | Pad (direct, peer relay, DERP) | Latency |
| --- | --- | --- | --- |
| testclient | edge01 | | |
| testclient | game01 | | |

## Zichtbaarheid

| Partij | Web via Tailscale | Web lokaal via HTTP | Minecraft via Tailscale |
| --- | --- | --- | --- |
| Lokaal netwerk | versleuteld verkeer, adressen, volume | alles leesbaar, ook wachtwoorden | versleuteld verkeer, adressen, volume |
| ISP | endpoints en volume | n.v.t. | endpoints en volume |
| Tailscale-coördinatie | nodes, publieke sleutels, policy; geen inhoud | niets | geen inhoud |
| DERP/peer relay | versleutelde pakketten, metadata | niets | versleutelde pakketten, metadata |
| Bestemmingsdienst | volledige aanvraag | volledige aanvraag | spelersaccount en spelverkeer |

## Beheer en opruimen

Beheerder: _in te vullen_. Reservebeheerder: _in te vullen_.

Na de opdracht: VM-nodes en testdevices verwijderen, `group:pp-minecraft` leegmaken, auth keys intrekken, testgebruikers uit de tailnet halen.
