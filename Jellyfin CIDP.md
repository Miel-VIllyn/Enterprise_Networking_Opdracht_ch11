# Jellyfin LDAP Authentication with Authentik

## 1. Overview

This guide describes how to configure Jellyfin to authenticate users against Authentik using LDAP.

### Architecture

- **Jellyfin:** Media server and LDAP client.
- **Authentik:** Central identity provider and user directory.
- **Authentik LDAP Outpost:** Exposes the Authentik directory over LDAP/LDAPS.
- **Docker:** Provides network connectivity between Jellyfin and the LDAP Outpost.

### Authentication flow

1. A user enters their credentials in Jellyfin.
2. Jellyfin connects to the Authentik LDAP Outpost.
3. The outpost validates the credentials against Authentik.
4. Authentik returns the authentication result.
5. Jellyfin creates or authenticates the corresponding local user.

---

## 2. Prerequisites

Before starting, ensure you have:

- A working Jellyfin installation.
- A working Authentik installation.
- Docker and Docker Compose.
- Administrative access to both applications.
- An Authentik LDAP Provider.
- An Authentik LDAP Outpost.
- Network connectivity between Jellyfin and the LDAP Outpost.

### Existing Docker networks

The current Docker networks are:

| Network | Purpose |
|---|---|
| `authentik-identity` | Authentik services |
| `jellyfin_default` | Jellyfin services |

Jellyfin has been connected to the Authentik network to allow internal container communication.

To connect Jellyfin:

```bash
docker network connect authentik-identity jellyfin
```

Verify the connection:

```bash
docker inspect jellyfin \
  --format '{{json .NetworkSettings.Networks}}'
```

---

## 3. Configure Authentik

### 3.1 Create an LDAP Provider

In Authentik:

1. Navigate to **Applications → Applications**.
2. Select **Create with wizard**.
3. Choose an LDAP Provider.
4. Configure the provider.

Example configuration:

| Setting | Value |
|---|---|
| Name | Jellyfin LDAP |
| Base DN | `dc=home,dc=arpa` |

The Base DN is an example. Use the same DN throughout the configuration.

### 3.2 Create a service account

Navigate to:

**Directory → Users → Create**

Create a service account:

| Setting | Value |
|---|---|
| Username | `ldapservice` |
| Account type | Service Account |

Generate and securely store its password.

Example bind DN:

```text
cn=ldapservice,ou=users,dc=home,dc=arpa
```

The service account is used by Jellyfin to search the LDAP directory.

### 3.3 Configure LDAP permissions

The service account must have permission to search the LDAP directory.

1. Navigate to **Directory → Roles**.
2. Create a role named `LDAP search`.
3. Assign the `ldapservice` account to this role.
4. Open the LDAP Provider permissions.
5. Grant the role the permission to search the full LDAP directory.

Ensure the service account can access the LDAP application.

---

## 4. Configure the LDAP Outpost

The LDAP Outpost exposes the Authentik directory to LDAP clients.

Navigate to:

**Applications → Outposts**

Create a new outpost:

| Setting | Value |
|---|---|
| Name | Jellyfin LDAP Outpost |
| Type | LDAP |
| Integration | Docker |
| Application | Jellyfin LDAP |

If an LDAP Outpost already exists, it can be reused by assigning the Jellyfin LDAP application to it.

### 4.1 LDAP ports

Authentik commonly uses:

| Protocol | Default port |
|---|---:|
| LDAP | 3389 |
| LDAPS | 6636 |

Use LDAPS where possible.

The actual ports depend on your Outpost deployment and Docker port mappings.

### 4.2 Docker networking

Ensure the LDAP Outpost is reachable from Jellyfin.

Inspect running containers:

```bash
docker ps --format "table {{.Names}}\t{{.Ports}}\t{{.Networks}}"
```

If the Outpost is connected to `authentik-identity`, Jellyfin should also be connected to that network.

Test LDAP Outpost connectivity:

```bash
docker exec jellyfin \
  curl -v http://AUTHENTIK_OUTPOST_HOSTNAME:3389
```

Note: LDAP is not HTTP. A successful TCP connection is what matters; use an LDAP client such as `ldapsearch` for an actual LDAP test.

---

## 5. Create Jellyfin user groups

In Authentik, navigate to:

**Directory → Groups**

Create the following groups:

| Group | Purpose |
|---|---|
| `jellyfin_users` | Standard Jellyfin users |
| `jellyfin_admins` | Jellyfin administrators |

Assign users to the appropriate groups.

For example:

- Regular users: `jellyfin_users`
- Administrators: `jellyfin_users` and `jellyfin_admins`

Group membership can be used to control access and administrative privileges, provided the LDAP plugin supports the corresponding filters and mapping.

---

