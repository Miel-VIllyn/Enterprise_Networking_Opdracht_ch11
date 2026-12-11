| ip | hostname | Service | redirect ip | redirect port |
| --- | --- | --- | --- | --- |
| 10.20.27.211 | jellyfin.pixelpeak.test | jellyfin | 10.20.27.212 | 8096 |
| 10.20.27.211 | maps.pixelpeak.test | Bluemap | 10.20.27.213 | 8100 |
| 10.20.27.211 | auth.pixelpeak.test | Authentik | 10.20.27.212 | 9000 |
| 10.20.27.211 | admin.pixelpeak.test | admin page | 10.20.27.212 | 8080 |
| 10.20.27.211 | join.pixelpeak.test | join page | 10.20.27.212 | 8000 |
| 10.20.27.211 | - | reverse-proxy | 10.20.27.211 | 80 |
