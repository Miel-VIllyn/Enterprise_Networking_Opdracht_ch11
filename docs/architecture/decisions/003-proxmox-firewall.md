# ADR 003 - Backendisolatie met de Proxmox-firewall

**Keuze:** de Proxmox-firewall zorgt dat alleen edge01 de webbackends bereikt.

**Reden:** ufw filtert gepubliceerde Docker-poorten niet; filtering buiten de VM staat los van Docker.

**Verworpen:** `DOCKER-USER`-regels in elke VM.

**Ervaring:** de firewall gaf problemen en stond bij een eerste test nog niet volledig aan. De netwerklaag is daarom na de identity-laag afgewerkt.

> 📸 **SCREENSHOT S-03:** firewallstatus op datacenter-, VM- en netwerkkaartniveau.
