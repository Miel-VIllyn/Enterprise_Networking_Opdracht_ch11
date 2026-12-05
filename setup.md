# User
install sudo and give user sudo
```sh
su
apt install sudo
/usr/sbin/usermod -aG sudo $USER
/usr/sbin/reboot
```

# Static IP
change ip to static

```sh
sudo nano /etc/network/interfaces
```

change `iface ens18 inet dhcp` to:
```
iface ens18 inet static
    address {IP/CIDR}
    gateway {GATEWAY}
```

# Docker install
```sh
sudo apt remove $(dpkg --get-selections docker.io docker-compose docker-doc docker-buildx podman-docker containerd runc | cut -f1)

# Add Docker's official GPG key:
sudo apt update


sudo apt install ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

# Add the repository to Apt sources:
sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/debian
Suites: $(. /etc/os-release && echo "$VERSION_CODENAME")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

sudo apt update

sudo apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

sudo usermod -aG docker $USER

sudo reboot
```

## docker packages not found
If you get the download.docker.com hostname could not be resolved, check dns settings.

Use `sudo nano /etc/resolv.conf` to open the file in the editor. If the file is empty or does not contain an entry for nameserver add the following:
```
nameserver 1.1.1.1
nameserver 8.8.8.8
```
