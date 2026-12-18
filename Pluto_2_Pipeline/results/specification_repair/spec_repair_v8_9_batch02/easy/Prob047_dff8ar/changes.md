# easy_Prob047_dff8ar_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,12 +1,8 @@
-I would like you to implement a module with the following
-interface. All input and output ports are one bit unless otherwise
-specified.
+Implement a Verilog module named 'dff8_async_reset' with the following interface. All input and output ports are one bit unless otherwise specified.
 
  - input  clk
  - input  areset
- - input  d      (8 bits)
- - output q      (8 bits)
+ - input  [7:0] d
+ - output reg [7:0] q
 
-The module should include 8 D flip-flops with active high asynchronous
-reset. The output should be reset to 0. All DFFs should be triggered by
-the positive edge of clk.
+The module should include 8 D flip-flops with active high asynchronous reset. The output q should be reset to 0. All DFFs should be triggered by the positive edge of clk.
```
