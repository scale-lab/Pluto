# Specification Changes: rtllm_fsm

## 1. Automated Repairs

- E001, E010, E013, E022, E025, E030, E038, E039: Distinguished clocked state transitions from combinational Mealy output evaluation.
- E002, E011, E012, E023, E024, E031, E040: Defined active-high asynchronous reset.
- E003, E018, E032, E041: Defined reset to the initial state s0.
- E009, E029, E049: Defined signal widths, clocking, and reset requirements.
- E020, E043, E046: Clarified consecutive input sampling and sequence detection.
- Introduced contradictory MATCH timing requirements by describing both a combinational output and a fixed one-clock-cycle pulse.
- Described generic prefix fallback instead of the exact state transition table.

## 2. Manual Repairs

- E004, E005, E006, E008, E014, E015, E017, E026, E027, E033, E034, E036, E037, E042, E044, E048: Defined MATCH as a combinational output based on the current state and IN, without a fixed pulse-width requirement.
- E007, E016, E021, E028, E035, E045, E047: Defined the complete state transition table, including mismatch and post-match transitions.
- E019: Defined input setup and hold assumptions relative to CLK without requiring an additional input synchronizer.
- Removed mandatory state parameterization and permitted equivalent state encodings.
- Reformatted the specification for readability.

## 3. Final Status and Evidence

- Original NSE findings: 49
- Findings addressed automatically: 25
- Findings addressed manually: 24
- Unresolved findings: 0
- Human review status: Approved
- Reference files: `header.v`, `unopt.v`, `opt_area.v`, `opt_delay.v`, `opt_power.v`.
- RTL evidence: All four implementations use active-high asynchronous state reset, rising-edge state transitions, and combinational MATCH generation. The unoptimized, area, and power implementations use three-bit state encodings, while the delay implementation uses six-bit one-hot encoding. All four implement the specified transition table for binary inputs.
- Verification method: Static RTL inspection.
