# medium_accumulator_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,9 +1,25 @@
-
 Design a pipelined accumulator that sums a stream of 8-bit inputs over 4 clock cycles.
 
 Input and Output Signals:
 
 clk - Primary system clock signal (positive edge triggered for synchronous operation, frequency-independent design)
 rst - Synchronous reset signal (active high logic, forces complete state initialization and error recovery)
-x - Streaming 8-bit input data representing values to be accumulated (operational range: 0 to 255, continuous stream)
-out - Registered 16-bit output representing 4-sample accumulation results (updated every 4 clock cycles with extended precision)
+x - Streaming 8-bit input data representing values to be accumulated (operational range: 0 to 255). The design assumes that the input 'x' is a continuous stream sampled every clock cycle without gating or backpressure. There are no input qualification signals such as 'valid', 'enable', or 'ready'. The accumulator sums the input 'x' every clock cycle unconditionally.
+out - Registered 16-bit output representing 4-sample accumulation results (updated every 4 clock cycles with extended precision). The output 'out' is a registered 16-bit value that updates every 4 clock cycles with the accumulated sum of the last 4 input samples. Between these updates, 'out' holds its previous value unchanged. There is no separate output-valid signal; the output is valid only on cycles where the internal count reaches 3 and 'out' is updated.
+
+Behavior:
+
+- On the rising edge of 'clk', if 'rst' is asserted (high), all internal state including the accumulator, count, and output register are synchronously reset to zero.
+- During normal operation, the accumulator sums the incoming 8-bit input 'x' every clock cycle.
+- A 2-bit counter increments every clock cycle to count input samples from 0 to 3.
+- When the counter reaches 3, the accumulator output is updated with the sum of the last 4 input samples, the accumulator and counter are reset to zero, and the output register 'out' holds this accumulated sum until the next update.
+- There is no output-valid or result strobe signal; downstream logic must infer output validity based on the known update interval (every 4 clock cycles).
+
+Assumptions:
+
+- The input stream 'x' is continuous and always valid; no bubbles, stalls, or backpressure are supported.
+- The design does not include any input qualification or flow control signals.
+- The output 'out' holds its previous value between updates and is only updated every 4 clock cycles.
+- The synchronous reset 'rst' initializes all state to zero.
+
+This specification aligns with the provided RTL implementation and clarifies the behavior of input qualification and output validity.
```
