# Specification Changes: gray_code_to_binary

## 1. Automated Repairs

- Defined the binary-reflected Gray code sequence using G(k) = k XOR (k >> 1).
- Defined Gray-to-binary conversion using cumulative XOR operations.
- Specified equal-width unsigned input and output vectors parameterized by DATA_WIDTH.
- Defined the sequence origin, bit ordering, and output range.
- Specified combinational operation without clock or reset.
- Retained incorrect Gray code run-length descriptions.
- Left X/Z input behavior unspecified.

## 2. Manual Repairs

- E001–E003, E009–E011, E016–E018, E022–E024, E027, E031–E033: Removed incorrect or ambiguous bit-pattern descriptions.
- E021: Defined unknown and high-impedance input propagation through XOR operations.
- Specified the default DATA_WIDTH of 16.
- Removed the requirement for immediate output updates.
- Removed reference implementation commentary.

## 3. Final Status and Evidence

- Original NSE findings: 35
- Findings addressed automatically: 18
- Findings addressed manually: 17
- Unresolved findings: 0
- Human review status: Approved
- Reference files: `header.v`, `unopt.v`.
- RTL evidence: DATA_WIDTH defaults to 16; equal-width unsigned ports; cumulative XOR conversion through `temp[i] = ^(gray >> i)`.
- Verification method: Static RTL inspection.
