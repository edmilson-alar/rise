# 0006. Docker Compose on a VPS (T6)

- Status: Accepted
- Date: 2026-12-01
- Source: R1 Technical Design, section 15

## Context

Low cost and simple operations are required for launch.

## Decision

Each environment runs Docker Compose on a VPS, with Caddy for TLS and Cloudflare R2 for files and backups.

## Consequences

A lost server is rebuilt from compose files and R2 backups.
