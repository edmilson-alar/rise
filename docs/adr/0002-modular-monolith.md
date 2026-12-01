# 0002. Modular monolith with Spring Modulith (T2)

- Status: Accepted
- Date: 2026-12-01
- Source: R1 Technical Design, section 15

## Context

One person operates the platform on one server, and agents work best when a change is local and testable in one process.

## Decision

One deployable application split into 11 modules, one PostgreSQL schema per module, boundaries verified by ModularityTests on every build.

## Consequences

Simple operations; a module (for example dispatch) can be split out later if load requires it.
