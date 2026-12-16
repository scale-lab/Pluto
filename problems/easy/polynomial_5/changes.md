# Specification Changes: polynomial_5

## 1. Automated Repairs

- Identified the algebraic equivalence of the polynomial to 4*a*b.
- Recognized that the mathematical result can exceed the signed 16-bit output range.
- Introduced wrap-around behavior without widening the output.
- Clarified the absence of overflow detection and saturation.
- Incorrectly claimed that intermediate bit widths prevent overflow.
- Prescribed direct polynomial computation and specific intermediate signal widths.

## 2. Manual Repairs

- E001–E008: Resolved the output-width conflict by explicitly defining computation modulo 2^16.
- Preserved the signed 8-bit input and signed 16-bit output interfaces.
- Defined the output as the lower 16 bits of the mathematical result, interpreted as a signed two's-complement value.
- Removed incorrect precision maintenance claims.
- Permitted algebraically equivalent implementations.
- Removed prescribed intermediate signal widths and reference implementation commentary.

## 3. Final Status and Evidence

- Original NSE findings: 8
- Findings addressed automatically: 0
- Findings addressed manually: 8
- Unresolved findings: 0
- Human review status: Approved
- Reference files: `header.v`, `unopt.v`.
- RTL evidence: Signed 8-bit inputs, signed 9-bit intermediate sums and differences, signed 16-bit intermediate squares, and signed 16-bit output subtraction. Fixed-width arithmetic retains the lower 16 bits of the mathematical result.
- Verification method: Static RTL inspection.
