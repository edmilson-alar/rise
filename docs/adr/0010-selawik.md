# 0010. Selawik typeface (T10)

- Status: Accepted
- Date: 2026-12-01
- Source: R1 Technical Design, section 15

## Context

The brand uses Segoe UI, which cannot be bundled in apps or websites without a licence.

## Decision

Apps and web bundle Selawik (SIL Open Font License), Microsoft's metric-compatible match; Segoe UI stays for print.

## Consequences

Font files live in contracts/tokens/fonts and are copied to the apps by the token generator.
