# Installatierunbook

## 1. Sudo-gebruiker (elke VM)

```sh
su
apt install sudo
/usr/sbin/usermod -aG sudo GEBRUIKER
/usr/sbin/reboot
```

## 2. Statisch IP

In `/etc/network/interfaces`:

```
iface ens18 inet static
    address IP/16
    gateway GATEWAY
```

## 3. SSH met sleutels

```sh
ssh-copy-id GEBRUIKER@IP
```

`/etc/ssh/sshd_config.d/10-hardening.conf`:

```
PermitRootLogin no
PasswordAuthentication no
```

```sh
sudo sshd -t && sudo systemctl reload ssh
```

Hou de oude sessie open tot een nieuwe login werkt.

## 4. Updates, tijd, luisterpoorten

```sh
sudo apt update && sudo apt full-upgrade
timedatectl status
sudo ss -tulpn
```

> 📸 **SCREENSHOT S-13:** `ss -tulpn` per VM, voor en na de installatie.

## 5. Docker

```sh
sudo apt remove $(dpkg --get-selections docker.io docker-compose docker-doc docker-buildx podman-docker containerd runc | cut -f1)
sudo apt update
sudo apt install ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
sudo tee /etc/apt/sources.list.d/docker.sources <<EOT
Types: deb
URIs: https://download.docker.com/linux/debian
Suites: $(. /etc/os-release && echo "$VERSION_CODENAME")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOT
sudo apt update
sudo apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo usermod -aG docker $USER
sudo reboot
```

Controle: `docker version` en `docker compose version`. Lidmaatschap van `docker` staat gelijk aan root.

**DNS-probleem:** lost `download.docker.com` niet op, controleer dan `/etc/resolv.conf` (bv. `nameserver 1.1.1.1` en `8.8.8.8`).

## 6. Tailscale

```sh
curl -fsSL https://tailscale.com/install.sh | sh
sudo tailscale up --advertise-tags=tag:edge --hostname=edge01 --accept-dns=false
```

Pas tag en hostname aan voor media01 en game01.

## 7. Diensten starten

Maak eerst de `.env`-bestanden volgens `.env.example`.

| VM | Commando in de VM-map |
| --- | --- |
| media01 | `docker compose up -d --build` |
| game01 | `docker compose up -d` |
| edge01 | `docker compose up -d` |

> ⚠️ `media01/compose.yml` bundelt de aparte stacks met `include`. Een andere projectnaam geeft een **nieuw, leeg** databasevolume; maak eerst een back-up voor je dit op de werkende omgeving gebruikt.

## 8. Minecraft-whitelist

```sh
docker compose exec minecraft rcon-cli whitelist add SPELER
docker compose exec minecraft rcon-cli whitelist remove SPELER
```

Dit gebruikt RCON, dat volgens de opdracht uit moet (R-03).
Maar in dit geval is de RCON geïsoleerd binnen het docker netwerk.
