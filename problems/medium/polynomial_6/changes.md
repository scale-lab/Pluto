# Specification Changes: polynomial_6

## 1. Automated Repairs

- E001, E003, E004: Attempted to prevent arithmetic overflow by increasing the output width, which conflicts with the existing RTL interface.
- E002, E005, E008: Attempted to correct arithmetic precision and sign-extension requirements.
- E006, E007, E009: Attempted to define intermediate arithmetic widths and overflow prevention.
- The proposed output width change was incompatible with the existing hardware interface.

## 2. Manual Repairs

- E001, E003, E004: Preserved the existing 2*W+1-bit output width and defined truncation to the least significant output bits.
- E002, E005, E008: Removed incorrect claims that sign extension prevents arithmetic overflow and explicitly defined wraparound behavior.
- E006, E007, E009: Defined the required mathematical result without prescribing intermediate arithmetic widths.
- Permitted algebraically equivalent polynomial evaluation methods.
- Preserved the existing signed input and output representations and combinational operation.
- Reformatted the specification for readability without changing functional requirements.

## 3. Final Status and Evidence

- Original NSE findings: 9
- Findings addressed automatically: 0
- Findings addressed manually: 9
- Unresolved findings: 0
- Human review status: Approved
- Reference files: `header.v`, `unopt.v`, `opt_area.v`, `opt_delay.v`, `opt_power.v`.
- RTL evidence: Signed W-bit inputs; signed 2*W+1-bit output; combinational quadratic polynomial evaluation; truncation to the existing output width; direct and algebraically equivalent evaluation methods.
- Verification method: Static RTL inspection.
