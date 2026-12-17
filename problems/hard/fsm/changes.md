# Specification Changes: fsm

## 1. Automated Repairs

- E001–E005: Identified insufficient accumulator width for smaller parameter configurations and calculated the maximum accumulated result for a 16-bit input.
- Retained unsupported input width parameterization and incorrectly suggested overflow for smaller input widths with a fixed 32-bit output.

## 2. Manual Repairs

- E001–E005: Removed unsupported parameterization and established fixed 16-bit input and 32-bit output widths, eliminating the identified overflow concern.
- Clarified unsigned arithmetic, live input sampling, completion timing, start acceptance, reset behavior, and output retention.
- Preserved the original calculator description and computation example.

## 3. Final Status and Evidence

- Original NSE findings: 5
- Findings addressed automatically: 0
- Findings addressed manually: 5
- Unresolved findings: 0
- Human review status: Approved
- Reference files: `header.v`, `unopt.v`, `opt_area.v`, `opt_delay.v`, `opt_power.v`.
- RTL evidence: Fixed unsigned 16-bit input and 32-bit accumulator, three consecutive calculation stages, synchronous active-high reset, and registered completion signal.
- Verification method: Static RTL inspection.
