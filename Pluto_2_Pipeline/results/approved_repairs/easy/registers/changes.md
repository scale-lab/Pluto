# Specification Changes: registers

Original NSE findings: 2. Human review flags: 1.

## Approved changes
Preserve parameter W and truncation. Optimized delay/power pipeline operand alignment is a potential existing discrepancy; no equivalence claim.

## Verification
Static review of header.v and unopt.v; no simulation or formal equivalence. Individual finding closure is not certified. No RTL or metadata changes.
