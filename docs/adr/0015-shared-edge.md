# 0015. Shared edge proxy on the VPS (T15)

- Status: Accepted
- Date: 2026-12-01
- Source: R1 Technical Design, section 15

## Context

The staging VPS is shared with MoSeguros (Caddy on 443) and the old Phakela (port 80).

## Decision

An nginx SNI router owns port 443 and forwards each hostname, still encrypted, to its project's Caddy on the Docker network edge.

## Consequences

Each project keeps its own Caddy and certificates; MoSeguros' compose file no longer publishes 443.
