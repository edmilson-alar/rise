# 0014. Reference payments on InterBancos (T14)

- Status: Accepted
- Date: 2026-12-01
- Source: R1 Technical Design, section 15

## Context

Customers pay by entity and reference; the bank confirms through payment files.

## Decision

Rise generates references with the InterBancos check-digit algorithm; readers for MEPS and BMEPS; the bank sends BMEPS every 5 minutes to Rise's SFTP.

## Consequences

Late and duplicate payments are detected and refunded, because references never expire in the network.
