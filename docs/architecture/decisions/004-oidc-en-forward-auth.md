# ADR 004 - OIDC voor Jellyfin, forward auth voor admin en kaart

**Keuze:** Jellyfin gebruikt OpenID Connect via een plugin; adminapp en kaart gebruiken proxy providers.

**Reden:** Jellyfin beheert eigen gebruikers en sessies. Kaart en adminpagina hoeven geen eigen login te bouwen.
