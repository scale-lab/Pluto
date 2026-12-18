# easy_Prob063_review2015_shiftcount_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,18 +1,23 @@
-I would like you to implement a module with the following
-interface. All input and output ports are one bit unless otherwise
-specified.
+Module Interface:
+- input clk (1 bit): Clock signal, positive edge triggered.
+- input shift_ena (1 bit): Shift enable signal. When high, the module shifts in data.
+- input count_ena (1 bit): Count enable signal. When high, the module decrements the stored value.
+- input data (1 bit): Serial data input, shifted in as the most significant bit when shift_ena is high.
+- input reset (1 bit): Active-high synchronous reset signal. When asserted, the shift register is reset to a defined initial value.
+- output q (4 bits): Current value of the 4-bit shift register/counter.
 
- - input  clk
- - input  shift_ena
- - input  count_ena
- - input  data
- - output q (4 bits)
+Functional Description:
+The module implements a 4-bit shift register that also functions as a down counter.
+- On the positive edge of clk:
+  - If reset is asserted (high), q is synchronously reset to 4'b0000.
+  - Else if shift_ena is high (and count_ena is low), the register shifts left by one bit, shifting in the input data at the most significant bit (q[3]).
+  - Else if count_ena is high (and shift_ena is low), the register decrements its current value by 1.
+  - If both shift_ena and count_ena are high simultaneously, behavior is undefined (no priority specified).
 
-The module should implement a four-bit shift register that also acts as a
-down counter. Data is shifted in most-significant-bit first when
-shift_ena is 1. The number currently in the shift register is decremented
-when count_ena is 1. Since the full system doesn't ever use shift_ena and
-count_ena together, it does not matter what your circuit does if both
-control inputs are 1 (this mainly means that it doesn't matter which case
-gets higher priority). Assume all sequential logic is triggered on the
-positive edge of the clock.
+Notes:
+- The reset is synchronous and active-high.
+- The initial value after reset is 4'b0000.
+- The module assumes that shift_ena and count_ena are never asserted simultaneously in normal operation.
+- The output q reflects the current state of the shift register/counter.
+
+This specification ensures deterministic startup behavior and defined state after reset, addressing unknown or undefined states at power-up or simulation start.
```
