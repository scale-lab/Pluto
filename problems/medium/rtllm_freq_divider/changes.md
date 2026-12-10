# rtllm_freq_divider

Approved by user. Static review of original prompt and reference RTL.

No simulation or equivalence verification performed.

```diff
--- original
+++ proposed
@@ -1,26 +1 @@
-Please act as a professional verilog designer.
-
-Implement a frequency divider that the input clock frequency of 100MHz signal, and the outputs are 3 clock frequencies: 50MHz, 10MHz, 1MHz.
-
-Input ports:
-    CLK_in: Input clock signal
-    RST: Reset signal
-
-Output ports:
-    CLK_50: Output clock signal with a frequency of CLK_in divided by 2.
-    CLK_10: Output clock signal with a frequency of CLK_in divided by 10.
-    CLK_1: Output clock signal with a frequency of CLK_in divided by 100.
-
-Implementation:
-The module uses three counters to divide the input clock frequency. 
-CLK_50 generation:
-On every positive edge of CLK_in or RST, if RST is active, CLK_50 is set to 0.
-Otherwise, CLK_50 is toggled by inverting its current value.
-CLK_10 generation:
-On every positive edge of CLK_in or RST, if RST is active, CLK_10 is set to 0, and the counter cnt_10 is reset to 0.
-If the counter cnt_10 reaches a value of 4, CLK_10 is toggled by inverting its current value, and the counter cnt_10 is reset to 0.
-Otherwise, the counter cnt_10 is incremented by 1.
-CLK_1 generation:
-On every positive edge of CLK_in or RST, if RST is active, CLK_1 is set to 0, and the counter cnt_100 is reset to 0.
-If the counter cnt_100 reaches a value of 49, CLK_1 is toggled by inverting its current value, and the counter cnt_100 is reset to 0.
-Otherwise, the counter cnt_100 is incremented by 1.
+Implement a frequency divider with single-bit inputs CLK_in,RST and outputs CLK_50,CLK_10,CLK_1. Active-high asynchronous RST clears all outputs and divider state. Following reset release, toggle CLK_50 on every rising CLK_in edge, CLK_10 on every fifth rising edge, and CLK_1 on every fiftieth rising edge. Thus the steady-state division ratios are 2,10,100, giving 50,10,1 MHz for a 100 MHz input. Each output starts low and holds between toggles. No output enable, lock or reset-complete indicator is provided. No guarantee of dedicated clock routing or synchronized reset release is implied.

```
