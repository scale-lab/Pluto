# medium_rtllm_fixed_point_adder_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,32 +1,65 @@
-Please act as a professional Verilog designer.
+Module: Parameterized Fixed-Point Sign-Magnitude Adder
 
-Implement a module of a parameterized fixed-point adder for arithmetic operations with fixed precision.
-         
-Input parameters:
-    Q: Number of fractional bits (precision).
-    N: Total number of bits, including integer and fractional parts.
-Input ports:
-    a [N-1:0]: First N-bit fixed-point input operand.
-    b [N-1:0]: Second N-bit fixed-point input operand.
-Output ports:
-    c [N-1:0]: N-bit output representing the result of the fixed-point addition.
+Parameters:
+- N (integer >= 2): Total number of bits in the fixed-point representation, including sign, integer, and fractional bits.
+- Q (integer, 0 <= Q <= N-1): Number of fractional bits (precision).
+
+Numeric Representation:
+- Inputs 'a' and 'b' and output 'c' are fixed-point numbers represented in sign-magnitude format.
+- The most significant bit (MSB), bit N-1, is the sign bit: 0 indicates positive, 1 indicates negative.
+- The remaining bits [N-2:0] represent the magnitude (absolute value) of the number.
+- The numeric value of an operand is interpreted as: value = (sign) * magnitude * 2^(-Q), where sign is +1 if MSB=0, -1 if MSB=1.
+- The fixed-point binary point is located between bits Q and Q-1; bit Q-1 is the least significant fractional bit.
+- When Q=0, the values are interpreted as integers with no fractional part.
+
+Port Declarations:
+- Inputs:
+  - input logic [N-1:0] a: First fixed-point operand in sign-magnitude format.
+  - input logic [N-1:0] b: Second fixed-point operand in sign-magnitude format.
+- Output:
+  - output logic [N-1:0] c: Result of fixed-point addition in sign-magnitude format.
 
 Internal Registers:
-    res [N-1:0]: N-bit register used to store the result of the addition or subtraction.
+- reg [N-1:0] res: Combinational register holding the intermediate result of addition or subtraction.
 
-Implementation:
-1. Absolute Value Addition:
-    - If the most significant bits (MSBs) of `a` and `b` are the same (both positive or both negative), their absolute values are added.
-    - The MSB of the result is set to match the MSBs of `a` and `b` (sign bit remains consistent).
+Implementation Details:
+1. Addition When Signs Are Equal:
+   - If the sign bits of 'a' and 'b' are equal (both positive or both negative), add their magnitudes (bits [N-2:0]) as unsigned values.
+   - Assign the sum to res[N-2:0].
+   - Set res[N-1] (sign bit) to the common sign bit of 'a' and 'b'.
+   - Note: Addition is performed on N-1 bits without extending to N bits; any carry-out beyond N-1 bits is discarded (truncated).
 
-2. Absolute Value Subtraction:
-    - If the MSBs of `a` and `b` are different (one is positive, the other negative), the larger absolute value is determined.
-    - If `a` is greater than `b`, the result is `a - b` and the MSB of the result is set to 0 (positive).
-    - If `b` is greater than `a`, the result is `b - a`. The MSB of the result is set according to whether the result is zero or negative.
+2. Subtraction When Signs Differ:
+   - If the sign bits differ, compare the magnitudes (bits [N-2:0]) of 'a' and 'b' as unsigned values.
+   - If magnitudes are equal, the result is zero with sign bit 0 (positive zero).
+   - If |a| > |b|:
+     - Compute res[N-2:0] = |a| - |b|.
+     - Set res[N-1] = sign bit of 'a'.
+   - Else if |b| > |a|:
+     - Compute res[N-2:0] = |b| - |a|.
+     - Set res[N-1] = sign bit of 'b'.
 
-3. Precision:
-    - The operands `a` and `b` consist of integer and fractional parts, with the fractional part determined by parameter `Q`.
-    - The precision is consistent across both inputs and the output to ensure accurate fixed-point arithmetic.
+3. Output Assignment:
+   - The output 'c' is continuously assigned the value of 'res' (assign c = res;), ensuring the output reflects the computed result.
 
-4. Overflow Handling:
-    - Overflow is managed internally by observing the MSB to ensure the result fits within the N-bit range.
+4. Timing and Behavior:
+   - The addition and subtraction operations are combinational and performed whenever inputs 'a' or 'b' change.
+   - There is no clock, reset, or enable signal; 'res' and 'c' update immediately with input changes.
+
+5. Parameter Constraints:
+   - N must be an integer >= 2 to accommodate the sign bit and at least one magnitude bit.
+   - Q must be an integer satisfying 0 <= Q <= N-1.
+
+6. Overflow Handling:
+   - Overflow is implicitly managed by truncating the magnitude addition to N-1 bits.
+   - No explicit overflow flag, saturation, or wrap-around is implemented.
+   - The sign bit is assigned as per the operands and result magnitude.
+
+7. Zero Representation:
+   - Zero is represented as all zero magnitude bits with sign bit 0 (positive zero).
+   - Negative zero is not supported; subtraction resulting in zero sets sign bit to 0.
+
+8. Numeric Interpretation:
+   - The fixed-point value represented by 'c' is the sum of 'a' and 'b' interpreted as sign-magnitude fixed-point numbers with Q fractional bits.
+
+This specification aligns with the RTL implementation in unopt.v lines 7-55, which implements sign-magnitude fixed-point addition by adding or subtracting magnitudes based on sign bits, setting the sign bit accordingly, and assigning the result combinationally to output 'c'.
```
