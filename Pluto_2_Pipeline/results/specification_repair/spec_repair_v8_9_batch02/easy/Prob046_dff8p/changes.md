# easy_Prob046_dff8p_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,12 +1,8 @@
-I would like you to implement a module with the following
-interface. All input and output ports are one bit unless otherwise
-specified.
+Implement a module with the following interface. All input and output ports are one bit unless otherwise specified.
 
  - input  clk
  - input  reset
  - input  d (8 bits)
  - output q (8 bits)
 
-Implement a module that includes 8 D flip-flops with active high
-synchronous reset. The flip-flops must be reset to 0x34 rather than zero.
-All DFFs should be triggered by the negative edge of clk.
+Implement a module that includes 8 D flip-flops with active high synchronous reset. The active high synchronous reset signal is sampled on the negative edge of clk, ensuring the reset is synchronous to the negedge clk and avoiding asynchronous reset sensitivity. The flip-flops must be reset to 8'h34 rather than zero. All DFFs should be triggered by the negative edge of clk.
```
