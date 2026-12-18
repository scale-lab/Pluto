# easy_one_hot_encoding_detector_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,5 +1,29 @@
-One-hot values have a single bit that is a 1 with all other bits being 0. Output a 1 if the input (din) is a one-hot value, and output a 0 otherwise.
+Specification for One-Hot Detection Module
 
-Input and Output Signals
-din - Input value
-onehot - 1 if the input is a one-hot value and 0 otherwise
+Overview:
+One-hot values are defined as binary vectors where exactly one bit is set to 1 and all other bits are set to 0. This module detects whether an input vector 'din' is one-hot and outputs a corresponding signal 'onehot'.
+
+Parameters:
+- DATA_WIDTH: Integer parameter specifying the width of the input vector 'din'. Defaults to 32.
+
+Input and Output Signals:
+- din: Input value, a packed logic vector of width DATA_WIDTH (default 32 bits). It is treated as a purely combinational input without clock or reset dependencies. The input is assumed to be a logic vector; however, if any bits contain unknown (X) or high-impedance (Z) states, the output behavior is defined below.
+
+- onehot: Output logic signal, declared explicitly as a 1-bit signal. It is asserted (1) if and only if exactly one bit in 'din' is set to 1 and all other bits are 0. It is deasserted (0) otherwise. The output is purely combinational and updates immediately with changes in 'din'.
+
+Functional Behavior:
+- The module counts the number of bits set to 1 in the input vector 'din'.
+- If the count of bits set to 1 is exactly one, then 'onehot' is asserted (1).
+- If the input 'din' is all zeros (no bits set) or has more than one bit set, then 'onehot' is deasserted (0).
+- If the input 'din' contains any unknown (X) or high-impedance (Z) bits, the output 'onehot' shall be 0. This ensures deterministic behavior in 4-state simulation environments.
+
+Timing and Interface:
+- The output 'onehot' is purely combinational with no clock, reset, enable, or valid/ready signals.
+- There is no latency or registered behavior; 'onehot' reflects the combinational evaluation of 'din' instantaneously.
+
+Summary:
+- Input 'din' is a DATA_WIDTH-bit packed logic vector (default 32 bits).
+- Output 'onehot' is a 1-bit logic signal.
+- 'onehot' = 1 if and only if exactly one bit of 'din' is 1 and all others are 0.
+- 'onehot' = 0 if 'din' is all zeros, has multiple bits set, or contains any X or Z bits.
+- The detection logic is combinational with no clock or reset dependencies.
```
