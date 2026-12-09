# Specification Changes: Basic ALU

## Identified errors
28 NSE findings concern widths, signedness, arithmetic truncation, bitwise semantics, timing, and HDL interface.

## Corrections
- Define DATA_WIDTH (default 32), unsigned equal-width ports, and the provided SystemVerilog interface.
- Specify modular addition and subtraction without flags or saturation.
- Clarify bitwise operations and combinational behavior.
- Describe standard four-state declarations and operator semantics.

## Manual review
Removed the generated two-state restriction and immediate-update wording. Resolved E010 and E022 using the fixed-width sum in unopt.v; resolved E014 using the opt_model interface in header.v. Preserved the original introductory text where possible.

## RTL compatibility and limitations
Static inspection of header.v and unopt.v supports the corrections. No simulation or formal equivalence was performed; four-state equivalence across optimized variants is not established. No RTL, module header, or testbench files are to be modified.
