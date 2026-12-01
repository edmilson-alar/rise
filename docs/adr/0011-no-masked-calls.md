# 0011. No masked calling in R1 (T11)

- Status: Accepted
- Date: 2026-12-01
- Source: R1 Technical Design, section 15

## Context

Masked calling needs a new provider and contract.

## Decision

The assigned courier sees the customer's number only during the delivery, and every reveal is logged.

## Consequences

Privacy exposure is limited in time and audited; masked calling can be added later behind the MaskedCalls port.
