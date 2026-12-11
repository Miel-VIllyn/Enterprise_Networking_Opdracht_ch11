# Architectuuroverzicht

```mermaid
flowchart LR
  L[Lokale client] -->|HTTP 80| T
  R[Tailnetgebruiker] -->|Tailscale, HTTP 80| T
  subgraph edge01 [edge01 10.20.27.211]
    T[Traefik]
  end
  subgraph media01 [media01 10.20.27.212]
    J[Jellyfin 8096]
    A[Authentik 9000]
    AD[Adminapp 8080]
    JP[Join-pagina 8000]
    DB[(PostgreSQL)]
  end
  subgraph game01 [game01 10.20.27.213]
    MAP[BlueMap 8100]
    MC[Minecraft 25565]
  end
  T --> J
  T --> A
  T --> AD
  T --> JP
  T --> MAP
  T -.forward auth.-> A
  J -.OIDC via Traefik.-> T
  A --> DB
  L -->|TCP 25565| MC
  P[Playtester via Tailscale] -->|TCP 25565| MC
```

## Toegangspatronen

| Patroon | Keten |
| --- | --- |
| Jellyfin | client → Traefik → Jellyfin → OIDC authorization code flow → Authentik |
| Adminapp | client → Traefik → forward auth (groep + TOTP) → adminapp |
| Wereldkaart | client → Traefik → forward auth (groep) → BlueMap op game01 |
| Uitnodigingspagina | client → Traefik → nginx op media01 |
| Minecraft | client → game01:25565 (lokaal of Tailscale) → whitelist |

## Trust boundaries

- `edge01` is het enige normale toegangspunt voor webdiensten. Het is geen gateway of NAT-router voor de andere VM's.
- De drie VM's delen één laag-2-netwerk (`vmbr0`, `10.20.0.0/16`). De zones zijn dus logisch, niet fysiek.
- Backendisolatie gebeurt met de Proxmox-firewall ([ADR 003](decisions/003-proxmox-firewall.md)).
