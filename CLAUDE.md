# Rise: rules for every agent and contributor

## Sources of truth

- **Behaviour:** the Business Requirements and Functional Specification (private document owned by the product owner). Requirement IDs (`CUS-12`, `ORD-7`, `BR-22`) and screen IDs (`C-07`, `A-03`) refer to it.
- **Structure and technology:** the R1 Technical Design (private document). Decisions T1–T14 are summarised in `docs/adr/`.
- **API:** `contracts/openapi/rise-api.yaml`. The contract is changed first, in its own pull request, before any implementation.

When the code and a document disagree, stop and ask the product owner; never guess.

## Principles

1. Business rules live only in `core/`. Apps display and collect; they never decide prices, permissions or status changes.
2. Contract first: server interfaces and app clients are generated from the OpenAPI file. Never hand-write an endpoint call.
3. Every acceptance criterion becomes a test named after its requirement ID, for example `ORD_7_unique_numbers_under_load`.
4. One task = one issue = one branch = one pull request of about 600 changed lines or less.
5. Modules in `core/` never read another module's tables; they call its `api` package or react to its events.
6. Order status changes only through `OrderStateMachine`.
7. Money is `long` centavos (`_cents`), never floating point. Times are UTC in the API, `Africa/Maputo` on screen.
8. No secrets, personal data or bank documents in the repository. Secrets live in `.env` files on servers and in GitHub Actions secrets.

## Commands

| Part | Build and test |
| --- | --- |
| core | `cd core && gradle check` (or `docker build core`) |
| staging stack | see `infra/rise/README.md` |
| edge proxy | see `infra/edge/README.md` |

## Pull requests

- Branch names: `feat/<issue>-<slug>`, `fix/<issue>-<slug>`, `chore/<slug>`.
- Commits follow Conventional Commits.
- CI must be green; the product owner approves and merges.
- Update this file or the relevant README when a convention changes.

## Boundaries

- Do not modify files outside the task's stated scope.
- Shared files (contract, design tokens, database migrations) change in their own pull request, one at a time.
- Never commit `.env`, keys, certificates, database dumps or anything under `docs/bank/`.
