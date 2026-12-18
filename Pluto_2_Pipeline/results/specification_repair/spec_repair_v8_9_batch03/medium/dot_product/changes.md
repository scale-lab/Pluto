# medium_dot_product_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,13 +1,57 @@
-In this question, implement a module that produces the dot product (scalar product) of two equal-length, single dimensional vectors, A = [a1, a2, a3] and B = [b1, b2, b3].  The module has one 8-bit port, din, that is used for entering the input sequences of numbers.  It also has two outputs, run, and dout, which return computation status and dot product of the inputs, respectively.
+Module Description:
+Implement a synchronous hardware module that computes the dot product of two fixed-length, single-dimensional unsigned 8-bit vectors A and B, each containing exactly three elements: A = [a1, a2, a3] and B = [b1, b2, b3]. The module accepts input elements sequentially via a single 8-bit input port 'din' in the order: a1, a2, a3, b1, b2, b3, one element per clock cycle.
 
-Assume the sequence is read in the following order: a1, a2, a3, b1, b2, b3.  A counter can be used to keep track of the sequence of numbers.  Once the 6th number has been registered, output run is asserted, and output dout returns a scalar 18-b unsigned number corresponding to the dot product of the inputs.  In the next cycles, run is de-asserted whereas dout sustains its previous valid value til the next six numbers of input vectors A and B are entered.  At any rising edge of clk, if resetn is logic low, then zero is written to the module's internal registers.  When resetn transitions back from zero to one, run is asserted and dout is produces zero as A · B = 0.
+Interface:
+- Inputs:
+  - din: 8-bit unsigned input port for entering vector elements.
+  - clk: Clock input signal.
+  - resetn: Synchronous active-low reset input signal.
+- Outputs:
+  - dout: 18-bit unsigned output port representing the dot product result, computed as dout = a1*b1 + a2*b2 + a3*b3.
+  - run: Single-bit output signal indicating the availability of a new valid dot product result or reset status.
 
-Input and Output Signals
-din - 8-bit unsigned data input word
-clk - Clock signal
-resetn - Synchronous, active low, reset signal
-dout - Output word corresponding to a dot b operation
-run - Single-bit output signal to indicate a new dot product operation
-Output signals during reset
-dout - 0
-run - 1
+Operation:
+- Input Sampling:
+  - On every rising edge of clk when resetn is asserted (logic high), the module samples the input 'din' and stores it sequentially into an internal memory array indexed by a 3-bit counter 'cnt' ranging from 0 to 5.
+  - The input sequence order is strictly a1, a2, a3, b1, b2, b3, corresponding to cnt values 0 through 5 respectively.
+  - There is no input-valid, enable, or framing signal; thus, 'din' must be valid and consumed on every rising clock edge when resetn is high.
+
+- Dot Product Computation:
+  - When the counter 'cnt' reaches 5 (indicating the sixth input b3 has been sampled), the module computes the dot product synchronously on that same rising clock edge.
+  - Each multiplication is performed as unsigned 8-bit by 8-bit, producing a 16-bit unsigned product.
+  - Each 16-bit product is zero-extended to 18 bits before accumulation.
+  - The sum of the three 18-bit extended products is accumulated in an 18-bit unsigned register without truncation or signed extension.
+  - The computed 18-bit dot product is output on 'dout' simultaneously with asserting 'run'.
+
+- Output Signals:
+  - 'run' is asserted (logic high) for exactly one clock cycle immediately on the rising edge of clk that captures the sixth input and computes the dot product.
+  - In all other cycles during normal operation, 'run' is de-asserted (logic low).
+  - 'dout' holds the last computed dot product value stable during all cycles except when updated on the sixth input capture.
+
+- Counter Behavior:
+  - The 3-bit counter 'cnt' increments by 1 on each rising clock edge when resetn is high.
+  - When 'cnt' reaches 5, after computing the dot product and asserting 'run', 'cnt' resets to 0 to begin capturing the next vector pair.
+  - Thus, the first input of the next vector pair is accepted immediately on the clock cycle following the sixth input capture.
+
+- Reset Behavior:
+  - The reset signal 'resetn' is synchronous and active low.
+  - At any rising edge of clk where resetn is low, all internal registers including the input counter, input memory, and output register 'dout' are synchronously cleared to zero.
+  - The output 'run' is synchronously set to logic high (1) during all clock cycles when resetn is low.
+  - This 'run' assertion during reset indicates the module is in reset state and does not represent a valid dot product computation.
+  - Upon the first rising clock edge after resetn transitions from low to high, 'run' is de-asserted (logic low), and the module begins accepting inputs starting with a1 at cnt=0.
+  - 'dout' outputs zero during reset and holds zero until the first dot product is computed after six inputs.
+
+- Timing Summary:
+  - Inputs are sampled on every rising edge of clk when resetn is high.
+  - The dot product result and 'run' signal update synchronously on the same rising edge that captures the sixth input (b3).
+  - 'run' pulses high for one clock cycle to indicate a new valid dot product result.
+  - Between computations, 'run' is low and 'dout' holds the last computed value.
+  - During reset, 'run' is continuously high and 'dout' is zero.
+
+- Additional Notes:
+  - The module supports only fixed-length vectors of length three; no parameterization for other lengths is provided.
+  - There is no input-valid or framing signal; continuous input data on 'din' is required for correct operation.
+  - The module assumes no idle cycles or gaps in input data when resetn is high.
+
+Summary:
+This module synchronously computes the dot product of two 3-element unsigned 8-bit vectors input sequentially via a single 8-bit port. It uses a 3-bit counter to track input sequence positions, computes the dot product on the clock cycle that captures the last input, asserts a one-cycle 'run' pulse to indicate valid output, and holds the output stable otherwise. The reset is synchronous active low, clearing internal state and asserting 'run' during reset to indicate reset status. The design requires continuous valid input data without gating or framing signals.
```
