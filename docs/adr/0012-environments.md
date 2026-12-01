# 0012. Staging now, production in M4 (T12)

- Status: Accepted
- Date: 2026-12-01
- Source: R1 Technical Design, section 15

## Context

There is no production environment yet; the current VPS hosts other projects.

## Decision

The current VPS is staging. A new production VPS is set up during M4, before the pilot.

## Consequences

Cost is spent only when needed; staging shares the server with other projects.
