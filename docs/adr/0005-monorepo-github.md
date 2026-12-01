# 0005. One GitHub monorepo (T5)

- Status: Accepted
- Date: 2026-12-01
- Source: R1 Technical Design, section 15

## Context

Cross-cutting changes (endpoint + client + test) should land in one pull request.

## Decision

One public repository with core, apps, contracts, infra and docs; GitHub Actions for CI; GitHub Container Registry for images.

## Consequences

One place for CI and review; secrets and bank documents must never be committed.
