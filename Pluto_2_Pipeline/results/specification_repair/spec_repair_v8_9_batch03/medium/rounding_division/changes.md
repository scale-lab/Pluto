# medium_rounding_division_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,5 +1,49 @@
-Divide an input number by a power of two and round the result to the nearest integer. The power of two is calculated using 2DIV_LOG2 where DIV_LOG2 is a module parameter. Remainders of 0.5 or greater should be rounded up to the nearest integer. If the output were to overflow, then the result should be saturated instead.
+Specification: Division by Power of Two with Rounding and Saturation
 
-Input and Output Signals
-din - Input number
-dout - Rounded result
+Overview:
+This module divides an unsigned input number by a power of two and rounds the result to the nearest integer. The divisor is 2 raised to the power DIV_LOG2 (i.e., 2^DIV_LOG2), where DIV_LOG2 is a module parameter. The division is implemented as a right shift by DIV_LOG2 bits.
+
+Rounding:
+- For DIV_LOG2 > 0, the remainder is determined by the lower DIV_LOG2 bits of the input.
+- The rounding threshold corresponds to the bit at position DIV_LOG2 - 1 of the input (the most significant discarded bit).
+- If this rounding bit is 1 (indicating a remainder greater than or equal to 0.5 in fixed-point terms), the truncated quotient is incremented by 1 (rounded up).
+- For DIV_LOG2 = 0, division is by 1, so no rounding is necessary; the output equals the input.
+
+Overflow and Saturation:
+- The input width IN_WIDTH is defined as OUT_WIDTH + DIV_LOG2.
+- The output width OUT_WIDTH is a module parameter.
+- The division and rounding are performed with sufficient internal precision to detect overflow caused by rounding.
+- Overflow is detected by checking the carry out bit of an intermediate sum (temp[OUT_WIDTH]).
+- If overflow occurs, the output saturates to the maximum representable unsigned value (all ones) of width OUT_WIDTH.
+
+Input and Output Signals:
+- din: Unsigned input number, a logic vector of width IN_WIDTH = OUT_WIDTH + DIV_LOG2 bits.
+- dout: Unsigned output number, a logic vector of width OUT_WIDTH bits.
+
+Implementation Details:
+- The quotient Q is obtained by right-shifting din by DIV_LOG2 bits: Q = din >> DIV_LOG2.
+- The remainder R is obtained by masking the lower DIV_LOG2 bits: R = din & ((1 << DIV_LOG2) - 1).
+- The rounding bit is the bit at position DIV_LOG2 - 1 of din.
+- The rounded result is computed as:
+  temp = Q + rounding_bit
+- If temp overflows OUT_WIDTH bits (i.e., temp[OUT_WIDTH] == 1), dout is saturated to the maximum value representable by OUT_WIDTH bits (i.e., truncated_din).
+- Otherwise, dout is assigned the lower OUT_WIDTH bits of temp.
+
+Timing and Behavior:
+- The module is purely combinational with no clock, reset, enable, or valid/ready signals.
+- The output dout updates combinationally based on the current input din.
+
+Parameter Constraints:
+- DIV_LOG2 is a non-negative integer parameter with a default value of 3.
+- DIV_LOG2 must be less than or equal to IN_WIDTH.
+- Negative or excessively large values of DIV_LOG2 are not supported and may cause undefined behavior.
+
+Numerical Encoding:
+- Both din and dout are unsigned integers represented as bit vectors.
+- The division and rounding operations use unsigned arithmetic.
+
+Handling of Unknown or High-Impedance Inputs:
+- The specification does not define behavior for unknown (X) or high-impedance (Z) values on din.
+
+Summary:
+This specification defines a combinational module that divides an unsigned input by 2^DIV_LOG2, rounds to the nearest integer using the most significant discarded bit as the rounding bit, and saturates the output to the maximum unsigned value if overflow occurs after rounding. The input and output widths are parameterized to ensure correct sizing and overflow detection.
```
