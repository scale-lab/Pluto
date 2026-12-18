# rtllm_multi_8bit

Approved by user. Static review of original prompt and reference RTL.

No simulation or equivalence verification performed.

```diff
--- original
+++ proposed
@@ -1,19 +1 @@
-Please act as a professional Verilog designer.
-
-Implement a module of an 8-bit multiplier based on shifting and adding operations.
-
-    
-Input ports:
-    A [7:0]: First 8-bit input operand (representing a multiplicand).
-    B [7:0]: Second 8-bit input operand (representing a multiplier).
-Output ports:
-    product [15:0]: 16-bit output representing the product of the two 8-bit inputs (A * B).
-
-Implementation:
-Multiplication: The module performs multiplication of A and B using the shift-and-add method.
-- The algorithm iterates through each bit of the multiplier (B). For each bit that is set (1), the multiplicand (A) is added to the product at the corresponding shifted position.
-- The process continues until all bits of the multiplier have been processed.
-
-Shifting: After each addition, the multiplicand is logically shifted left by one bit to prepare for the next addition, simulating the traditional multiplication process.
-
-The final product is stored in the output port, which is 16 bits wide to accommodate the maximum possible product of two 8-bit numbers.
+Implement an unsigned eight-bit multiplier based on shifting and adding operations. Inputs A[7:0],B[7:0]; output product[15:0]. Compute the sum of A shifted left by i for each set bit B[i], i=0..7, with shifts and accumulation wide enough for the 16-bit result. All iterations are combinational, not clock cycles. No clock, reset, start, busy or valid port is provided.

```
