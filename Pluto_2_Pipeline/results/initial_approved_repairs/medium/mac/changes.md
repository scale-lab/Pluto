# mac

Approved by user. Static review of original prompt and reference RTL.

Delay-optimized RTL captures operands together and has different timing.

```diff
--- original
+++ proposed
@@ -1,18 +1 @@
-Design a hardware module that computes the dot product of two 4-element vectors. 
-The module multiplies each pair of corresponding vector elements and produces the sum of the four products as the final result. The design should be synchronous with respect to the system clock and provide a control handshake for starting a new computation and signaling when the result is valid.
-
-Input and Output Signals:
-
-clk – Primary system clock signal (positive edge triggered for synchronous operations).
-
-rst – Active-high reset signal. Resets internal state, accumulator, and output to zero.
-
-start – Control signal (1-bit binary input). When asserted high, triggers the start of a new dot product computation.
-
-A1, A2, A3, A4 – Elements of the first input vector (each W-bit unsigned integers, operational range: 0 to 2^W – 1).
-
-B1, B2, B3, B4 – Elements of the second input vector (each W-bit unsigned integers, operational range: 0 to 2^W – 1).
-
-Z – Dot product result (unsigned integer output, width = 2W + 2 bits to accommodate the sum of four W×W products).
-
-done – Status signal (1-bit binary output). Asserted high for one clock cycle when the result in Z is valid.+Compute the unsigned dot product of two four-element vectors. Parameter W=16; inputs A1..A4 and B1..B4 are W-bit unsigned, clk, rst, start single-bit; outputs Z[2*W+1:0] unsigned and done single-bit. Asynchronous active-high rst clears result, done and computation state. In the reference, a rising edge with start high while idle accepts a request (edge 0). Edges 1 through 4 sample the corresponding operand pairs and accumulate their products. Edge 5 publishes the sum to Z and asserts done for one cycle, returning to idle. Z holds otherwise. Start is ignored during processing and publication; a held start can initiate another operation at the next idle edge. Keep operands stable throughout the transaction for a consistent vector. No busy or ready port is provided.

```
