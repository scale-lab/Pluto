# Specification Changes: bubble_sort

## 1. Automated Repairs

- E001, E002, E014, E026, E038, E039, E050, E051: Corrected the stored word count to eight and defined the additional most significant output bit as zero padding.
- E003, E028: Clarified that input capture occurs when sortit is low and sorting uses previously captured data.
- E012, E024, E035, E061: Defined synchronous reset timing, reset priority, and initialization of storage, address counter, and output.
- E015, E029, E040, E052: Corrected the interface description to include clk.
- E037, E048: Defined BITWIDTH as a positive integer.
- Introduced contradictory output field indexing.
- Left circular capture and incomplete-vector behavior insufficiently defined.
- Introduced an unsupported guarantee that clocked use of asynchronous sortit prevents metastability.

## 2. Manual Repairs

- E004, E027, E053: Defined level-controlled sorting and rising-edge operation without requiring a one-shot request.
- E005, E018, E054: Removed unsupported metastability prevention guarantees and established input timing assumptions without introducing synchronization hardware.
- E006, E016, E017, E030, E031, E041, E042, E055: Defined eight-word storage, circular capture, overwrite behavior, initialization, and the capture requirements for a complete fresh vector.
- E007, E020, E032, E043, E056: Defined combinational sorting with registered output and clarified the one-cycle functional requirement without imposing an unsupported numerical clock-period constraint.
- E008, E009, E019, E023, E033, E044, E045, E057, E058: Defined registered output timing, retention between clock edges, zero output following capture edges, and the absence of a separate validity indicator.
- E010, E011, E021, E022, E034, E036, E046, E047, E059, E060: Corrected packed output ordering and explicitly mapped all eight sorted words to their respective output fields.
- E013, E025, E049: Corrected the output description, storage terminology, and concatenation requirements.
- Preserved the default BITWIDTH value of 3 and clarified sorted-data writeback into storage.

## 3. Final Status and Evidence

- Original NSE findings: 61
- Findings addressed automatically: 18
- Findings addressed manually: 43
- Unresolved findings: 0
- Human review status: Approved
- Reference files: `header.v`, `unopt.v`, `opt_area.v`, `opt_delay.v`, `opt_power.v`.
- RTL evidence: Eight-word storage, three-bit circular write address, synchronous active-low reset, combinational sorting, registered output, zero-padded most significant bit, and largest sorted word in the least significant data field.
- Verification method: Static RTL inspection.
