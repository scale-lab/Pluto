# Specification Changes: pipelined_fir

## 1. Automated Repairs

- E003, E006: Defined the four-tap FIR equation, coefficient values, and sample ordering.
- E002, E004, E005, E007, E010: Clarified signed arithmetic, arithmetic precision, output representation, and truncation behavior.
- Introduced unnecessary pipeline architecture and timing requirements.

## 2. Manual Repairs

- E001, E008, E009: Removed fixed pipeline architecture and latency requirements, allowing implementation-dependent behavior.
- Specified active-high reset without constraining synchronous or asynchronous implementation.
- Defined default coefficient values without requiring or prohibiting parameterization.
- Preserved the existing input and output widths.
- Removed unnecessary implementation constraints.

## 3. Final Status and Evidence

- Original NSE findings: 10
- Findings addressed automatically: 7
- Findings addressed manually: 3
- Unresolved findings: 0
- Human review status: Approved
- Reference files: `header.v`, `unopt.v`, `opt_area.v`, `opt_delay.v`, `opt_power.v`.
- RTL evidence: Four-tap FIR computation with default coefficients 2, 3, 1, and 4; signed arithmetic; registered 16-bit output. Existing implementations differ in reset timing, pipeline latency, and coefficient parameterization.
- Verification method: Static RTL inspection.
