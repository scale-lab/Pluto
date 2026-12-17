# Specification Changes: rtllm-radix2-div

## 1. Automated Repairs

- E002, E003, E011, E032, E033: Clarified request acceptance and prevented new requests from interrupting an active division.
- E007, E024: Defined the res_ready input and result consumption handshake.
- E025: Defined active-high synchronous reset behavior.
- E031: Clarified the signed remainder representation.
- Introduced unnecessary internal datapath and register-width requirements.

## 2. Manual Repairs

- E001, E005, E008, E010, E026, E029, E030: Defined signed division, quotient truncation toward zero, remainder sign, and overflow wraparound.
- E006, E012: Clarified result timing and request acceptance following result consumption.
- E004, E017, E018: Defined eight division iterations without prescribing counter width or encoding.
- E013, E014, E015, E016, E019, E020, E021, E022, E027: Removed unnecessary internal register, arithmetic-width, and datapath constraints while preserving the required division behavior.
- E023, E034: Defined sign handling and required sign stability throughout the transaction.
- E009, E028, E035: Explicitly excluded division by zero from the guaranteed arithmetic domain.
- Removed reference RTL commentary and reformatted the specification for readability.

## 3. Final Status and Evidence

- Original NSE findings: 35
- Findings addressed automatically: 9
- Findings addressed manually: 26
- Unresolved findings: 0
- Human review status: Approved
- Reference files: `header.v`, `unopt.v`, `opt_area.v`, `opt_delay.v`, `opt_power.v`.
- RTL evidence: Eight division iterations, active-high synchronous reset, result consumption through res_valid and res_ready, remainder in result[15:8], and quotient in result[7:0]. Optimized implementations use different counter widths and retain sign information internally.
- Verification method: Static RTL inspection.
