# 0009. Providers behind ports with fakes (T9)

- Status: Accepted
- Date: 2026-12-01
- Source: R1 Technical Design, section 15

## Context

Provider contracts and sandboxes arrive late; development must not wait for them.

## Decision

Every external service is behind an interface with a real adapter and a fake adapter selected by configuration.

## Consequences

Tests and local work run without any provider account.
