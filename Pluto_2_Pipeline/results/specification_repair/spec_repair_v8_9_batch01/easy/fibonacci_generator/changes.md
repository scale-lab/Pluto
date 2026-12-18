# easy_fibonacci_generator_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,20 +1,34 @@
-Design a circuit which generates the Fibonacci sequence starting with 1 and 1 as the first two numbers.
+Design a synchronous digital circuit that generates the Fibonacci sequence starting with 1 and 1 as the first two numbers.
 
-The Fibonacci sequence is a sequence of numbers where each number is the sum of the two previous numbers. More formally this can be expressed as:
+Definition of the Fibonacci sequence:
+- F0 = 1
+- F1 = 1
+- Fn = Fn-1 + Fn-2 for n > 1
 
-F0 = 1
-F1 = 1
-Fn = Fn-1 + Fn-2 for n > 1.
+The sequence produced is: 1, 1, 2, 3, 5, 8, 13, etc.
 
-Following the definition of the Fibonacci sequence above we can see that the sequence is 1, 1, 2, 3, 5, 8, 13, etc.
+Input and Output Signals:
+- clk: Clock signal (input)
+- resetn: Synchronous active-low reset signal (input)
+- out: DATA_WIDTH-bit wide unsigned integer output representing the current Fibonacci number
+- valid: Output signal indicating when 'out' holds a new valid Fibonacci number
 
-The sequence should be produced when the active low signal (resetn) becomes active. In other words, the sequence should restart from 1 followed by another 1 (the Fibonacci sequence's initial condition) as soon as resetn becomes active.
+Signal Behavior and Timing:
+- The output 'out' and internal registers are updated synchronously on the rising edge of 'clk'.
+- On synchronous active-low reset ('resetn' asserted low), the circuit initializes 'out' to 1 (the first Fibonacci number F0=1), internal state is reset accordingly, and 'valid' is set to 0.
+- While 'resetn' is held low, 'out' remains at 1 and 'valid' remains 0.
+- On the first rising edge of 'clk' after 'resetn' is deasserted (goes high), 'valid' becomes 1 indicating that 'out' holds the first Fibonacci number F0=1.
+- On each subsequent rising clock edge, the circuit outputs the next Fibonacci number in the sequence on 'out' and keeps 'valid' asserted high.
 
-Input and Output Signals
-clk - Clock signal
-resetn - Synchronous reset-low signal
-out - Current Fibonacci number
-valid — Indicates when out is a new Fibonacci value
-Output signals during reset
-out - 1 when resetn is active (the first 1 of the Fibonacci sequence)
-valid - 0 when resetn is active
+Output Width and Arithmetic Semantics:
+- The output 'out' is a DATA_WIDTH-bit wide unsigned integer, where DATA_WIDTH is a parameter with a default value of 32 bits.
+- Fibonacci addition is performed modulo 2^DATA_WIDTH, i.e., wraparound arithmetic is used when values exceed the maximum representable number.
+- Internal registers used to hold previous Fibonacci numbers are also DATA_WIDTH bits wide and updated synchronously with 'out'.
+
+Summary:
+- The circuit produces the Fibonacci sequence starting at 1, 1.
+- The sequence restarts from 1, 1 whenever 'resetn' is asserted low synchronously.
+- 'valid' indicates when 'out' holds a new valid Fibonacci number, transitioning from 0 during reset to 1 on the first clock cycle after reset release and remaining 1 thereafter.
+- Arithmetic is modulo 2^DATA_WIDTH to handle overflow naturally.
+
+This specification ensures synchronous reset behavior, defines output width and overflow behavior, and clarifies the timing and semantics of the 'valid' signal relative to 'resetn' and 'clk'.
```
