# Human review: easy_second_largest_prompt.txt

These flags are retained even if another repair overlaps. Confirm manually before finalizing.

## E009
This conflicts or is at least ambiguous with the synchronous-reset definition. "dout - 0 when resetn is active" reads as a level-sensitive requirement that dout be 0 immediately for the entire low level of resetn, whereas synchronous reset only guarantees the reset value after a qualifying clock edge. The intended reset-output timing must be resolved.

Questions: Should dout be 0 immediately when resetn is low (asynchronous reset behavior), or only after the next clock edge (synchronous reset behavior)?

## E047
The specification says values are unsigned but does not define handling of X/Z/unknown simulation values or require din to be binary-valid when sampled. Comparisons involving unknown values can produce nondeterministic verification results unless constrained.

Questions: How should the design handle unknown (X/Z) or invalid values on din during sampling and comparison?


## Draft comments
- The specification now explicitly defines the bit width of din and dout as 32 bits by default, parameterizable via DATA_WIDTH, resolving ambiguity in signal widths.
- All sampling and updates are defined to occur synchronously on the rising edge of clk, clarifying timing and reset behavior.
- Reset behavior is clarified to be synchronous active low, with reset having priority over input sampling on the same clock edge; din sampled during reset is ignored.
- Output dout is defined to be 0 immediately after the clock edge where resetn is sampled low, and remains 0 while resetn is low, resolving ambiguity about output reset timing.
- The handling of duplicate values is clarified with explicit greater-than-or-equal comparisons and examples, ensuring correct second largest value updates.
- The initial output value before any input samples after reset is explicitly defined as 0.
- Every clock cycle with resetn high is considered a valid sample; no input-valid or enable signals are assumed.
- The output dout reflects the second largest value with one clock cycle latency relative to the input sample, consistent with synchronous register updates.
- Potential ambiguity remains regarding handling of unknown or invalid din values (X/Z), which is not addressed in this specification and requires further clarification.
- The specification assumes a mandatory reset-before-use to define initial output state; behavior before first reset is undefined.
