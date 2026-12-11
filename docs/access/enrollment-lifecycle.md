# Enrollment en lifecycle

```text
uitgenodigd -> pending -> goedgekeurde groep(en) -> gedeactiveerd
```

## Enrollmentflow (controleren tegen de echte flow)

| Stap | Stage | Instelling |
| --- | --- | --- |
| 1 | Invitation | Continue flow without invitation: uit |
| 2 | Prompt | gebruikersnaam, naam, e-mail, wachtwoord |
| 3 | User Write | nieuwe gebruiker, groep pp-pending-players |
| 4 | User Login | |

Uitnodigingen zijn eenmalig en tijdsgebonden. Tokens komen nooit op de join-pagina, in Git of in screenshots.

## Overgangen

| Overgang | Wie | Acties | Verwacht audit-event | Voor → na |
| --- | --- | --- | --- | --- |
| uitgenodigd | IT | uitnodiging maken | model created | geen account → geldige link |
| naar pending | kandidaat | registreren | user write, invitation used | account zonder dienstrechten |
| naar goedgekeurd | IT | nodige groep; apart Tailscale-groep en whitelist | model updated | alleen die diensten |
| naar gedeactiveerd | IT | account uit, sessies weg, groepen weg, Tailscale-groep, whitelist, kick | model updated | geen toegang |

## Sessieonderzoek bij offboarding (in te vullen)

| Situatie | Resultaat |
| --- | --- |
| Nieuwe Authentik-login na deactivatie | |
| Bestaande sessie op kaart/admin | |
| Bestaande Jellyfin-sessie | |
| Verbonden Minecraft-speler | |

> 📸 **SCREENSHOT S-12:** audit events van uitnodiging, registratie, goedkeuring en deactivatie.
