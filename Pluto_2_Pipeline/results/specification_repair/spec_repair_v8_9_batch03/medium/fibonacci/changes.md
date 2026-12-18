# medium_fibonacci_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,5 +1,49 @@
-Implement a Verilog module to generate the Fibonacci sequence up to n terms, where n is a signed 8-bit integer and each Fibonacci number is a signed 16-bit integer
+Module Name: FibonacciGenerator
 
-Input and Output Signals:
-in_0 - Signed 8-bit input representing the desired Fibonacci sequence term index (operational range: typically 0 to 127, with negative values handled as edge cases)
-out - Signed 16-bit output containing the computed Fibonacci sequence value corresponding to the input index (with extended precision for mathematical accuracy)
+Description:
+A sequential Verilog module that computes the Fibonacci sequence value for a given term index n, where n is a signed 8-bit integer input. The output is a signed 16-bit integer representing the Fibonacci number at index n. The module supports indices from 0 to 127; negative inputs are treated as invalid. The module includes control and status signals to manage operation and indicate errors such as invalid input or overflow.
+
+Interface:
+- Inputs:
+  - clk: Clock signal (input, std_logic)
+  - rst_n: Active-low synchronous reset (input, std_logic)
+  - start: Start signal to initiate computation (input, std_logic)
+  - in_0: Signed 8-bit input representing the Fibonacci term index (input, signed [7:0])
+
+- Outputs:
+  - out: Signed 16-bit output containing the computed Fibonacci number (output, signed [15:0])
+  - valid: Output valid signal indicating that 'out' holds a valid Fibonacci number corresponding to the input index (output, std_logic)
+  - busy: Signal indicating the module is computing and not ready for new input (output, std_logic)
+  - error: Status signal indicating invalid input (negative index) or overflow condition (output, std_logic)
+
+Operation:
+- On assertion of 'start' while 'busy' is low, the module latches 'in_0' and begins computation.
+- If 'in_0' is negative, the module immediately asserts 'error' and 'valid' with 'out' set to zero.
+- The Fibonacci computation is performed iteratively over multiple clock cycles, with a maximum latency of 127 cycles for n=127.
+- If the computed Fibonacci number exceeds the signed 16-bit range, 'error' is asserted to indicate overflow.
+- Upon completion, 'valid' is asserted for one clock cycle, 'busy' is deasserted, and 'out' holds the computed Fibonacci number.
+- The module ignores new 'start' signals while 'busy' is asserted.
+
+Timing and Latency:
+- The module operates synchronously with 'clk' and synchronous reset 'rst_n'.
+- Maximum latency is n cycles plus one cycle for output valid assertion.
+- Throughput is one computation at a time; new computations can start only when 'busy' is low.
+
+Notes:
+- The module uses a sequential iterative approach to balance resource usage and timing.
+- Overflow detection is based on checking intermediate results against signed 16-bit limits.
+- Negative inputs are treated as invalid and flagged via 'error'.
+
+Signal Summary:
+| Signal | Direction | Width | Description |
+|--------|-----------|-------|-------------|
+| clk    | input     | 1     | Clock signal |
+| rst_n  | input     | 1     | Active-low synchronous reset |
+| start  | input     | 1     | Start computation |
+| in_0   | input     | 8     | Signed Fibonacci term index |
+| out    | output    | 16    | Signed Fibonacci output |
+| valid  | output    | 1     | Output valid flag |
+| busy   | output    | 1     | Busy flag indicating computation in progress |
+| error  | output    | 1     | Error flag for invalid input or overflow |
+
+This specification addresses the need for a complete module interface including control signals, clocking, reset, status outputs, and defines operational behavior and timing for a sequential Fibonacci generator.
```
