# Specification Changes: matrix_vector_mult

## 1. Automated Repairs

- E002, E004, E011, E012, E013, E027, E028, E029, E036, E037, E039: Defined flattened matrix and vector dimensions, row-major packing, element ordering, and output field mapping.
- E003, E005, E010, E014, E017, E018, E022, E033, E034, E038: Clarified signed arithmetic, matrix-vector multiplication, output precision, truncation, and wraparound overflow behavior.
- E016, E041: Clarified reset behavior.
- Left parameter defaults and implementation-dependent pipeline timing insufficiently defined.

## 2. Manual Repairs

- E001, E009, E019, E021, E025, E032, E043: Clarified parameter constraints, interface dimensions, and element widths without imposing conflicting parameter defaults or internal arithmetic widths.
- E007, E008, E015, E020, E023, E030, E035, E040, E042: Defined rising-edge input sampling, implementation-dependent latency, result ordering, output retention, and continuous operation without additional handshake signals.
- E006, E024, E031: Clarified synchronous reset priority, output initialization, and cancellation of pending computations.
- E026: Established unspecified behavior for unknown or high-impedance inputs.
- Preserved the original matrix-vector multiplication description and reorganized the specification for readability.

## 3. Final Status and Evidence

- Original NSE findings: 43
- Findings addressed automatically: 23
- Findings addressed manually: 20
- Unresolved findings: 0
- Human review status: Approved
- Reference files: `header.v`, `unopt.v`, `opt_area.v`, `opt_delay.v`, `opt_power.v`.
- RTL evidence: Signed element multiplication, four row-wise dot products, flattened row-major input packing, fixed-width output truncation, synchronous active-high reset, and implementation-dependent pipeline latency.
- Verification method: Static RTL inspection.
