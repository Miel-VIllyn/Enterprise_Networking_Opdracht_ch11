# Applicaties
| name | provider | type | bind group |
| --- | --- | --- | --- |
| jellyfin | Provider for jellyfin | OAuth2/OpenID-provider | `pp-media-viewer``|
| admin portaal | admin portaal | Proxy Provider | pp-it-admins |
| bluemap | bluemap | Proxy Provider | pp-map-viewers |

# Providers
| name | type |
| --- | --- |
| Provider for jellyfin | OAuth2/OpenID-provider |
| admin portaal | Proxy Provider |
| bluemap | Proxy Provider |

# Users
| name | group | TOTP |
| --- | --- | --- |
| akadmin | authentik Admins | no |
| it.admin | pp-it-admins | yes |
| pending.players | pp-pending-players | no |
| media.user | pp-media-users | no |
| map.viewer | pp-map-viewers | no |
| playtester | pp-playtesters | no |

# Groups
| name | superuser |
| --- | --- |
| authentik Admins | yes |
| authentik Read-only | no |
| pp-it-admins | no |
| pp-map.viewers | no |
| pp-media-users | no |
| pp-pending-players | no |
| pp-playtesters | no |
