# Specification Changes: Counting Ones

## Summary
36 original NSE findings; 3 automated human review flags. Specification approved for finalization; residual limitations documented below.

## Corrections
- Define DATA_WIDTH (default 16), unsigned input and output ranges, and unsigned binary count encoding.
- Restore the exact output width in header.v and unopt.v: $clog2(DATA_WIDTH) + 1. The automated minimum-width formula is not the implemented interface for all widths.
- Clarify count boundaries, zero extension and combinational operation without clock, reset or handshake.
- Remove the unsupported empty-vector claim for DATA_WIDTH=0; describe positive widths.
- Qualify X/Z counting behavior as reference implementation behavior, rather than a universal optimized RTL requirement.

## Manual Review
E032 and E033 are resolved by the combinational interface. E035 is partially resolved: numerical performance constraints cannot be inferred. E036 is partially resolved: reference parameter ranges are documented, but non-default optimized RTL behavior is not validated.

## Verification and limitations
Static inspection of header.v and unopt.v only; no simulation or formal equivalence. No numerical PPA targets or hardware changes are introduced. No RTL, header, testbench or metadata files are modified. The original and raw generated prompts are preserved by the finalization script.
