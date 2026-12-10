# rtllm_fixed_point_adder

Approved by user. Static review of original prompt and reference RTL.

No simulation or equivalence verification performed.

```diff
--- original
+++ proposed
@@ -1,32 +1 @@
-Please act as a professional Verilog designer.
-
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
-
-Internal Registers:
-    res [N-1:0]: N-bit register used to store the result of the addition or subtraction.
-
-Implementation:
-1. Absolute Value Addition:
-    - If the most significant bits (MSBs) of `a` and `b` are the same (both positive or both negative), their absolute values are added.
-    - The MSB of the result is set to match the MSBs of `a` and `b` (sign bit remains consistent).
-
-2. Absolute Value Subtraction:
-    - If the MSBs of `a` and `b` are different (one is positive, the other negative), the larger absolute value is determined.
-    - If `a` is greater than `b`, the result is `a - b` and the MSB of the result is set to 0 (positive).
-    - If `b` is greater than `a`, the result is `b - a`. The MSB of the result is set according to whether the result is zero or negative.
-
-3. Precision:
-    - The operands `a` and `b` consist of integer and fractional parts, with the fractional part determined by parameter `Q`.
-    - The precision is consistent across both inputs and the output to ensure accurate fixed-point arithmetic.
-
-4. Overflow Handling:
-    - Overflow is managed internally by observing the MSB to ensure the result fits within the N-bit range.
+Implement a combinational fixed-point adder. Parameters Q=15, N=32; inputs a[N-1:0], b[N-1:0], output c[N-1:0]. Sign-magnitude encoding: MSB is sign, remaining N-1 bits unsigned magnitude scaled by 2**(-Q). Let A,B be magnitudes and sa,sb signs. If signs match, output sign sa and magnitude (A+B) modulo 2**(N-1). Otherwise subtract smaller magnitude from larger and use sign of larger operand; equal magnitudes produce positive zero. Same-sign negative zero is preserved, including magnitude wrap to zero. No saturation, overflow flag, rounding or rescaling. Q describes the binary point; it does not change the arithmetic logic.

```
