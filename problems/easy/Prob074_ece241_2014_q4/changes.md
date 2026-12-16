# Specification Changes: Prob074_ece241_2014_q4

## 1. Automated Repairs

- E001–E005: Specified zero initialization of the three state bits without an external reset input.
- Defined explicit Boolean next-state equations.
- Defined the output as the NOR of the current state bits.

## 2. Manual Repairs

- Referenced the provided `opt_model` interface.
- Specified simultaneous state updates using previous state values.
- Retained zero initialization without requiring a specific register declaration.

## 3. Final Status and Evidence

- Original NSE findings: 5
- Findings addressed automatically: 5
- Findings addressed manually: 0
- Unresolved findings: 0
- Human review status: Approved
- Reference files: `header.v`, `unopt.v`.
- RTL evidence: `reg [2:0] s = 0`.
- Limitation: Physical power-up initialization is technology-dependent.
- Verification method: Static RTL inspection.
