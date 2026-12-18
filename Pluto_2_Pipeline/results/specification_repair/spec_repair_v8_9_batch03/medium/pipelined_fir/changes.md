# medium_pipelined_fir_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,8 +1,42 @@
-Implement a 4-tap pipelined FIR filter with 8-bit coefficients and 8-bit input data. 
+Implement a 4-tap pipelined FIR filter with 8-bit signed coefficients and 8-bit signed input data.
 
 Input and Output Signals:
 
-clk - Primary system clock signal (positive edge triggered for synchronous filter operation, frequency-independent design)
-rst - Synchronous reset signal (active high logic, forces complete filter state initialization to zero)
-x - 8-bit input signal sample stream (continuous sample sequence for real-time filtering applications)
-y - Registered 16-bit filtered output signal (extended precision with one clock cycle latency for pipelined operation)
+- clk: Primary system clock signal, positive edge triggered for synchronous filter operation.
+- rst: Synchronous reset signal, active high logic, which forces complete filter state initialization to zero.
+- x: 8-bit signed input signal sample stream, representing continuous sample sequence for real-time filtering applications.
+- y: Registered 16-bit signed filtered output signal, updated synchronously on the positive edge of clk with one clock cycle latency from input to output after the pipeline delay line.
+
+Filter Architecture and Operation:
+
+- The FIR filter implements the equation:
+  y[n] = h0*x[n] + h1*x[n-1] + h2*x[n-2] + h3*x[n-3]
+  where h0, h1, h2, and h3 are signed 8-bit coefficients with values 2, 3, 1, and 4 respectively.
+
+- The input samples are delayed through a 3-stage input pipeline consisting of registers x1, x2, and x3, each 8 bits wide, updated on the positive edge of clk with synchronous reset clearing them to zero.
+
+- At each clock cycle, the current input sample x and the delayed samples x1, x2, x3 are multiplied by their corresponding coefficients h0, h1, h2, h3 respectively.
+
+- The multiplication and addition are performed combinationally within the clock cycle, and the sum of the four signed 16-bit products is assigned to the registered 16-bit output y on the positive edge of clk.
+
+- The output y register captures the lower 16 bits of the sum of products without explicit truncation, saturation, rounding, or overflow protection; thus, the output may wrap around on overflow according to two's complement arithmetic.
+
+- The synchronous reset rst clears all pipeline registers (x1, x2, x3) and the output y to zero.
+
+- The filter uses a direct form FIR architecture with a 4-stage pipeline for input samples and one clock cycle latency for output.
+
+- Coefficients are signed 8-bit parameters with fixed values h0=2, h1=3, h2=1, h3=4.
+
+- The design is frequency-independent and operates correctly on any clk frequency, assuming timing constraints are met.
+
+Notes and Assumptions:
+
+- The 16-bit output width is insufficient to represent the full-precision sum of four 8-bit by 8-bit signed products (which may require up to 18 bits). The design does not implement overflow handling; output wraps on overflow.
+
+- The pipeline registers are only on the input delay line and the output y; multiplier outputs and adder stages are combinational within the clock cycle.
+
+- The latency from input sample arrival to output y update is one clock cycle after the input delay pipeline.
+
+- All internal states and output are synchronously reset to zero on rst assertion.
+
+This specification fully defines the pipeline stage register placement, latency, FIR equation and tap ordering, coefficient values, signedness, output width and overflow behavior, reset behavior, and architecture form consistent with the provided RTL implementation.
```
