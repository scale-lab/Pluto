# medium_polynomial_6_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -6,27 +6,59 @@
 
 Parameters
 
-W (integer, default 16): data bit-width for x, a2, a1, a0.
-
+W (integer, default 16): data bit-width for x, a2, a1, a0. W must be at least 2.
 
 Inputs and Outputs Signals
+
 x : logic signed [W-1:0] — polynomial variable (two’s-complement).
 a2 : logic signed [W-1:0] — quadratic coefficient.
 a1 : logic signed [W-1:0] — linear coefficient.
 a0 : logic signed [W-1:0] — constant term.
 
-y : logic signed [2*W:0] — result of y = a2 * x^2 + a1 * x + a0 wide enough to preserve sign and accommodate two multiplies and additions under normal two’s-complement width rules
+y : logic signed [3*W-2:0] — result of y = a2 * x^2 + a1 * x + a0, wide enough to preserve sign and accommodate the full range of the polynomial result without overflow.
 
 Functional requirements
 
 For any inputs x, a2, a1, a0, the output y must equal 
-y = a2 * x^2 + a1 * x + a0
+
+    y = a2 * x^2 + a1 * x + a0
+
 after normal combinational propagation delay.
 
 The design is stateless: no clock, no reset, no internal registers required by the spec.
 
-Numerical/width rules
+Numerical and width rules
 
-All operations are signed.
+- All operations are signed two’s-complement arithmetic.
 
-Intermediate products and sums must be sign-extended so that the final y fits in 2W+1 bits (e.g., x*x has width 2W, products with coefficients are extended accordingly, and additions preserve sign).
+- Intermediate computations and widths are explicitly defined to avoid overflow or truncation:
+
+  * The intermediate value x*x is computed as a signed 2*W-bit value.
+
+  * The quadratic term a2 * x^2 is computed by sign-extending a2 from W bits to 2*W bits, then multiplying by x*x (2*W bits), producing a signed 3*W-bit product.
+
+  * The linear term a1 * x is computed as a signed 2*W-bit product.
+
+  * The constant term a0 is sign-extended from W bits to 3*W-1 bits to match the output width.
+
+  * The final sum y = (a2 * x^2) + (a1 * x) + a0 is computed as a signed 3*W-1-bit value.
+
+- The output y is declared as logic signed [3*W-2:0], which provides sufficient bits to represent the full range of the polynomial result without overflow for all valid inputs.
+
+- Sign extension must be applied explicitly before multiplication and addition to ensure correct signed arithmetic and to prevent loss of bits.
+
+- No truncation or saturation is performed; the output width is chosen to accommodate the full exact result.
+
+- The design must explicitly size all intermediate signals and operations to the widths specified above to ensure portability and correctness in Verilog/SystemVerilog implementations.
+
+Example widths for W=16:
+
+- x: signed [15:0]
+- x*x: signed [31:0]
+- a2 extended to signed [31:0]
+- a2 * x*x: signed [47:0]
+- a1 * x: signed [31:0]
+- a0 extended to signed [47:0]
+- y: signed [47:0]
+
+This specification ensures that the polynomial evaluation is exact and fully represents the mathematical result for all inputs within the specified bit-widths.
```
