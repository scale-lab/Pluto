# easy_fizzbuzz_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,16 +1,40 @@
-Design a circuit that counts incrementally for a maximum number of cycles, MAX_CYCLES.   At all cycles, the circuit should determine whether or not the counter value is evenly divisible by parameters FIZZ, BUZZ, or both.  
+Design a synchronous digital circuit that implements an incremental counter and associated divisibility outputs as follows:
 
-The counter value should monotonically increase when the reset signal (resetn) is de-asserted. The counter sequence is expected to start from 0 and be MAX_CYCLES long, restarting from 0 when MAX_CYCLES is reached (e.g. for MAX_CYCLES = 100:  0, 1, 2, 3, ..., 99, 0, 1, ...).
+Parameters:
+- FIZZ: An elaboration-time parameter representing the divisor for the fizz output. Default value is 3.
+- BUZZ: An elaboration-time parameter representing the divisor for the buzz output. Default value is 5.
+- MAX_CYCLES: An elaboration-time parameter defining the maximum count value before wrapping. Default value is 100.
 
-As the circuit counts, output fizz should be asserted if the current counter value is evenly divisible by FIZZ.  buzz should output 1 when the current counter value is divisible by BUZZ.  Finally, output fizzbuzz should be 1 when counter is evenly divisible by both FIZZ and BUZZ. 
+Signal Interface:
+- Inputs:
+  - clk: Clock signal.
+  - resetn: Synchronous, active-low reset signal.
+- Outputs:
+  - fizz: Output signal asserted (logic 1) when the current counter value is evenly divisible by FIZZ.
+  - buzz: Output signal asserted (logic 1) when the current counter value is evenly divisible by BUZZ.
+  - fizzbuzz: Output signal asserted (logic 1) when the current counter value is evenly divisible by both FIZZ and BUZZ.
 
-Input and Output Signals
-clk - Clock signal
-resetn - Synchronous, active low, reset signal
-fizz - Output Fizz
-buzz - Output Buzz
-fizzbuzz - Output FizzBuzz
-Output signals during reset
-fizz - 1
-buzz - 1
-fizzbuzz - 1
+Internal Counter:
+- A synchronous register named counter with a bit-width sufficient to represent values from 0 to MAX_CYCLES-1 (i.e., width = $clog2(MAX_CYCLES)$).
+- On the rising edge of clk:
+  - If resetn is low (active low synchronous reset), counter resets to 0.
+  - Else, counter increments by 1.
+  - When counter reaches MAX_CYCLES - 1, it wraps around to 0 on the next increment.
+
+Output Behavior:
+- The outputs fizz, buzz, and fizzbuzz are combinationally driven based on the current counter value:
+  - fizz is asserted if (counter % FIZZ) == 0.
+  - buzz is asserted if (counter % BUZZ) == 0.
+  - fizzbuzz is asserted if both fizz and buzz are asserted.
+
+Reset Behavior:
+- During reset (when resetn is low), the counter is at 0.
+- Outputs fizz, buzz, and fizzbuzz are driven according to the combinational logic with counter at 0.
+- Since 0 is divisible by any nonzero integer, fizz, buzz, and fizzbuzz are all asserted (logic 1) during reset.
+
+Note:
+- The current counter value is an internal signal and is not exposed as an output port.
+- Parameters FIZZ, BUZZ, and MAX_CYCLES are elaboration-time constants with default values 3, 5, and 100 respectively.
+- The widths and legal ranges of these parameters are implicitly defined by their usage and the counter width calculation.
+
+This specification fully defines the parameters, counter behavior, output logic, and reset behavior consistent with the original intent and verified RTL evidence.
```
