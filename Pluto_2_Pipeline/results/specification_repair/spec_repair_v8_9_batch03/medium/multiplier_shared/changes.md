# medium_multiplier_shared_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,4 +1,5 @@
 Design a multiplier circuit that performs multiplication between different pairs of inputs based on a selection signal. The circuit should support four different multiplication operations (in1×in2, in3×in4, in1×in3, in2×in4) selected via a 2-bit control signal. The design should be synchronous and support configurable data width via a parameter with a default value of 16.
+
 Input and Output Signals:
 
 clk - Clock signal for synchronous operation
@@ -15,3 +16,5 @@
 2'b11: Multiply in2 × in4
 
 result - Output word containing the multiplication result [2*DATA_WIDTH-1:0]
+
+The output 'result' is registered on the rising edge of 'clk'. On synchronous active-high reset 'rst', 'result' is cleared to zero. Otherwise, 'result' updates to the selected multiplication result based on the 'operation' input. Thus, 'result' is valid and stable one clock cycle after inputs and 'operation' are applied.
```
