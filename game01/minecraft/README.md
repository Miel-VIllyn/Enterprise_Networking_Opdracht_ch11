# Minecraft

Paper 26.2 via [compose.yml](../compose.yml). Online-mode en whitelist aan, maximaal 5 spelers, 2 GB heap, limiet 2560 MB. De server bindt op `0.0.0.0`, dus ook op het Tailscale-adres.

Whitelistbeheer: zie het [runbook](../../docs/operations/installation-runbook.md).

> **`RCON` is enabled maar wordt niet buiten het dockernetwork gebracht. `RCON` wordt gebruikt voor de servermanagement, vooral voor het Whitelistbeheer en het uitvoeren van server level commando's.**

De data folder van minecraft bevind zich buiten de docker container, waardoor de container geen data verliest als die herstart.
