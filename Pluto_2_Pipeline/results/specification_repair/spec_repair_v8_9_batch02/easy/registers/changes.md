# easy_registers_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,21 +1,35 @@
-Design a Verilog module that computes
+Design a Verilog module that computes the arithmetic expression:
 
-y=((a×b)+c)×d
+y = ((a × b) + c) × d
 
-where a, b, c, and d are unsigned 16-bit integer inputs, and y is a registered 32-bit output result
+where a, b, c, and d are unsigned 16-bit integer inputs, and y is a registered 32-bit unsigned output representing the least significant 32 bits of the full product result.
 
 Input and Output Signals:
 
-clk – Primary system clock signal (positive edge triggered, synchronous operation, frequency-independent design)
+- clk – Primary system clock signal (positive edge triggered, synchronous operation, frequency-independent design).
 
-resetn – Active-low synchronous reset signal (forces deterministic output state initialization)
+- resetn – Active-low synchronous reset signal (forces deterministic output state initialization).
 
-a – Unsigned 16-bit input operand representing the first multiplier input
+- a – Unsigned 16-bit input operand representing the first multiplier input.
 
-b – Unsigned 16-bit input operand representing the second multiplier input
+- b – Unsigned 16-bit input operand representing the second multiplier input.
 
-c – Unsigned 16-bit input operand representing the additive constant
+- c – Unsigned 16-bit input operand representing the additive constant.
 
-d – Unsigned 16-bit input operand representing the second multiplier for the final stage
+- d – Unsigned 16-bit input operand representing the second multiplier for the final stage.
 
-y – Registered unsigned 32-bit output result representing the final computed value
+- y – Registered unsigned 32-bit output result representing the modulo 2^32 result of the computation y = ((a × b) + c) × d. Specifically, y contains the least significant 32 bits of the full 48-bit product, with any overflow bits beyond bit 31 discarded implicitly.
+
+Additional Details:
+
+- The module performs synchronous reset: when resetn is low, y is reset to zero.
+
+- The computation is performed on the rising edge of clk.
+
+- Overflow beyond 32 bits is not signaled or saturated; the output wraps modulo 2^32.
+
+- This design choice aligns with the RTL evidence where y is declared as a 32-bit registered output and assigned the computed value directly, truncating higher bits.
+
+- Users of this module should be aware that the output y does not represent the full precision result but only the lower 32 bits.
+
+This specification resolves the arithmetic width conflict by explicitly defining the output behavior as modulo 2^32 truncation of the full product result.
```
