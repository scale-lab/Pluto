# hard_gray_code_counter_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,4 +1,4 @@
-Build a circuit that generates an 8-bit Gray code sequence starting from 0 on the output (dout).
+Build a circuit that generates an 8-bit Gray code sequence starting from 0 on the output (out).
 Gray code is an ordering of binary numbers such that two successive values only have one bit difference between them. For example, a Gray code sequence for a three bit value could be:
 b000
 b001
@@ -8,15 +8,24 @@
 b111
 b101
 b100
-The Gray code sequence should use the standard encoding. In the standard encoding the least significant bit follows a repetitive pattern of 2 on, 2 off ( ... 11001100 ... ); the next digit a pattern of 4 on, 4 off ( ... 1111000011110000 ... ); the nth least significant bit a pattern of 2^n on 2^n off.
+The Gray code sequence should use the standard reflected binary Gray code encoding, where each Gray code value G is generated from the binary count B as G = B ^ (B >> 1).
+In the standard encoding, the least significant bit follows a repetitive pattern of 2 off, 2 on ( ... 01100110 ... ); the next bit a pattern of 4 off, 4 on ( ... 00001111 ... ); the nth least significant bit a pattern of 2^n off, 2^n on.
 For an 8-bit Gray code counter, the complete sequence will have 256 unique values (2^8), cycling through all possible 8-bit Gray code combinations before repeating.
-When the reset-low signal (resetn) goes to 0, the Gray code sequence should restart from 0.
+
 Input and Output Signals
 
 clk - Clock signal
-resetn - synchronous reset-low signal
+resetn - synchronous active-low reset signal
 out - 8-bit Gray code counter value [7:0]
+
+Clocking and Reset Behavior
+
+The Gray code counter updates its state and processes the synchronous reset on the rising edge (posedge) of the clk signal. Specifically, at each rising edge of clk:
+- If resetn is low (0), the output out is synchronously reset to 8'b00000000.
+- If resetn is high (1), the counter increments its internal binary count by 1 and updates the output to the corresponding Gray code value.
 
 Output signals during reset
 
-out - 8'b00000000 when resetn is active
+out - 8'b00000000 when resetn is active (low) at the rising edge of clk
+
+This specification assumes that resetn meets setup and hold timing requirements relative to clk to ensure reliable synchronous reset behavior.
```
