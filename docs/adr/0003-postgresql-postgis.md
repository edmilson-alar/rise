# 0003. PostgreSQL with PostGIS (T3)

- Status: Accepted
- Date: 2026-12-01
- Source: R1 Technical Design, section 15

## Context

Store visibility, delivery radius, service area and dispatch all need geographic queries.

## Decision

PostgreSQL 16 with PostGIS replaces MySQL.

## Consequences

Geography queries in SQL with GIST indexes; no separate geo service.
