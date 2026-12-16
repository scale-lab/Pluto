# Specification Changes: RTLRewriter_vending_machine

## 1. Automated Repairs

- Expanded the incomplete state machine description into a complete 11-state transition table.
- Defined state-dependent sell_signal values and default state recovery.
- Clarified discount selection polarity.
- Defined unsigned discount inputs and output.
- Specified combinational discount calculation independent of the state machine.
- Clarified rising-edge state updates.
- Replaced the original 64-bit discount width with a fixed 1024-bit width rather than preserving parameterization.
- Retained an incorrect synchronous reset requirement.
- Introduced an incorrect claim that discount addition cannot overflow.
- Introduced ambiguous descriptions of concatenated discount values.

## 2. Manual Repairs

- E007, E012, E020, E034, E049, E065: Corrected reset behavior to asynchronous active-high reset.
- E010, E023, E037, E052, E068: Defined overflow handling through truncation to the output width.
- E006, E017, E019, E024, E033, E048, E059, E064: Clarified default state recovery and defined functional requirements for binary-valued inputs.
- E027, E041, E057, E071: Clarified the level-sensitive sale indication and the functional scope of the vending machine model.
- E043: Clarified rising-edge sampling of the condition input.
- Restored DATA_WIDTH and K with default values of 64 and 16, respectively.
- Defined discount input and output widths as K multiplied by DATA_WIDTH bits.
- Defined each discount as a single unsigned integer rather than a collection of concatenated values.
- Constrained DATA_WIDTH and K to positive integers.
- Explicitly defined sell_signal during reset.
- Restored the original vending machine context.
- Reformatted the state transition table for readability.
- Removed unnecessary implementation constraints and reference implementation commentary.

## 3. Final Status and Evidence

- Original NSE findings: 73
- Findings addressed automatically: 49
- Findings addressed manually: 24
- Unresolved findings: 0
- Human review status: Approved
- Reference files: `header.v`, `unopt.v`.
- RTL evidence: DATA_WIDTH defaults to 64 and K defaults to 16; parameterized discount widths; asynchronous active-high reset to S0; 11-state transition logic; state-dependent combinational sell_signal; combinational discount selection and fixed-width addition.
- Verification method: Static RTL inspection.
