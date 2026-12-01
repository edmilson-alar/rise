# 0001. Build Rise Core fresh (T1)

- Status: Accepted
- Date: 2026-12-01
- Source: R1 Technical Design, section 15

## Context

The Phakela API runs on Java 8 and Spring Boot 2.1 (end of life), has no enforced roles, and its catalog only sells through restaurant menus.

## Decision

Rise Core is a new Spring Boot application on Java 21. The old code is a reference for rules, tests and flows, not a base.

## Consequences

No migration debt; everything old that is reused must be re-implemented against the new specification.
