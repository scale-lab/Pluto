# Specification Changes: flipflop_array

## 1. Automated Repairs

- E001: Defined synchronous read operation and registered output timing.
- E002, E009: Defined synchronous active-low reset, reset priority, and initialization of stored data and outputs.
- E003, E007, E010: Clarified error behavior and zero-valued reads from unwritten entries.
- E004, E008: Corrected spelling and specified SystemVerilog as the implementation language.
- E005: Clarified that separate validity bits are unnecessary because unwritten entries return zero following reset.
- E006: Defined write suppression when read and write requests are asserted simultaneously.
- Omitted explicit dout and error values during successful write operations.

## 2. Manual Repairs

- Restored the requirement that dout and error are cleared during successful write operations.
- Explicitly defined output and storage behavior for all four combinations of read and write enables.
- Clarified that unwritten entries and entries containing a written zero are not distinguished.
- Specified output retention between rising clock edges.
- Preserved the SystemVerilog language requirement.
- Reorganized the specification for readability without prescribing internal storage architecture.

## 3. Final Status and Evidence

- Original NSE findings: 10
- Findings addressed automatically: 10
- Findings addressed manually: 0
- Unresolved findings: 0
- Human review status: Approved
- Reference files: `header.v`, `unopt.v`.
- RTL evidence: Eight 8-bit storage entries; synchronous active-low reset; registered read and write operations; zero initialization of all entries; write suppression and error assertion during simultaneous read and write requests; output clearing during idle and successful write operations.
- Verification method: Static RTL inspection.