## 6. Install the Jellyfin LDAP plugin

In Jellyfin:

1. Navigate to **Dashboard → Plugins → Catalog**.
2. Search for `LDAP Authentication`.
3. Install the plugin.
4. Restart Jellyfin.
5. Open **Dashboard → Plugins → My Plugins**.
6. Open the LDAP Authentication configuration.

Plugin repository:

https://github.com/jellyfin/jellyfin-plugin-ldapauth

---

## 7. Configure LDAP in Jellyfin

The following settings are an example configuration. Confirm the exact field names and supported options in your installed plugin version.

### 7.1 LDAP Server Settings

| Setting | Example value |
|---|---|
| LDAP Server | LDAP Outpost hostname |
| LDAP Port | `6636` |
| Secure LDAP | Enabled |
| StartTLS | Disabled |
| Bind User | LDAP service account DN |
| Bind Password | Service account password |
| Base DN | `dc=home,dc=arpa` |

Example bind DN:

```text
cn=ldapservice,ou=users,dc=home,dc=arpa
```

Use the actual LDAPS port exposed by the Outpost.

Configure certificate trust so Jellyfin can validate the Outpost certificate.

### 7.2 User Search Settings

Example user search filter:

```ldap
(memberOf=cn=jellyfin_users,ou=groups,dc=home,dc=arpa)
```

Example user attributes:

```text
uid,cn,mail,displayName
```

Example username attribute:

```text
cn
```

The actual LDAP attributes and group DN must be verified against Authentik's LDAP schema and the plugin's supported search configuration.

### 7.3 Administrator Settings

Example administrator filter:

```ldap
(memberOf=cn=jellyfin_admins,ou=groups,dc=home,dc=arpa)
```

Only configure automatic administrator mapping if the plugin supports it.

Do not assume that a search filter automatically grants Jellyfin administrator permissions.

### 7.4 User Creation

If supported by the plugin, enable automatic Jellyfin user creation for successful LDAP logins.

Configure default library access and permissions for newly created users.

Save the configuration and run the plugin's connection and search tests.

---

## 8. Test Authentication

1. Keep your existing local Jellyfin administrator account.
2. Log out of Jellyfin.
3. Open the Jellyfin login screen.
4. Enter an Authentik username and password.
5. Verify that authentication succeeds.
6. Check that the corresponding Jellyfin user is created or authenticated.

Test both a standard user and an administrator.

---

## 9. Troubleshooting

### LDAP server unreachable

Check Docker networking:

```bash
docker network ls
```

Inspect Jellyfin networking:

```bash
docker inspect jellyfin \
  --format '{{json .NetworkSettings.Networks}}'
```

Inspect running containers:

```bash
docker ps --format "table {{.Names}}\t{{.Ports}}\t{{.Networks}}"
```

### Invalid credentials

Check:

- Bind DN.
- Bind password.
- Service account permissions.
- LDAP Provider configuration.

### No users found

Check:

- Base DN.
- User search filter.
- LDAP attributes.
- Group membership.
- LDAP search permissions.

### TLS certificate errors

Check:

- LDAP Outpost certificate.
- Certificate authority trust.
- Certificate hostname.
- LDAPS port.
- Certificate expiration.

Do not disable certificate validation as a permanent workaround.

---

## 10. Security Recommendations

- Prefer LDAPS over unencrypted LDAP.
- Use a dedicated LDAP service account.
- Grant only the permissions required for directory searches.
- Keep the service account password secure.
- Restrict LDAP access to trusted Docker networks.
- Keep a local Jellyfin administrator account as a recovery option.
- Regularly update Jellyfin, Authentik and the LDAP plugin.

---

## 11. References

- Authentik documentation: https://docs.goauthentik.io/
- Authentik Jellyfin integration: https://integrations.goauthentik.io/media/jellyfin/
- Jellyfin LDAP Authentication plugin: https://github.com/jellyfin/jellyfin-plugin-ldapauth

---

## 12. Environment-specific values

Complete this section after deployment.

| Item | Value |
|---|---|
| Jellyfin container | `jellyfin` |
| Authentik server container | `authentik-server-1` |
| Authentik Docker network | `authentik-identity` |
| Jellyfin Docker network | `jellyfin_default` |
| LDAP Outpost hostname | TBD |
| LDAP port | TBD |
| LDAP Base DN | `dc=home,dc=arpa` |
| LDAP service account | `ldapservice` |
| LDAP Provider | `Jellyfin LDAP` |
| LDAP Outpost | `Jellyfin LDAP Outpost` |

**Documentation status:** Initial configuration guide. LDAP attribute mappings, group filters, Outpost connectivity and Jellyfin plugin settings must be validated against the actual deployment before treating this as a verified production procedure.
