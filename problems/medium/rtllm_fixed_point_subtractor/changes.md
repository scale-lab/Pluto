# Specification Changes: rtllm_fixed_point_subtractor

## 1. Automated Repairs

- E001, E013, E015, E020, E027, E029, E037, E042, E048, E051: Defined sign-magnitude encoding, sign-bit position, and unsigned magnitude fields.
- E008, E014, E028, E038, E039, E050: Defined parameter constraints and fixed-point format.
- E003, E018, E032, E040, E055: Replaced separate integer and fractional subtraction with full-magnitude arithmetic.
- E009, E010, E024, E025, E030, E035, E047, E052, E061: Defined fixed-width magnitude wraparound and absence of saturation or additional precision.
- E011, E012, E016, E017, E031, E036, E045, E046, E053, E062: Clarified the interface and combinational operation.
- E006, E049: Defined unsigned magnitude comparisons.
- Introduced conventional subtraction rules that contradicted the existing RTL and the draft's own implementation summary.
- Incorrectly required universal positive-zero normalization.

## 2. Manual Repairs

- E002, E019, E033, E041, E054: Defined same-sign subtraction as (A-B) modulo 2**(N-1), retaining the common input sign.
- E004, E005, E021, E022, E026, E043, E056, E057, E058: Corrected opposite-sign arithmetic and result-sign selection to match the existing bit-level behavior.
- E007, E023, E034, E044, E059, E060: Corrected zero handling, allowing negative zero for same-sign subtraction and requiring positive zero for opposite-sign addition when the truncated magnitude is zero.
- Removed mandatory internal register and procedural implementation requirements.
- Preserved default parameter values Q=15 and N=32.
- Restored the valid parameter range and reformatted the specification.
- Explicitly distinguished the required bit-level behavior from conventional mathematical subtraction.

## 3. Final Status and Evidence

- Original NSE findings: 62
- Findings addressed automatically: 42
- Findings addressed manually: 20
- Unresolved findings: 0
- Human review status: Approved
- Reference files: `header.v`, `unopt.v`, `opt_area.v`, `opt_delay.v`, `opt_power.v`.
- RTL evidence: All four implementations perform combinational sign-magnitude arithmetic. Same-sign operands produce a truncated magnitude difference with the common sign. Opposite-sign operands produce a truncated magnitude sum with sign selection based on magnitude comparison and zero detection. Q does not affect the arithmetic logic.
- Verification method: Static RTL inspection.
