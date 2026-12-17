# Specification Changes: two_read_one_write_register_file

## 1. Automated Repairs

- E001, E013, E014, E025, E026, E045, E047, E048: Clarified parameterization, register file depth, data widths, and address widths.
- E005, E006, E020, E029, E039, E050, E056: Defined entry initialization, validity tracking, and read behavior for unwritten entries.
- E007, E008, E021, E030, E031, E032, E040, E041, E052, E053: Defined enable-qualified collision detection and the collision equation.
- E009, E022, E034, E043, E055: Defined write-first forwarding for simultaneous reads and writes targeting the same address.
- E010, E023, E033, E042, E051, E054: Clarified registered collision output behavior.
- E011, E024, E035, E036: Defined synchronous active-low reset behavior and reset priority.
- E003, E019: Defined zero output for disabled read ports.
- E046, E057: Clarified supported combinations of simultaneous read and write operations.
- Introduced interface naming mismatches by renaming wad1 and wen1.
- Inconsistently described registered read timing and output latency.

## 2. Manual Repairs

- E002, E004, E015, E016, E017, E027, E028, E038, E049: Corrected read timing, rising-edge input sampling, registered output updates, and output retention.
- E018, E044: Clarified that no initial state is guaranteed before reset.
- E012: Restored the original wad1 and wen1 port names.
- E037: Defined the legal address range and binary input assumptions.
- Reorganized the specification into interface, write operation, read operations, collision detection, reset behavior, and timing sections.

## 3. Final Status and Evidence

- Original NSE findings: 57
- Findings addressed automatically: 44
- Findings addressed manually: 13
- Unresolved findings: 0
- Human review status: Approved
- Reference files: `header.v`, `unopt.v`, `opt_area.v`, `opt_delay.v`, `opt_power.v`.
- RTL evidence: Parameterized 32-entry register file, two registered read ports, one write port, entry validity tracking, write-first forwarding, enable-qualified registered collision detection, and synchronous active-low reset.
- Verification method: Static RTL inspection.
