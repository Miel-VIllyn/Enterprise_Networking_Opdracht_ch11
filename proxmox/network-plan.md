# Netwerkplan Proxmox

- Bestaande bridge `vmbr0`, geen extra bridges of VLAN's.
- VirtIO-NIC (`ens18`), masker /16, labgateway.
- Filtering: Proxmox-firewall, zie [toegangsmatrix](../docs/network/zones-access-matrix.md).
- Managementinterface en uplink niet gewijzigd.
- Publieke buitenzijde voor de join-pagina: Met de publieke zijde wordt in deze opdracht verwezen naar het netwerk van VLAN20.
