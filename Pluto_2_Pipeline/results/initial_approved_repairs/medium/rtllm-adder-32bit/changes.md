# rtllm-adder-32bit

Approved by user. Static review of original prompt and reference RTL.

No simulation or equivalence verification performed.

```diff
--- original
+++ proposed
@@ -11,4 +11,5 @@
     C32: Carry-out output.
 
 Implementation:
-The top module adder_32bit consists of several instances of the 16 bit CLA block you design.
+The top module using the supplied interface consists of several instances of the 16 bit CLA block you design.
+The lower CLA block has carry-in fixed to zero; no external carry-in port exists. C32 is the unsigned carry-out.

```
