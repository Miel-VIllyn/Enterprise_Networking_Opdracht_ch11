# ADR 001 - Drie VM's op vmbr0

**Keuze:** edge01, media01 en game01, elk met één VirtIO-kaart op `vmbr0`, masker /16.

**Reden:** verplicht door de opdracht; scheidt toegangspunt, identiteit/media en game.

**Verworpen:** extra bridges of VLAN's (niet toegestaan), alles op één VM.

**Gevolg:** de VM's delen laag 2, dus filtering per VM is nodig.
