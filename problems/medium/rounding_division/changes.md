# Specification Changes: rounding_division

## 1. Automated Repairs

- E001, E026, E031: Corrected the divisor notation to explicitly represent exponentiation.
- E003, E004, E008, E011, E012, E017, E025, E033: Defined unsigned integer arithmetic and eliminated ambiguity concerning negative inputs and signed rounding.
- E005, E009, E035, E038: Defined input and output widths, signedness, and parameterized sizing.
- E006, E007, E014, E016, E020, E021, E029, E036, E037: Defined unsigned saturation limits and overflow behavior after rounding.
- E015, E022, E023, E024, E030, E039: Clarified the interface and combinational operation without clock, reset, or handshake signals.
- E019: Defined the quotient, remainder, and rounding threshold.
- E040: Explicitly left X/Z input behavior unspecified.
- Incorrectly included DIV_LOG2=0 in the supported parameter domain.

## 2. Manual Repairs

- E002, E010, E027, E032: Corrected the supported parameter domain to require DIV_LOG2>=1 and OUT_WIDTH>=1, with IN_WIDTH=OUT_WIDTH+DIV_LOG2.
- E013, E018, E028, E034: Restricted rounding behavior to the supported positive division exponent, consistent with the existing RTL bit-selection expressions.
- Added the default output width of 32 bits.
- Removed implementation-specific requirements for intermediate carry detection, allowing equivalent saturation logic.
- Clarified that other width relationships are not guaranteed to implement mathematical saturation.
- Reformatted the specification for readability.

## 3. Final Status and Evidence

- Original NSE findings: 40
- Findings addressed automatically: 32
- Findings addressed manually: 8
- Unresolved findings: 0
- Human review status: Approved
- Reference files: `header.v`, `unopt.v`, `opt_area.v`, `opt_delay.v`, `opt_power.v`.
- RTL evidence: Unsigned combinational division by a power of two, rounding using din[DIV_LOG2-1], and saturation at the maximum unsigned output value. The unoptimized implementation detects rounding overflow using an additional carry bit, while all three optimized implementations suppress the rounding increment when the truncated quotient is already at its maximum value.
- Verification method: Static RTL inspection.
