# easy_piso_shift_register_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,16 +1,56 @@
-Build a circuit that takes the multi-bit input (din) and shifts the input value’s least significant bit (rightmost bit) to the single-bit output (dout) one bit at a time.
+Hardware Specification for Serial Bit Shifter Circuit
 
-The circuit should begin shifting the input’s least significant bit when the the input enable signal (din_en) goes high. In other words, the input enable signal going high indicates that this circuit should start shifting the current input signal from it’s least significant bit, regardless of which bits the circuit has already shifted.
+Overview:
+This circuit accepts a multi-bit input signal 'din' and serially shifts out its bits, starting from the least significant bit (LSB) at din[0], to a single-bit output 'dout'. The shifting operation is controlled by an input enable signal 'din_en' and an asynchronous active-low reset signal 'resetn'.
 
-If all the input’s bits have been shifted to the output so that there are no more bits to shift, the output must output 0.
+Input and Output Signals:
+- clk: Clock signal, active on rising edge.
+- resetn: Asynchronous active-low reset signal. When resetn=0, the circuit resets immediately.
+- din: Multi-bit input signal of width DATA_WIDTH (parameterizable, default 32 bits), indexed from 0 to DATA_WIDTH-1, where din[0] is the least significant bit shifted first.
+- din_en: Input enable signal, synchronous to clk, sampled on rising edge.
+- dout: Single-bit output signal, registered and updated synchronously on rising clk edge.
 
-When reset (resetn) is active, the input value that is being shifted is treated as 0. Even when reset goes back to being inactive, the input value will still be treated as 0, unless the input enable signal makes the circuit begin shifting from the input again.
+Parameter:
+- DATA_WIDTH: Integer parameter defining the bit width of 'din'. Default value is 32.
 
-Input and Output Signals
-clk - Clock signal
-resetn - Asynchronous reset-low signal
-din - Input signal
-din_en - Enable signal for input data
-dout - Output signal
-Output signals during reset
-dout - 0 when resetn is active
+Functional Behavior:
+1. Reset Behavior:
+   - When resetn is asserted low (reset active), all internal state elements including the shift register holding the input value, the bit index counter, and the output register 'dout' are asynchronously cleared to zero immediately.
+   - During reset assertion, 'dout' is asynchronously forced to 0 without waiting for a clock edge.
+   - Reset deassertion (resetn going high) is synchronized to the rising edge of clk; normal operation resumes synchronously after reset release.
+   - While resetn is low, 'din_en' is ignored.
+
+2. Input Enable and Loading:
+   - The 'din_en' signal is sampled synchronously on the rising edge of clk.
+   - When 'din_en' is high at a rising clk edge (and resetn is inactive), the circuit:
+     a) Captures (snapshots) the current value of 'din' into an internal shift register.
+     b) Resets the bit index counter to zero.
+     c) Immediately outputs the least significant bit din[0] on 'dout' in the same clock cycle.
+   - If 'din_en' remains high for multiple clock cycles, the circuit reloads 'din' and restarts shifting from din[0] on every such clock cycle.
+   - This reload and restart behavior has priority over ongoing shifting.
+
+3. Shifting Operation:
+   - When 'din_en' is low, the circuit continues shifting out bits from the stored shift register one bit per rising clock edge.
+   - On each rising clk edge, if the bit index is less than DATA_WIDTH-1, 'dout' outputs the bit at shift_reg[bit_index + 1], and the bit index increments by one.
+   - After all bits have been shifted out (bit index reaches DATA_WIDTH-1), 'dout' outputs 0 on the next clock cycle and remains 0 until a new 'din_en' event occurs.
+
+4. Output Signal 'dout':
+   - 'dout' is a registered output updated synchronously on the rising edge of clk.
+   - On the clock cycle where 'din_en' is high, 'dout' outputs din[0].
+   - On subsequent clock cycles, 'dout' outputs the next bits in order.
+   - After the last bit (din[DATA_WIDTH-1]) is output, 'dout' outputs 0 on the following clock cycle and remains 0 until new input is loaded.
+   - During reset assertion, 'dout' is asynchronously forced to 0.
+
+5. Timing and Synchronization:
+   - All synchronous operations (loading, shifting, output update) occur on the rising edge of clk.
+   - 'din' and 'din_en' must meet setup and hold timing requirements relative to the rising edge of clk.
+   - No asynchronous synchronization or edge detection is implemented for 'din_en'; it is assumed synchronous to clk.
+
+6. Bit Ordering:
+   - The input 'din' is indexed such that din[0] is the least significant bit and is shifted out first.
+
+Notes:
+- The circuit does not provide an explicit valid or busy signal; the output 'dout' outputs 0 when no valid bits remain to shift.
+- The circuit treats the input value as zero during reset and until 'din_en' is asserted to load new data.
+
+This specification aligns with the provided RTL implementation and clarifies all ambiguous or incomplete aspects, including reset behavior, input width, clocking, sampling, and output timing.
```
