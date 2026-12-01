# 0008. Durable events between modules (T8)

- Status: Accepted
- Date: 2026-12-01
- Source: R1 Technical Design, section 15

## Context

A crash must never lose a status change, a ledger entry or a message.

## Decision

Cross-module reactions use Spring Modulith's event publication registry, stored in the same transaction as the change.

## Consequences

Event handlers must be idempotent.
