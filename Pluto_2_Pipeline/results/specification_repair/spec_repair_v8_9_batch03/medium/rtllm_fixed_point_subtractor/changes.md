# medium_rtllm_fixed_point_subtractor_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,33 +1,69 @@
-Please act as a professional Verilog designer.
-
-Implement a module of a fixed-point subtractor for precise arithmetic operations with fixed precision.
-
-Module name:
+Module Name:
     fixed_point_subtractor
 
-Parameterized values:
-    Q: Represents the number of fractional bits in the fixed-point representation.
-    N: Represents the total number of bits (both integer and fractional) used for inputs and outputs.
+Parameters:
+    - Q: Integer parameter representing the number of fractional bits in the fixed-point representation.
+    - N: Integer parameter representing the total number of bits (including sign, integer, and fractional bits) used for inputs and outputs.
 
-Input ports:
-    a [N-1:0]: First N-bit fixed-point input operand.
-    b [N-1:0]: Second N-bit fixed-point input operand.
+Parameter Constraints:
+    - N must be a positive integer greater than or equal to 2 (N >= 2) to provide at least one sign bit and one magnitude bit.
+    - Q must be an integer satisfying 0 <= Q < N to ensure a valid number of fractional bits less than the total width.
+    - Both N and Q must be constant integers.
 
-Output ports:
+Numeric Encoding:
+    - The fixed-point numbers 'a' and 'b' use sign-magnitude encoding.
+    - The most significant bit (bit N-1) is the sign bit: 0 indicates positive, 1 indicates negative.
+    - The remaining bits (N-2 down to 0) represent the magnitude, including integer and fractional parts.
 
-    c [N-1:0]: N-bit output representing the result of the fixed-point subtraction.
-Internal registers:
-    res [N-1:0]: N-bit register used to store the result of the subtraction operation.
+Ports:
+    - Inputs:
+        - input [N-1:0] a: First N-bit fixed-point input operand, sign-magnitude encoded.
+        - input [N-1:0] b: Second N-bit fixed-point input operand, sign-magnitude encoded.
+    - Output:
+        - output [N-1:0] c: N-bit fixed-point output representing the subtraction result, sign-magnitude encoded.
 
-Implementation:
-    Same Sign Subtraction: When the signs of a and b are the same, their fractional and integer parts are subtracted. The sign of the result will be the same as the inputs.
+Internal Registers:
+    - reg [N-1:0] res: Internal N-bit register used to store the result of the subtraction operation.
 
-Different Sign Subtraction:
-    If a is positive and b is negative, the absolute values of a and b are added. The result will have a positive sign if a is greater than b, and a negative sign otherwise.
-    If a is negative and b is positive, the same logic applies, with the result's sign depending on the relative sizes of a and b.
+Implementation Details:
+    - The module implements fixed-point subtraction using sign-magnitude arithmetic.
+    - When the sign bits of 'a' and 'b' are the same:
+        - Subtract the smaller magnitude from the larger magnitude.
+        - The sign bit of the result matches the operand with the larger magnitude.
+        - If magnitudes are equal, the result is zero with the sign bit explicitly set to 0.
+    - When the sign bits differ:
+        - Add the magnitudes of 'a' and 'b'.
+        - If 'a' is positive and 'b' is negative, the result sign bit is set to 0 (positive).
+        - If 'a' is negative and 'b' is positive, the result sign bit is set to 1 (negative).
+        - When the result magnitude is zero, the sign bit is explicitly set to 0.
+    - The subtraction and addition operations are performed on the magnitude bits (N-2:0).
+    - The sign bit is assigned explicitly based on the above logic.
+    - The output 'c' is continuously assigned the value of the internal register 'res'.
+    - The internal register 'res' is updated combinationally in an always block sensitive to inputs 'a' and 'b'.
+    - There is no clock, reset, or enable signal; the module is purely combinational.
 
-Handling Zero: 
-    When the result is zero, the sign bit is explicitly set to 0 to handle this edge case.
+Precision and Arithmetic:
+    - The parameter Q defines the number of fractional bits and thus the fixed-point format.
+    - The subtraction is performed on the magnitude bits without additional rounding, saturation, or guard bits.
+    - Overflow or underflow behavior is not explicitly handled; results wrap according to the fixed-width arithmetic of the magnitude bits.
+    - The module does not guarantee accuracy if the mathematical result exceeds the representable range.
 
-Precision: 
-    The fixed-point precision is defined by the parameters Q (fractional bits) and N (total bits). This ensures that the subtraction is performed accurately while maintaining the necessary precision for both integer and fractional parts.
+Zero Handling:
+    - When the result magnitude is zero, the sign bit is explicitly set to 0 to represent positive zero.
+    - This normalization avoids negative-zero encodings.
+
+Comparison Domain:
+    - Comparisons for determining the sign of the result are performed on the unsigned magnitude bits (a[N-2:0] and b[N-2:0]) only.
+    - The sign bits are handled separately.
+
+Example RTL Implementation Summary:
+    - Module named 'unopt_model' with parameters Q=15 and N=32 by default.
+    - Inputs and output declared as [N-1:0] vectors (unsigned), with sign-magnitude interpretation.
+    - Internal reg [N-1:0] res holds the result.
+    - assign c = res; continuously drives output.
+    - always @(a,b) block implements the subtraction logic:
+        * If a[N-1] == b[N-1], res[N-2:0] = a[N-2:0] - b[N-2:0]; res[N-1] = a[N-1];
+        * Else if a positive and b negative, res[N-2:0] = a[N-2:0] + b[N-2:0]; res[N-1] = 0 or 1 based on magnitude comparison and zero check.
+        * Else (a negative and b positive), res[N-2:0] = a[N-2:0] + b[N-2:0]; res[N-1] = 1 or 0 based on magnitude comparison and zero check.
+
+This specification explicitly defines the numeric encoding, parameter constraints, arithmetic behavior, zero handling, and structural interface consistent with the provided RTL evidence.
```
