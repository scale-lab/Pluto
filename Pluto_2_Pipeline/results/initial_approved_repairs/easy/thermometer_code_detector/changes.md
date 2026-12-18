# Specification Changes: thermometer_code_detector

Original NSE findings: 2. Human review flags: 1.

## Approved changes
Preserve DATA_WIDTH; exactly one transition. Minimum width is inferred.

## Verification
Static review of header.v and unopt.v; no simulation or formal equivalence. Individual finding closure is not certified. No RTL or metadata changes.
