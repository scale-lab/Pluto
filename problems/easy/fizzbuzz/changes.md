# Specification Changes: fizzbuzz

## 1. Automated Repairs

- E001: Defined parameter defaults of FIZZ = 3, BUZZ = 5, and MAX_CYCLES = 100.
- E002: Clarified that the counter is internal and is not exposed as an output port.
- Specified rising-edge counter increments and wrap-around behavior.
- Defined the three outputs as combinational functions of the current counter value.

## 2. Manual Repairs

- E001: Restricted FIZZ and BUZZ to positive integers and MAX_CYCLES to integers greater than or equal to 2.
- Removed requirements prescribing the internal counter name and register width.
- Clarified that the counter resets to zero and all three outputs are asserted following a rising edge with resetn low.

## 3. Final Status and Evidence

- Original NSE findings: 2
- Findings addressed automatically: 1
- Findings addressed manually: 1
- Unresolved findings: 0
- Human review status: Approved
- Reference files: `header.v`, `unopt.v`.
- RTL evidence: Parameter defaults of 3, 5, and 100; synchronous counter reset and wrap-around; combinational modulo comparisons; no external counter output.
- Verification method: Static RTL inspection.
