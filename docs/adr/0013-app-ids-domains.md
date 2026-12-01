# 0013. App IDs and staging addresses (T13)

- Status: Accepted
- Date: 2026-12-01
- Source: R1 Technical Design, section 15

## Context

App IDs can never change after publishing; no production domain exists yet.

## Decision

App IDs mz.co.rise.customer, mz.co.rise.courier, mz.co.rise.merchant; staging at *.91-108-113-173.sslip.io; a production domain is registered before M4.

## Consequences

App links, email sender and store listings wait for the production domain.
