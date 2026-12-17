# Specification Changes: int_sqrt2

## 1. Automated Repairs

- E001: Proposed adding a valid output signal to distinguish negative inputs from legitimate zero results, changing the existing interface.
- E002: Proposed changing the output to unsigned 9-bit, unnecessarily increasing the output width and changing its signedness.

## 2. Manual Repairs

- E001: Explicitly defined zero and negative inputs as producing identical zero outputs, without a separate validity or error signal.
- E002: Preserved the signed 8-bit output declaration while defining its bit pattern as an unsigned integer square-root result ranging from 0 to 181.
- Explicitly defined combinational operation and truncation to the integer square root.
- Reorganized the specification for readability without changing its functional requirements.

## 3. Final Status and Evidence

- Original NSE findings: 2
- Findings addressed automatically: 0
- Findings addressed manually: 2
- Unresolved findings: 0
- Human review status: Approved
- Reference files: `header.v`, `unopt.v`, `opt_area.v`, `opt_delay.v`, `opt_power.v`.
- RTL evidence: Signed 16-bit input, signed 8-bit output, unsigned internal square-root representation, combinational computation, and zero output for negative inputs.
- Verification method: Static RTL inspection.
