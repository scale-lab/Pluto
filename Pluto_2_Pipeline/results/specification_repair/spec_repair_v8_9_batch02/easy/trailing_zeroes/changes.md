# easy_trailing_zeroes_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,5 +1,45 @@
-Find the number of trailing 0s in the binary representation of the input (din). If the input value is all 0s, the number of trailing 0s is the data width (DATA_WIDTH)
+Specification: Trailing Zero Count in Binary Input
 
-Input and Output Signals:
-din - Parameterized input data vector representing the binary value for trailing zero analysis (width: DATA_WIDTH bits, operational range: 0 to 2^DATA_WIDTH - 1)
-dout - Logarithmically sized output counter representing the number of consecutive trailing zero bits (width: $clog2(DATA_WIDTH)+1 bits, operational range: 0 to DATA_WIDTH)
+Parameter:
+- DATA_WIDTH: Positive integer parameter specifying the width of the input data vector. Constraint: DATA_WIDTH >= 1.
+
+Function:
+- Compute the number of consecutive trailing zero bits in the binary representation of the input vector 'din'.
+- Trailing zeros are defined as consecutive zero bits starting from the least-significant bit (LSB) din[0] and counting upward toward the most-significant bit (MSB) din[DATA_WIDTH-1].
+- If the input value is all zeros, the number of trailing zeros is equal to DATA_WIDTH.
+
+Input Signal:
+- din: An unsigned packed vector of width DATA_WIDTH bits, representing the binary value to analyze for trailing zeros.
+  - Bit indexing: din[0] is the least-significant bit.
+  - Operational range: 0 to 2^DATA_WIDTH - 1.
+  - The input may contain unknown (X) or high-impedance (Z) bits; these propagate through the computation and may cause the output to be unknown accordingly.
+
+Output Signal:
+- dout: An unsigned binary vector representing the count of consecutive trailing zero bits in 'din'.
+  - Width: ceil(log2(DATA_WIDTH + 1)) bits, sufficient to represent all values from 0 through DATA_WIDTH inclusive.
+  - Operational range: 0 to DATA_WIDTH.
+  - Encoding: unsigned binary count.
+
+Timing and Behavior:
+- The output 'dout' is a purely combinational function of the input 'din'.
+- There is no clock, reset, or enable signal involved.
+- 'dout' updates immediately with changes in 'din' after combinational propagation delay.
+- Transient glitches on 'dout' during input transitions are acceptable.
+
+Special Cases:
+- If 'din' is all zeros, 'dout' equals DATA_WIDTH.
+- If the least significant bit din[0] is set (1), 'dout' is zero.
+- Otherwise, 'dout' is the index of the least significant set bit in 'din'.
+
+Handling of Non-2-State Inputs:
+- If 'din' contains any unknown (X) or high-impedance (Z) bits, these propagate through the computation and may cause 'dout' to be unknown (X).
+- The design does not treat X or Z bits as zeros or ones explicitly.
+
+Summary:
+- This specification defines a combinational trailing zero count function on an unsigned input vector 'din' of parameterized width DATA_WIDTH >= 1.
+- The output 'dout' is an unsigned binary count of trailing zeros, with minimal width ceil(log2(DATA_WIDTH + 1)) bits.
+- Bit indexing and scan direction are explicitly defined from LSB din[0] to MSB din[DATA_WIDTH-1].
+- Timing behavior is combinational with immediate update and no clock or reset.
+- Unknown or high-impedance input bits propagate to the output as unknown.
+
+This specification is consistent with the provided RTL implementation and ensures unambiguous interpretation and implementation across hardware description languages and tools.
```
