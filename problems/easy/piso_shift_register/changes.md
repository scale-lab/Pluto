# Specification Changes: piso_shift_register

## 1. Automated Repairs

- Defined DATA_WIDTH with a default value of 32.
- Defined the input bit ordering and single-bit registered output.
- Specified rising-edge loading and shifting.
- Defined level-sensitive loading, input capture, and restart priority.
- Specified first-bit and final-bit timing and zero output following completion.
- Defined asynchronous active-low reset and clearing of stored data and output.
- Clarified that no output-valid or busy signal is provided.
- Introduced an unsupported reset-release synchronization requirement.
- Prescribed internal shift-register and bit-index counter architecture.

## 2. Manual Repairs

- E012, E023, E024, E035, E047, E058: Removed the unsupported reset-release synchronization requirement and clarified post-reset operation.
- E010, E021, E034, E045: Explicitly clarified that idle zeros cannot be distinguished from zero-valued data bits using dout alone.
- Removed requirements prescribing internal registers and counters.
- Removed physical setup/hold timing requirements.
- Removed reference implementation commentary and redundant descriptions.

## 3. Final Status and Evidence

- Original NSE findings: 59
- Findings addressed automatically: 49
- Findings addressed manually: 10
- Unresolved findings: 0
- Human review status: Approved
- Reference files: `header.v`, `unopt.v`.
- RTL evidence: DATA_WIDTH defaults to 32; asynchronous active-low reset; rising-edge level-sensitive loading; LSB-first registered output; loading priority over shifting; zero output following completion.
- Verification method: Static RTL inspection.
