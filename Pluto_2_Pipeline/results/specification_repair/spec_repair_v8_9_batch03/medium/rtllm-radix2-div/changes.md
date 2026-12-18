# medium_rtllm-radix2-div_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,34 +1,96 @@
-Please act as a professional verilog designer.
+Simplified Radix-2 Divider Specification for 8-bit Signed and Unsigned Integers
 
-Implement a simplified radix-2 divider on 8-bit signed or unsigned integers. and the inputs are two 8-bit operands. The module accepts a dividend and a divisor as inputs and provides a 16-bit result containing both the quotient and the remainder. The design supports both signed and unsigned division operations.
+Overview:
+This module implements a simplified radix-2 restoring division algorithm for 8-bit signed or unsigned integers. It accepts two 8-bit operands: a dividend and a divisor, and produces a 16-bit output containing both the quotient and remainder. The design supports both signed and unsigned division operations, with explicit sign handling and handshake protocols.
 
-Input ports:
-    clk: Clock signal used for synchronous operation.
-    rst: The reset signal to initialize or reset the module.
-    sign: 1-bit indicates if the operation is signed (1) or unsigned (0).
-    dividend: 8-bit input signal representing the dividend for division.
-    divisor: 8-bit input signal representing the divisor for division.
-    opn_valid: 1-bit indicates that a valid operation request is present.
-Output ports:
-    res_valid: 1-bit output signal indicating the result is valid and ready.
-    result: 16-bit the output containing the remainder in the upper 8 bits and the quotient in the lower 8 bits.
+Ports:
+- Inputs:
+  - clk: Clock signal for synchronous operation.
+  - rst: Active-high synchronous reset signal. When asserted high on the rising edge of clk, all internal registers and outputs are reset to zero.
+  - sign: 1-bit input indicating operation type; '1' for signed division, '0' for unsigned division.
+  - dividend: 8-bit input representing the dividend.
+  - divisor: 8-bit input representing the divisor.
+  - opn_valid: 1-bit input indicating a valid division operation request.
+  - res_ready: 1-bit input indicating that the consumer is ready to accept the division result.
 
-Implementation:
+- Outputs:
+  - res_valid: 1-bit output asserted synchronously when the division result is valid and ready. It remains asserted until res_ready is asserted by the consumer.
+  - result: 16-bit output concatenating the remainder (upper 8 bits) and quotient (lower 8 bits).
+
+Internal Registers and Signals:
+- SR (16 bits): Shift register holding partial remainder and quotient. Bits [15:8] hold the remainder, bits [7:0] hold the quotient.
+- NEG_DIVISOR (9 bits signed): Holds the two's complement negated absolute value of the divisor.
+- cnt (4 bits): Counter tracking division iterations, counts from 1 to 8 inclusive.
+- start_cnt (1 bit): Flag indicating active division process.
+- dividend_save, divisor_save (8 bits each): Registers to hold input operands sampled at operation start.
+- divident_abs (9 bits unsigned): Absolute value of dividend, extended to 9 bits to accommodate -128.
+- divisor_abs (9 bits unsigned): Absolute value of divisor, extended to 9 bits to accommodate -128.
 
 Operation Start:
-When opn_valid is high and res_valid is low, the module saves the inputs dividend and divisor.
-Initializes the shift register SR with the absolute value of the dividend shifted left by one bit.
-Sets NEG_DIVISOR to the negated absolute value of the divisor.
-Sets the counter cnt to 1 and start_cnt to 1 to begin the division process.
+- A new division operation is accepted only when the following conditions are met synchronously on the rising edge of clk:
+  - opn_valid is high.
+  - res_valid is low (previous result consumed).
+  - start_cnt is low (no division in progress).
+- Upon acceptance:
+  - dividend and divisor inputs are latched into dividend_save and divisor_save.
+  - The sign input is sampled and held for the duration of the operation.
+  - The absolute values of dividend and divisor are computed and stored in divident_abs and divisor_abs respectively, each 9 bits wide to handle edge cases (-128).
+  - SR is initialized with the absolute dividend shifted left by one bit: bits [7:1] contain divident_abs[7:0], bit 0 is zero, and bits [15:8] are cleared to zero.
+  - NEG_DIVISOR is computed as the two's complement negation of divisor_abs, stored as a signed 9-bit value.
+  - cnt is set to 1.
+  - start_cnt is set to 1 to begin the division process.
 
