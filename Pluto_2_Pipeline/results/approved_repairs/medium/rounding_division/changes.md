# rounding_division

Approved by user. Static review of original prompt and reference RTL.

Parameter domain inferred from slice expressions; other overrides not validated.

```diff
--- original
+++ proposed
@@ -1,5 +1 @@
-Divide an input number by a power of two and round the result to the nearest integer. The power of two is calculated using 2DIV_LOG2 where DIV_LOG2 is a module parameter. Remainders of 0.5 or greater should be rounded up to the nearest integer. If the output were to overflow, then the result should be saturated instead.
-
-Input and Output Signals
-din - Input number
-dout - Rounded result
+Divide unsigned din by 2**DIV_LOG2 and round to nearest integer, ties upward, saturating at the maximum unsigned output value. Parameters DIV_LOG2=3, OUT_WIDTH=32, IN_WIDTH=OUT_WIDTH+DIV_LOG2. Inputs din[IN_WIDTH-1:0], output dout[OUT_WIDTH-1:0]. For the supported width relationship IN_WIDTH=OUT_WIDTH+DIV_LOG2, with DIV_LOG2>=1 and OUT_WIDTH>=1, compute q=floor(din/2**DIV_LOG2), add one if din[DIV_LOG2-1] is set, and saturate at 2**OUT_WIDTH-1. Combinational, no clock or reset. Other width relationships are not guaranteed to implement mathematical saturation.

```
