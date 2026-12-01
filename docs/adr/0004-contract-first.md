# 0004. Contract-first OpenAPI (T4)

- Status: Accepted
- Date: 2026-12-01
- Source: R1 Technical Design, section 15

## Context

Five apps and one core must stay in step, and agents must not hand-write API calls.

## Decision

contracts/openapi/rise-api.yaml is written first. Spring interfaces, the Dart client and the TypeScript client are generated from it; CI fails when code and contract differ.

## Consequences

Every API change starts with a contract pull request.