-Division Process(If start_cnt is high, the module performs the following steps):
-If the counter cnt reaches 8 (most significant bit of cnt is set), the division is complete:
-cnt and start_cnt are cleared.
-Updates the shift register SR with the final remainder and quotient.
-Otherwise, the counter cnt is incremented, and the shift register SR is updated based on the subtraction result:
-Computes the subtraction of NEG_DIVISOR.
-Uses a multiplexer to select the appropriate result based on the carry-out.
-Updates SR by shifting left and inserting the carry-out.
+Division Process:
+- While start_cnt is high, the module performs division iterations on each rising edge of clk.
+- Each iteration performs the following:
+  - Compute subtraction: add NEG_DIVISOR to the 9-bit remainder extended with a leading zero bit (SR[15:8] with a zero MSB), producing a 9-bit sub_result and carry-out CO.
+  - The carry-out CO indicates subtraction success (CO=1 means no borrow).
+  - A multiplexer selects mux_result: sub_result if CO=1 (successful subtraction), else the original remainder extended with zero MSB.
+  - SR is updated by shifting left and inserting bits as follows:
+    - The upper 7 bits of mux_result (mux_result[6:0]) become the new upper remainder bits (SR[15:9]).
+    - The previous quotient bits SR[7:1] are shifted left.
+    - The carry-out CO is inserted as the least significant bit of the quotient field (SR[0]).
+    - The least significant bit of SR is set to zero.
+  - cnt is incremented by 1.
+- When cnt equals 8 (after eight iterations), the division is complete:
+  - cnt and start_cnt are cleared to zero.
+  - The final subtraction and selection step is performed before packing:
+    - SR[15:8] is updated with mux_result[7:0].
+    - SR[0] is updated with CO.
 
-Result Validity:
-res_valid is managed based on the reset signal, the counter, and whether the result has been consumed.
+Result Validity and Handshake:
+- res_valid is a synchronous output signal asserted on the clock cycle when cnt reaches 8, indicating the division result is valid.
+- res_valid remains asserted until the consumer asserts res_ready.
+- When res_ready is asserted while res_valid is high, res_valid is cleared on the next clock cycle, allowing new operations to be accepted.
+- The result output remains stable and valid throughout the period res_valid is asserted.
+
+Signed Division Semantics:
+- For signed division (sign=1):
+  - The division algorithm operates on the absolute values of dividend and divisor.
+  - The quotient sign is the XOR of the dividend and divisor signs.
+  - The remainder sign matches the dividend sign.
+  - After division completes, the quotient and remainder are sign-corrected:
+    - The quotient is negated (two's complement) if the dividend and divisor signs differ.
+    - The remainder is negated if the dividend was negative.
+  - Both quotient and remainder are represented as independent 8-bit two's complement values.
+  - The 16-bit result concatenates the signed remainder (upper 8 bits) and signed quotient (lower 8 bits).
+- For unsigned division (sign=0):
+  - Quotient and remainder are output as unsigned magnitude values.
+
+Reset Behavior:
+- The reset signal rst is active-high synchronous.
+- When rst is asserted high on the rising edge of clk, all internal registers (SR, dividend_save, divisor_save, cnt, start_cnt, res_valid) are synchronously reset to zero.
+
+Division by Zero Behavior:
+- The module does not explicitly detect or handle division by zero.
+- If divisor is zero, the division process proceeds as usual using the stored divisor value and NEG_DIVISOR.
+- The output result and res_valid behavior follow the standard division process without special treatment.
+
+Counter and Widths:
+- cnt is a 4-bit register counting from 1 to 8 inclusive.
+- NEG_DIVISOR and divisor_abs are 9-bit signed and unsigned registers/wires respectively to accommodate negation of -128.
+- divident_abs is a 9-bit unsigned register/wire to accommodate absolute value of -128.
+- SR is a 16-bit register with bits [15:8] as remainder and bits [7:0] as quotient.
+
+Summary:
+This specification defines a synchronous radix-2 restoring division module with explicit handshake signals (opn_valid, res_valid, res_ready), signed and unsigned operation modes, sign correction after magnitude division, synchronous active-high reset, and defined behavior for division by zero and signed overflow cases. The division process performs exactly eight iterations controlled by a 4-bit counter, with precise data-path updates ensuring correct quotient and remainder computation.
```
