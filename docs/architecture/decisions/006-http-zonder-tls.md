# ADR 006 - HTTP zonder TLS

**Keuze:** webdiensten via HTTP op poort 80.

**Reden:** TLS is een bonus; eerst de minimumscope.

**Gevolg:** lokaal gaan wachtwoorden, cookies en tokens onversleuteld (R-01). Via Tailscale is het transport tot edge01 versleuteld.
