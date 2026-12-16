# Specification Changes: accumulator

## 1. Automated Repairs

- E001, E005: Defined periodic output updates following each group of four input samples without requiring an output-valid signal.
- E002: Defined unconditional input sampling on every non-reset rising clock edge.
- E003: Specified output retention between completed accumulation groups.
- E004: Clarified that stalls, bubbles, and backpressure are not supported.
- Defined nonoverlapping accumulation groups and inclusion of the fourth sample in the completed sum.
- Retained the incorrect synchronous reset requirement from the original specification.

## 2. Manual Repairs

- Corrected reset behavior to asynchronous active-high reset.
- Clarified that reset discards incomplete accumulation groups and clears the output.
- Explicitly defined the output behavior before completion of the first accumulation group following reset.
- Defined the accumulated result range as 0 to 1020.
- Specified that the upper six output bits are zero for binary-valued input samples while preserving the 16-bit output interface.
- Removed the prescribed pipeline architecture.
- Reorganized the specification for readability.

## 3. Final Status and Evidence

- Original NSE findings: 5
- Findings addressed automatically: 5
- Findings addressed manually: 0
- Unresolved findings: 0
- Human review status: Approved
- Reference files: `header.v`, `unopt.v`.
- RTL evidence: Unsigned 8-bit input and 16-bit output; asynchronous active-high reset; unconditional rising-edge sampling; output update after every fourth sample; accumulation restart following each completed group.
- Verification method: Static RTL inspection.
