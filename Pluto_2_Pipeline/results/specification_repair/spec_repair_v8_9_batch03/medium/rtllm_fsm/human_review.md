# Human review: medium_rtllm_fsm_prompt.txt

These flags are retained even if another repair overlaps. Confirm manually before finalizing.

## E004
This describes reset handling only for an input transition. It does not state what MATCH must do when IN changes while reset is inactive, nor does it define how the FSM state transitions on that event. The required procedural behavior is incomplete.

Questions: What is the FSM state transition and MATCH output behavior on IN changes when RST is inactive?

## E013
This conflicts with the requirement to act on every IN change and on RST events. A synchronous FSM updates state only at defined clock edges; if IN changes are intended to update MATCH immediately, the design must explicitly define a registered-state/combinational-Mealy-output architecture.

Questions: Should the FSM state update only on CLK edges, or also asynchronously on IN changes?; Is MATCH output combinationally dependent on IN and state, or registered synchronously?; How should RST asynchronously or synchronously reset the FSM and MATCH?

## E019
No timing contract is given for IN relative to CLK, such as setup/hold requirements or a statement that IN is synchronous to CLK. If IN is asynchronous, directly sampling it can cause metastability and requires synchronization before use by the FSM.

Questions: Is the input signal IN synchronous to the clock CLK, or asynchronous?; If asynchronous, should synchronization registers be inserted before the FSM?; What are the setup and hold timing requirements for IN relative to CLK?

## E021
"Loop detection" is undefined and does not specify the required overlap/fallback behavior for all partial-match cases. A sequence detector needs explicit next-state behavior after mismatches and after a successful match. For example, after recognizing 10011, the final 1 is also the first bit of a possible new 10011 sequence; this retention must be explicitly required.

Questions: After detecting the sequence 10011, should the FSM immediately consider the last '1' as the start of a new potential sequence (i.e., overlapping detection)?; What is the required next-state behavior on input mismatches at each FSM state?; Should the FSM reset to the initial state or transition to an intermediate state upon mismatch?

## E025
This conflicts with the requirement to react on every IN change and on an RST edge. A synchronous detector must specify that IN is sampled at a defined CLK edge and should not use IN as an event control.

Questions: Should the FSM sample input IN only on the rising edge of CLK, or react asynchronously to any change in IN?; Is the FSM intended to be fully synchronous with respect to CLK and RST signals only?

## E028
The wording "fifth and ninth of IN" is grammatically and temporally ambiguous; it should say the fifth and ninth sampled input bits/clock cycles. The example implies an overlap in which the fifth 1 starts the next match, but the specification does not formally define this behavior for all possible overlaps and mismatch paths.

Questions: Does 'fifth and ninth of IN' refer to the fifth and ninth sampled input bits or clock cycles?; Should the FSM support overlapping matches where the last bit of one match can be the first bit of the next?; How should the FSM behave on partial mismatches or unexpected input sequences?

## E035
The overlap policy is not formally defined. The provided 100110011 example demonstrates one specific overlap, where the final 1 of the first match is reused as the first 1 of the next match, but it does not explicitly define required transitions for all partial-prefix cases. For example, the behavior after prefixes such as 1, 10, 100, and 1001 followed by a mismatch must be specified to prevent an incorrect fallback-state implementation.

Questions: What are the required FSM state transitions and fallback behavior after partial-prefix mismatches (e.g., after inputs 1, 10, 100, 1001 followed by a mismatch)?

## E038
The requested Mealy architecture conflicts with the stated sensitivity/event behavior. A conventional synchronous Mealy FSM has state registers updated on CLK and a combinational output derived from registered state and IN. It must not update state/output on arbitrary changes of IN in a clocked process.

Questions: Should the FSM be purely synchronous with state updates only on CLK edges and outputs combinationally derived from state and input?; Or should the FSM respond asynchronously to input changes as well as clock edges?

## E045
"continuous input" and "loop detection" are undefined. It is unclear whether all overlaps must be detected, whether MATCH may remain high for consecutive detections, and what fallback transitions are required after a mismatch from each partial-match state.

Questions: Should the FSM detect overlapping occurrences of the sequence (i.e., allow matches to overlap)?; Should the MATCH output remain high for multiple consecutive clock cycles if the sequence continues?; What are the required fallback transitions or state behaviors after a mismatch from partial-match states?


## Draft comments
- The specification clarifies that the FSM state updates only on the rising edge of CLK or asynchronously on the rising edge of RST, removing any asynchronous triggering on IN changes to ensure synchronous FSM behavior.
- MATCH output is defined as a combinational Mealy output derived from current state and input, which may change asynchronously within a clock cycle but state updates remain synchronous.
- Reset signal RST is asynchronous active-high, resetting FSM state and MATCH immediately upon assertion.
- The FSM supports overlapping detection by transitioning after a match to the state corresponding to the longest suffix of the matched sequence that is also a prefix, enabling continuous detection.
- Timing clarifications specify that input IN is sampled on rising CLK edges, and MATCH is asserted synchronously with the clock cycle in which the last bit of the sequence is sampled.
- The phrase 'fifth and ninth of IN' is clarified to mean the 5th and 9th sampled bits (clock cycles) of IN, with MATCH asserted as a one-clock-cycle pulse at those cycles.
- No ambiguity remains about signal widths; all signals are 1-bit wide.
- The specification preserves the original intent and requirements while resolving all identified ambiguities and invalid event models.
- Some findings related to human review questions remain unaddressed due to lack of explicit user input, but the specification aligns with the RTL evidence provided.
- Potential issues such as metastability of asynchronous inputs are not addressed here and assumed handled externally or by design constraints.
