# rtllm-radix2-div

Approved by user. Static review of original prompt and reference RTL.

Reference uses live sign, optimized delay/power save sign. Divide-by-zero behavior is not guaranteed.

```diff
--- original
+++ proposed
@@ -1,34 +1 @@
-Please act as a professional verilog designer.
-
-Implement a simplified radix-2 divider on 8-bit signed or unsigned integers. and the inputs are two 8-bit operands. The module accepts a dividend and a divisor as inputs and provides a 16-bit result containing both the quotient and the remainder. The design supports both signed and unsigned division operations.
-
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
-
-Implementation:
-
-Operation Start:
-When opn_valid is high and res_valid is low, the module saves the inputs dividend and divisor.
-Initializes the shift register SR with the absolute value of the dividend shifted left by one bit.
-Sets NEG_DIVISOR to the negated absolute value of the divisor.
-Sets the counter cnt to 1 and start_cnt to 1 to begin the division process.
-
-Division Process(If start_cnt is high, the module performs the following steps):
-If the counter cnt reaches 8 (most significant bit of cnt is set), the division is complete:
-cnt and start_cnt are cleared.
-Updates the shift register SR with the final remainder and quotient.
-Otherwise, the counter cnt is incremented, and the shift register SR is updated based on the subtraction result:
-Computes the subtraction of NEG_DIVISOR.
-Uses a multiplexer to select the appropriate result based on the carry-out.
-Updates SR by shifting left and inserting the carry-out.
-
-Result Validity:
-res_valid is managed based on the reset signal, the counter, and whether the result has been consumed.
+Implement a simplified radix-2 divider using the supplied interface. Inputs clk,rst,sign,opn_valid,res_ready (single bit), dividend[7:0], divisor[7:0]; outputs res_valid and result[15:0], remainder in upper byte and quotient in lower byte. Active-high synchronous reset aborts operation, clears result state and res_valid. Accept a request on a rising edge when idle, opn_valid=1 and res_valid=0. Capture operands; perform eight division steps on the next eight rising edges, asserting res_valid on the eighth. Hold the completed result until a rising edge with res_valid and res_ready high; no new request is accepted on that consumption edge. For nonzero divisor, sign=0 selects unsigned division; sign=1 selects signed two's-complement division with quotient truncated toward zero and remainder sign following dividend. Results are eight-bit fields; signed overflow wraps. Keep sign stable from acceptance through consumption because reference output sign correction uses the live input. No divide-by-zero or overflow status port exists; division by zero is outside the guaranteed arithmetic domain.

```
