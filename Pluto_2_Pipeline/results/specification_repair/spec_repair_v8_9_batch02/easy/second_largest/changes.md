# easy_second_largest_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,11 +1,60 @@
-Given a clocked sequence of unsigned values, output the second-largest value seen so far in the sequence. If only one value is seen, then the output (dout) should equal 0. Note that repeated values are treated as separate candidates for being the second largest value.
+Specification for Second-Largest Value Tracker Module
 
-When the reset-low signal (resetn) goes low, all previous values seen in the input sequence should no longer be considered for the calculation of the second largest value, and the output dout should restart from 0 on the next cycle.
+Overview:
+Given a clocked sequence of unsigned input values, the module outputs the second-largest value seen so far in the sequence. If only one value has been seen since the last reset, the output (dout) shall be 0. Repeated values are treated as separate candidates for the second largest value, meaning duplicates can cause the second largest value to equal the largest value.
 
-Input and Output Signals
-clk - Clock signal
-resetn - Synchronous reset-low signal
-din - Input data sequence
-dout - Second-largest value seen so far
-Output signals during reset
-dout - 0 when resetn is active
+Signal Definitions:
+- clk: Clock signal. All sampling and updates occur synchronously on the rising edge (posedge) of clk.
+- resetn: Synchronous active-low reset signal. Sampled on the rising edge of clk.
+- din: Input data sequence. Unsigned vector of width DATA_WIDTH bits (default 32). Sampled synchronously on the rising edge of clk.
+- dout: Output signal representing the second-largest value seen so far. Unsigned vector of width DATA_WIDTH bits (default 32). Updated synchronously on the rising edge of clk.
+
+Parameter:
+- DATA_WIDTH: Width of din and dout signals, defaulting to 32 bits.
+
+Behavior:
+1. Reset Behavior:
+   - When resetn is low at the rising edge of clk, the internal registers tracking the largest and second largest values are synchronously reset to 0.
+   - On the clock cycle where resetn is low, the input din sampled at that edge is ignored and does not update the internal state.
+   - The output dout is synchronously reset to 0 on the same clock edge where resetn is sampled low.
+   - While resetn remains low, dout remains 0 and internal state remains cleared.
+   - Before the first resetn assertion and sampling, dout is undefined; a reset must be sampled before normal operation.
+
+2. Input Sampling and Validity:
+   - Every clock cycle when resetn is high, the input din is considered valid and must be sampled for processing.
+   - There is no input-valid or enable signal; all cycles with resetn high are valid samples.
+
+3. Value Tracking:
+   - On each rising edge of clk when resetn is high, din is sampled and compared against the stored largest and second largest values.
+   - If din is greater than or equal to the current largest value (din >= largest), update largest to din and second largest to the previous largest value.
+   - Else if din is greater than or equal to the current second largest value (din >= second_largest), update second largest to din.
+   - Equality comparisons are treated as valid updates to ensure duplicates are handled correctly.
+
+4. Output Behavior:
+   - The output dout reflects the second largest value seen so far, updated synchronously on the rising edge of clk.
+   - dout reflects the second largest value including the current din sampled at that clock edge, but only after the clock edge (i.e., with one clock cycle latency).
+   - Before any input values have been sampled after resetn is deasserted, dout shall be 0.
+   - If only one input value has been seen since the last reset, dout remains 0.
+
+5. Duplicate Handling:
+   - Repeated values are treated as separate candidates for the second largest value.
+   - For example, if the input sequence is [X, X], then dout should output X after the second sample.
+   - Values equal to the current maximum update the second largest candidate, so the second largest value can be equal to the largest when duplicates occur.
+   - Implementations must not use strict less-than comparisons that exclude equal values from second largest consideration.
+
+6. Timing and Priority:
+   - All sampling and updates occur on the rising edge of clk.
+   - Reset has priority over input sampling on the same clock edge; if resetn is low, din is ignored.
+   - dout is updated synchronously and reflects the internal state after the clock edge.
+
+Summary:
+- din and dout are 32-bit unsigned vectors by default (parameterizable).
+- Sampling and updates occur on posedge clk.
+- resetn is synchronous active low, sampled on posedge clk.
+- On reset, internal state and dout reset to 0 synchronously.
+- din is sampled and processed every clock cycle when resetn is high.
+- dout outputs the second largest value seen so far, with one cycle latency.
+- Duplicate values are handled by using greater-than-or-equal comparisons.
+- Before any input is sampled after reset, dout is 0.
+
+This specification ensures unambiguous, cycle-accurate behavior consistent with the provided RTL implementation.
```
