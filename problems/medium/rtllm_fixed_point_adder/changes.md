# Specification Changes: rtllm_fixed_point_adder

## 1. Automated Repairs

- E001, E002, E008, E010, E015, E017, E026, E029, E042, E049, E052, E053, E055: Defined sign-magnitude encoding and unsigned magnitude fields instead of two's-complement arithmetic.
- E009, E014, E022, E025, E035, E039, E047, E050, E051, E063: Defined fixed-point scaling, binary-point interpretation, and parameter constraints.
- E004, E005, E006, E007, E019, E020, E021, E031, E032, E033, E034, E044, E045, E046, E058, E059, E060, E061, E062: Corrected magnitude comparison, subtraction, result-sign selection, and opposite-sign cancellation.
- E016, E028, E040, E054: Defined combinational operation and the relationship between the computed result and output c.
- Defined magnitude truncation but inconsistently stated that wraparound was not implemented.
- Incorrectly prohibited negative zero.

## 2. Manual Repairs

- E003, E011, E012, E023, E024, E030, E037, E038, E041, E043, E048, E056, E057, E065, E066: Defined same-sign magnitude addition modulo 2**(N-1), retaining the common sign without saturation or an overflow flag.
- E013, E018: Corrected the negative-zero policy to preserve the common sign when same-sign magnitude addition produces zero.
- E027, E036, E064: Clarified the numerical result under overflow and specified that no rounding or rescaling is performed.
- Restored default parameter values Q=15 and N=32.
- Removed unnecessary internal register and datapath requirements.
- Restored the valid parameter range from the automated draft and reformatted the specification.

## 3. Final Status and Evidence

- Original NSE findings: 66
- Findings addressed automatically: 46
- Findings addressed manually: 20
- Unresolved findings: 0
- Human review status: Approved
- Reference files: `header.v`, `unopt.v`, `opt_area.v`, `opt_delay.v`, `opt_power.v`.
- RTL evidence: All four implementations use sign-magnitude encoding, combinational arithmetic, truncated same-sign magnitude addition, magnitude subtraction for opposite signs, and positive zero for opposite-sign equal magnitudes. Same-sign addition retains the common sign even when the resulting magnitude is zero. Q does not affect the arithmetic logic.
- Verification method: Static RTL inspection.
