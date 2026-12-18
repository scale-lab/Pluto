# hard_int_sqrt2_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,4 +1,28 @@
-Write a Verilog module to compute the integer square root of x, where x is a signed 16-bit integer and the output y is a signed 8-bit integer.
+Module Name: IntegerSquareRoot
 
-in_0 - Signed 16-bit input representing the value for integer square root computation (operational range: -32,768 to +32,767, with negative values handled as special cases)
-out - Signed 8-bit output containing the computed integer square root value (operational range: 0 to 181 for valid positive inputs, 0 for negative inputs)
+Description:
+This module computes the integer square root of a signed 16-bit input value 'in_0'. The input 'in_0' ranges from -32,768 to +32,767. For negative inputs, the output is defined as zero. The output 'out' represents the integer square root result.
+
+Inputs:
+- in_0: signed [15:0] input representing the value for integer square root computation.
+
+Outputs:
+- out: unsigned [8:0] output containing the computed integer square root value.
+  - Operational range: 0 to 181 for valid positive inputs.
+  - For negative inputs, output is zero.
+- valid: 1-bit output signal indicating whether the output 'out' is a valid square root result (valid=1) or a special-case zero due to negative input (valid=0).
+
+Behavior:
+- For in_0 >= 0, 'out' is the integer square root of 'in_0', and 'valid' is asserted (1).
+- For in_0 < 0, 'out' is zero, and 'valid' is deasserted (0), indicating the output is a special-case result.
+
+Notes:
+- The output 'out' is declared as unsigned 9-bit to cover the full range of possible square root values (0 to 181).
+- The 'valid' signal allows consumers to distinguish between a legitimate zero result (e.g., in_0=0) and the special-case zero output for negative inputs.
+
+Interface Summary:
+- input signed [15:0] in_0
+- output unsigned [8:0] out
+- output logic valid
+
+This specification addresses the ambiguity in output interpretation for negative inputs and corrects the output bit-width to accommodate the full range of square root results.
```
