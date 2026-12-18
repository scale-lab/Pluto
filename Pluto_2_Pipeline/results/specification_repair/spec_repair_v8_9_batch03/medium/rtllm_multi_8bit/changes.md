# medium_rtllm_multi_8bit_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,19 +1,43 @@
-Please act as a professional Verilog designer.
+Module: 8-bit Multiplier Using Shift-and-Add Method
 
-Implement a module of an 8-bit multiplier based on shifting and adding operations.
+Input Ports:
+- clk: Clock input signal for synchronous operation.
+- rst_n: Active-low synchronous reset signal. When asserted low, the module resets internal state and outputs.
+- start: Input signal to initiate a multiplication operation. Multiplication begins on the rising edge of clk when start is high.
+- A [7:0]: First 8-bit input operand (multiplicand). Sampled on start.
+- B [7:0]: Second 8-bit input operand (multiplier). Sampled on start.
 
-    
-Input ports:
-    A [7:0]: First 8-bit input operand (representing a multiplicand).
-    B [7:0]: Second 8-bit input operand (representing a multiplier).
-Output ports:
-    product [15:0]: 16-bit output representing the product of the two 8-bit inputs (A * B).
+Output Ports:
+- product [15:0]: 16-bit output representing the product of A and B (A * B). Valid only when valid signal is asserted.
+- valid: Output signal asserted high for one clock cycle when the multiplication operation is complete and product is valid.
+- busy: Output signal asserted high while multiplication is in progress, low otherwise.
 
-Implementation:
-Multiplication: The module performs multiplication of A and B using the shift-and-add method.
-- The algorithm iterates through each bit of the multiplier (B). For each bit that is set (1), the multiplicand (A) is added to the product at the corresponding shifted position.
-- The process continues until all bits of the multiplier have been processed.
+Operation and Behavior:
+- The module implements multiplication of two 8-bit operands using the shift-and-add algorithm.
+- Upon assertion of start (high) synchronized to clk, the module samples inputs A and B and begins processing.
+- An internal 4-bit iteration counter (0 to 7) tracks the current bit of multiplier B being processed.
+- For each bit of B (from bit 0 to bit 7), if the bit is set (1), the multiplicand A shifted left by the bit index is added to an internal product register.
+- The multiplicand is logically shifted left by one bit after each iteration to align with the current multiplier bit.
+- The multiplication process completes after processing bit 7 of B (i.e., after 8 iterations).
+- Upon completion, the product register value is transferred to the output port product, and valid is asserted high for one clock cycle.
+- The busy signal is asserted high from the start of multiplication until completion.
+- If start is asserted while a multiplication is in progress (busy is high), the new operation is ignored until the current operation completes.
+- If rst_n is asserted low, the module resets internal registers, product output to zero, and deasserts valid and busy signals.
+- The product output retains its last valid value until a new multiplication completes.
 
-Shifting: After each addition, the multiplicand is logically shifted left by one bit to prepare for the next addition, simulating the traditional multiplication process.
+Timing and Latency:
+- The multiplication operation requires 8 clock cycles after start assertion to complete.
+- valid is asserted for one clock cycle immediately after the last iteration.
 
-The final product is stored in the output port, which is 16 bits wide to accommodate the maximum possible product of two 8-bit numbers.
+Input Stability:
+- Inputs A and B are sampled only on the clock cycle when start is asserted.
+- Changes to A or B during multiplication have no effect on the ongoing operation.
+
+Summary:
+- Clocked synchronous design with start, busy, and valid signals.
+- 8-bit iteration counter for multiplier bits.
+- Product output valid only after completion.
+- Reset behavior defined.
+- Input sampling and operation initiation protocol specified.
+
+This specification ensures unambiguous control, timing, and interface behavior for the sequential 8-bit multiplier module using shift-and-add method.
```
