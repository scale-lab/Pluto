# medium_rtllm-adder-32bit_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,8 +1,5 @@
-Please act as a professional verilog designer.
-
 Implement a module of a carry-lookahead 32-bit adder that uses the Carry-Lookahead Adder (CLA) architecture.
 
-             
 Input ports:
     A[32:1]: 32-bit input operand A.
     B[32:1]: 32-bit input operand B.
@@ -11,4 +8,9 @@
     C32: Carry-out output.
 
 Implementation:
-The top module adder_32bit consists of several instances of the 16 bit CLA block you design.
+The top module adder_32bit (named 'unopt_model' in RTL) consists of two instances of the 16-bit CLA block (CLA_16) you design.
+The lower 16-bit CLA block receives an implicit carry-in fixed to 0 internally; there is no external carry-in input port.
+The upper 16-bit CLA block receives the carry-out from the lower block as its carry-in.
+The carry-out C32 is the carry-out from the upper 16-bit CLA block.
+
+Note: This 32-bit adder module implements addition of inputs A and B with an implicit carry-in of zero. There is no external carry-in input port exposed in the interface.
```
