# easy_multiplier_sel_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,9 +1,20 @@
-Design a multiplier module that can perform multiplication operations on two different pairs of 8-bit operands (a1×b1 or a2×b2) based on a selection signal, where only one multiplication can be performed per clock cycle. The module should output a 16-bit result that represents the product of the selected operand pair.
+Design a multiplier module that performs multiplication operations on two different pairs of 8-bit unsigned operands (a1×b1 or a2×b2) based on a 1-bit selection signal 'sel'. Only one multiplication operation can be performed per clock cycle. The module outputs a 16-bit registered result representing the product of the selected operand pair.
 
 Input Signals:
-clk - Primary system clock signal (positive edge triggered for synchronous multiplication operations, frequency-independent design)
-sel - Selection control signal (1-bit binary input, determines which operand pair to multiply: 0 selects a2×b2, 1 selects a1×b1)
-a1 - First operand of the first multiplication pair (8-bit unsigned integer, operational range: 0 to 255)
-b1 - Second operand of the first multiplication pair (8-bit unsigned integer, operational range: 0 to 255)
-a2 - First operand of the second multiplication pair (8-bit unsigned integer, operational range: 0 to 255)
-b2 - Second operand of the second multiplication pair (8-bit unsigned integer, operational range: 0 to 255)
+- clk: Primary system clock signal, positive edge triggered, used for synchronous multiplication operations. The design is frequency-independent.
+- sel: Selection control signal (1-bit unsigned). When sel=1, the module multiplies a1 and b1; when sel=0, it multiplies a2 and b2.
+- a1: First operand of the first multiplication pair, 8-bit unsigned integer (0 to 255).
+- b1: Second operand of the first multiplication pair, 8-bit unsigned integer (0 to 255).
+- a2: First operand of the second multiplication pair, 8-bit unsigned integer (0 to 255).
+- b2: Second operand of the second multiplication pair, 8-bit unsigned integer (0 to 255).
+
+Output Signal:
+- result: 16-bit unsigned output register that holds the product of the selected operand pair. The 'result' signal updates synchronously on the positive edge of 'clk' with the product of the selected operands (a1*b1 if sel=1, else a2*b2). The output holds its value stable between clock cycles.
+
+Additional Details:
+- The 'result' register has no reset or initialization requirement. Its value before the first active clock edge is undefined and may be considered invalid.
+- There is no valid indication signal accompanying the 'result' output; consumers must assume the output is valid only after the first clock edge.
+- No reset input or reset behavior is implemented or required for this module.
+- The output 'result' is unsigned and reflects the full 16-bit product of the selected 8-bit operands.
+
+This specification ensures a synchronous registered output with clearly defined input and output signal attributes, including the absence of reset and valid signals, consistent with the provided RTL evidence.
```
