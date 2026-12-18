# easy_counting_ones_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,5 +1,38 @@
-Given an input binary value, output the number of bits that are equal to 1.
+Population Count Module Specification
 
-Input and Output Signals
-din - Input value
-dout - Number of 1's in the input value
+Overview:
+This module computes the population count (popcount) of an input binary vector, i.e., it outputs the number of bits set to logic 1 in the input vector.
+
+Parameters:
+- DATA_WIDTH (integer, default = 16): Specifies the bit width of the input vector 'din'. This parameter allows the module to be configured for different input widths.
+
+Input Signal:
+- din: An unsigned, packed logic vector of width DATA_WIDTH bits, indexed from DATA_WIDTH-1 down to 0. Each bit is sampled simultaneously as a combinational input. Bits may be 2-state (0 or 1) or 4-state (X or Z) for simulation purposes.
+
+Output Signal:
+- dout: An unsigned logic vector of width W bits, where W = max(1, ceil(log2(DATA_WIDTH + 1))). This width ensures that dout can represent all integer values from 0 up to DATA_WIDTH inclusive without overflow or truncation.
+
+Functional Behavior:
+- The output 'dout' represents the count of bits in 'din' that are exactly equal to logic 1 (1'b1).
+- Bits in 'din' that are unknown (X), high-impedance (Z), or any value other than 1'b1 are treated as zero and do not contribute to the count.
+- When 'din' has all bits set to 0, 'dout' must be 0.
+- When 'din' has all bits set to 1, 'dout' must equal DATA_WIDTH.
+- This behavior applies for all legal input values and all valid DATA_WIDTH parameter values, including zero, one, and non-power-of-two widths.
+
+Timing and Interface:
+- The output 'dout' is a purely combinational function of the input 'din'.
+- Changes in 'din' are immediately reflected in 'dout' with zero clock latency.
+- There are no clock, reset, enable, valid, ready, or handshake signals involved.
+
+Signal Types and Conventions:
+- 'din' is declared as an unsigned packed logic vector of width DATA_WIDTH.
+- 'dout' is declared as an unsigned packed logic vector of width W = max(1, ceil(log2(DATA_WIDTH + 1))).
+- Both signals are 2-state logic vectors for synthesis; 4-state values (X, Z) may appear in simulation but are treated as zero for counting.
+
+Boundary and Parameterization:
+- The module supports any DATA_WIDTH value, including zero and non-power-of-two widths.
+- For DATA_WIDTH = 0, 'din' is an empty vector and 'dout' is a 1-bit vector fixed at 0.
+- The counting logic iterates over all bits from 0 to DATA_WIDTH-1, summing the number of bits equal to 1.
+
+Summary:
+This specification defines a parameterized, combinational population count module that counts the number of bits set to 1 in an input vector 'din' of configurable width DATA_WIDTH. The output 'dout' is an unsigned integer vector wide enough to represent counts from 0 to DATA_WIDTH inclusive. The module treats unknown or high-impedance bits as zero and updates the output combinationally with zero latency relative to the input.
```
