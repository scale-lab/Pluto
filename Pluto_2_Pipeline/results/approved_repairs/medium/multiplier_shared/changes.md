# multiplier_shared

Approved by user. Static review of original prompt and reference RTL.

No simulation or equivalence verification performed.

```diff
--- original
+++ proposed
@@ -14,4 +14,6 @@
 2'b10: Multiply in1 × in3
 2'b11: Multiply in2 × in4
 
-result - Output word containing the multiplication result [2*DATA_WIDTH-1:0]+result - Output word containing the multiplication result [2*DATA_WIDTH-1:0]
+
+On each rising clk edge, rst high clears result to zero; otherwise result becomes the unsigned selected product of operands sampled at that edge. No valid or enable port is provided.

```
