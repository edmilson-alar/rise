# Rise

Rise is a multi-category delivery marketplace for Mozambique: food first, then groceries, pharmacy and more.

This monorepo holds every part of the platform:

| Folder | What it is |
| --- | --- |
| `core/` | Rise Core: Spring Boot application exposing the REST API (`/api/v1`) |
| `apps/mobile/` | Flutter workspace: Rise (customer), Rise Courier, Rise Merchant |
| `apps/web/` | React workspace: Merchant Portal, Rise Admin |
| `contracts/` | OpenAPI contract, error codes, design tokens: the source of truth shared by core and apps |
| `infra/` | Docker Compose stacks, Caddy and edge proxy configuration, runbooks |
| `docs/` | Architecture decision records and technical notes |

## Environments

| Environment | API |
| --- | --- |
| Staging | https://rise-api.91-108-113-173.sslip.io |

## Working in this repository

Read [`CLAUDE.md`](CLAUDE.md) first. It describes the principles, commands and review rules that every contributor (human or agent) follows.

## Status

Sprint 1 (M0, foundations) in progress.
