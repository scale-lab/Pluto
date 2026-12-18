# hard_Prob108_rule90_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,18 +1,23 @@
-I would like you to implement a module with the following
-interface. All input and output ports are one bit unless otherwise
-specified.
+Implement a hardware module with the following interface. All input and output ports are one bit unless otherwise specified.
 
- - input  clk,
- - input  load,
- - input  data (512 bits)
- - output q    (512 bits)
+- input clk
+- input load
+- input [511:0] data
+- output reg [511:0] q
 
-The module should implement Rule 90, a one-dimensional cellular automaton
-with interesting properties. The rules are simple. There is a
-one-dimensional array of cells (on or off). At each time step, the next
-state of each cell is the XOR of the cell's two current neighbours:
+The module implements Rule 90, a one-dimensional cellular automaton with 512 cells represented by q[511:0]. At each positive edge of clk, the module updates q as follows:
+
+- If load is asserted (high), q is synchronously loaded with the input data.
+- Otherwise, each cell in q updates to the XOR of its two neighbors' current states according to Rule 90.
+
+Boundary conditions assume that the cells outside the range (q[-1] and q[512]) are zero (off).
+
+There is no reset or initialization input signal. Therefore, the initial value of q at time zero is undefined until the first load event occurs. The output register q updates synchronously on the positive edge of clk according to the above rules.
+
+Rule 90 truth table for each cell's next state:
 
   Left | Center | Right | Center's next state
+  -------------------------------------------
   1    | 1      | 1     | 0
   1    | 1      | 0     | 1
   1    | 0      | 1     | 0
@@ -22,8 +27,4 @@
   0    | 0      | 1     | 1
   0    | 0      | 0     | 0
 
-In this circuit, create a 512-cell system (q[511:0]), and advance by one
-time step each clock cycle. The load input indicates the state of the
-system should be loaded with data[511:0]. Assume the boundaries (q[-1]
-and q[512]) are both zero (off). Assume all sequential logic is triggered
-on the positive edge of the clock.
+The module advances the cellular automaton by one time step on each clock cycle when load is not asserted.
```
