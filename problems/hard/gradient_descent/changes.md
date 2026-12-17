# Specification Changes: gradient_descent

## 1. Automated Repairs

- E003, E007, E011: Defined synchronous reset behavior and reset priority.
- E004, E010, E017, E020: Clarified fixed-point quantization, truncation, and wraparound overflow behavior.
- E006, E012, E016: Defined conditional updates and external weight feedback.
- E005, E014, E019: Clarified unsigned learning-rate representation and fractional scaling.
- E013: Removed ambiguous frequency-dependent functional requirements.
- Incorrectly specified signed multiplication and excluded additional pipeline stages.

## 2. Manual Repairs

- E001, E002, E009, E015: Corrected the arithmetic equation and allowed implementation-dependent update latency.
- E008: Established parameter defaults and valid parameter ranges.
- E018, E021, E022: Defined mixed signed/unsigned multiplication, product interpretation, arithmetic right shifting, and fixed-width subtraction.
- Clarified output retention, update ordering, and cancellation of pending updates during reset.

## 3. Final Status and Evidence

- Original NSE findings: 22
- Findings addressed automatically: 14
- Findings addressed manually: 8
- Unresolved findings: 0
- Human review status: Approved
- Reference files: `header.v`, `unopt.v`, `opt_area.v`, `opt_delay.v`, `opt_power.v`.
- RTL evidence: Mixed signed/unsigned multiplication, fixed-point arithmetic right shifting, fixed-width subtraction, conditional weight updates, and synchronous active-high reset. The delay-optimized implementation introduces additional pipeline stages.
- Verification method: Static RTL inspection.
