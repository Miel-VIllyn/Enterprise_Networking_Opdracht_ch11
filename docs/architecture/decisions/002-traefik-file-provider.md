# ADR 002 - Traefik met file provider voor externe backends

**Keuze:** routes naar media01 en game01 staan in `dynamic.yml`. De Docker-provider staat ook aan voor de dashboardlabels.

**Reden:** een Docker-netwerk overspant de VM's niet.

**Gevolg:** de Docker-socket is gemount, hoewel de externe routes die niet nodig hebben (R-13).
