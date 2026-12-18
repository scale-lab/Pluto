# medium_rtllm_fsm_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,16 +1,28 @@
-Please act as a professional verilog designer.
+Implement a Mealy finite state machine (FSM) detection circuit that detects the input sequence 1, 0, 0, 1, 1 on a single-bit input signal IN. The FSM operates synchronously with a clock signal CLK and supports an asynchronous active-high reset signal RST. The FSM continuously samples the input IN on the rising edge of CLK and detects overlapping occurrences of the sequence 10011, asserting the output MATCH accordingly.
 
-Implement a Mealy FSM detection circuit that detects a single-bit input IN. When the input is 10011, output MATCH is 1, and MATCH is 0 in other cases. Support for continuous input and loop detection. 
+Input ports:
+    IN: 1-bit input signal sampled synchronously on the rising edge of CLK.
+    CLK: Clock input signal, rising edge triggered.
+    RST: 1-bit asynchronous active-high reset input.
+Output ports:
+    MATCH: 1-bit output signal indicating detection of the sequence 10011.
 
-          
-Input ports:
-    IN: Input signal to the FSM.
-    CLK: Clock signal used for synchronous operation.
-    RST: Reset signal to initialize the FSM.
-Output ports:
-    MATCH: Output signal indicating a match condition based on the FSM state.
+Implementation details:
+- The FSM state register updates on the positive edge of CLK or asynchronously resets on the positive edge of RST.
+- When RST is asserted (high), the FSM state is asynchronously reset to the initial state s0, and MATCH is set to 0.
+- The FSM detects the sequence 1, 0, 0, 1, 1 over five consecutive clock cycles, where each bit corresponds to the value of IN sampled at successive rising edges of CLK.
+- The FSM supports continuous input and overlapping detection: after detecting the sequence 10011 and asserting MATCH, the FSM transitions to the state corresponding to the longest suffix of the matched sequence that is also a prefix of the sequence (specifically, the state after input '1'), enabling detection of overlapping sequences.
+- On partial-match mismatches, the FSM falls back to the longest proper prefix of the pattern matched so far, ensuring continuous and overlapping detection.
+- The MATCH output is a combinational Mealy output derived from the current FSM state and the input IN. MATCH is asserted (set to 1) combinationally when the FSM is in the state representing having matched the first four bits (state s4) and the input IN is 1, indicating detection of the full sequence.
+- MATCH is deasserted (set to 0) in all other cases, including during reset.
+- MATCH is asserted synchronously with the clock cycle in which the last bit of the sequence is sampled (i.e., at the 5th and 9th clock cycles for the example input sequence 1,0,0,1,1,0,0,1,1).
+- The FSM state machine uses defined states s0 through s5 to track progress through the sequence, with transitions defined to handle input bits and fallback on mismatches appropriately.
 
-Implementation:
-The module implements an FSM detection.
-On every change in the input signal (IN) or positive edge of CLK or RST, if RST is active, the output signal MATCH is set to 0.
-If the sequence of inputs IN is 1, 0, 0, 1, 1, the MATCH signal is 1 at the same time as the last occurrence of IN=1. If the sequence of inputs IN is 1, 0, 0, 1, 1, 0, 0, 1, 1, the MATCH signal becomes 1 at the fifth and ninth of IN; otherwise, it is set to 0.
+Timing and behavior clarifications:
+- Input IN is sampled only on the rising edge of CLK.
+- The FSM state updates synchronously on the rising edge of CLK or asynchronously on the rising edge of RST.
+- MATCH output changes combinationally based on the current state and input IN, reflecting Mealy FSM behavior with zero latency after input changes within a clock cycle.
+- MATCH is a one-clock-cycle pulse asserted only during the clock cycle when the last bit of the sequence is detected.
+- The reset signal RST is asynchronous active-high, immediately resetting FSM state and MATCH output upon assertion.
+
+This specification ensures a synchronous FSM design with asynchronous reset, combinational Mealy output MATCH, and supports continuous, overlapping detection of the sequence 10011 on the input IN sampled at CLK rising edges.
```
