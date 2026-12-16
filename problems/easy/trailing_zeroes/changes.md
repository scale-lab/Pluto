# Specification Changes: trailing_zeroes

## 1. Automated Repairs

- Constrained DATA_WIDTH to positive integers.
- Defined the input and output as unsigned binary vectors.
- Explicitly defined the counting direction from the least significant bit toward the most significant bit.
- Clarified the all-zero and least-significant-bit-set boundary cases.
- Defined combinational operation without clock, reset, or enable signals.
- Proposed a mathematically valid minimum output width that does not match the existing interface for non-power-of-two input widths.
- Introduced X/Z propagation requirements not consistently established by the existing RTL.

## 2. Manual Repairs

- E001, E011, E014, E022, E028: Preserved the existing output width and specified that unused upper output bits are zero.
- E005, E008, E018, E023, E025: Defined output behavior for inputs containing X or Z bits as unspecified.
- Specified the default DATA_WIDTH of 32.
- Expressed the output width in plain English.
- Removed immediate output update requirements.
- Removed redundant descriptions and reference implementation commentary.

## 3. Final Status and Evidence

- Original NSE findings: 31
- Findings addressed automatically: 21
- Findings addressed manually: 10
- Unresolved findings: 0
- Human review status: Approved
- Reference files: `header.v`, `unopt.v`.
- RTL evidence: DATA_WIDTH defaults to 32; the output width is the base-2 logarithm of DATA_WIDTH rounded up plus one bit; combinational logic isolates the least significant set bit and determines its index; an all-zero input produces DATA_WIDTH.
- Verification method: Static RTL inspection.
