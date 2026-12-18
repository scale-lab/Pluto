# polynomial_6

Approved by user. Static review of original prompt and reference RTL.

No simulation or equivalence verification performed.

```diff
--- original
+++ proposed
@@ -1,32 +1 @@
-Design a purely combinational Verilog module that evaluates the quadratic polynomial
-
-y = a2 * x^2 + a1 * x + a0
-
-using signed two’s-complement arithmetic.
-
-Parameters
-
-W (integer, default 16): data bit-width for x, a2, a1, a0.
-
-
-Inputs and Outputs Signals
-x : logic signed [W-1:0] — polynomial variable (two’s-complement).
-a2 : logic signed [W-1:0] — quadratic coefficient.
-a1 : logic signed [W-1:0] — linear coefficient.
-a0 : logic signed [W-1:0] — constant term.
-
-y : logic signed [2*W:0] — result of y = a2 * x^2 + a1 * x + a0 wide enough to preserve sign and accommodate two multiplies and additions under normal two’s-complement width rules
-
-Functional requirements
-
-For any inputs x, a2, a1, a0, the output y must equal 
-y = a2 * x^2 + a1 * x + a0
-after normal combinational propagation delay.
-
-The design is stateless: no clock, no reset, no internal registers required by the spec.
-
-Numerical/width rules
-
-All operations are signed.
-
-Intermediate products and sums must be sign-extended so that the final y fits in 2W+1 bits (e.g., x*x has width 2W, products with coefficients are extended accordingly, and additions preserve sign).+Design a purely combinational signed two's-complement quadratic polynomial evaluator y=a2*x*x+a1*x+a0. Parameter W=16. Inputs x,a2,a1,a0 are signed [W-1:0]; y is signed [2*W:0]. Return the low 2*W+1 bits of the mathematical polynomial, interpreted as signed two's complement. Overflow wraps rather than saturates; no overflow flag. No clock or reset. Algebraically equivalent implementations are permitted.

```
