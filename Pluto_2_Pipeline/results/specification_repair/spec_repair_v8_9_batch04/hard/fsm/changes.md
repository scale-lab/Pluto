# hard_fsm_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,32 +1,35 @@
-Design a state machine-based calculator that performs a sequence of multiplication operations on an input data value. The module should execute three consecutive multiplications with different constant values when triggered by a start signal, accumulating results as it progresses through the computation stages. The design should be synchronous and support configurable data width via a parameter with a default value of 16 bits for input and 32 bits for output.
+Design a synchronous state machine-based calculator module that performs a sequence of three consecutive multiplication operations on an input data value, accumulating the results as it progresses through computation stages. The module supports a configurable input data width parameter DATA_WIDTH with a default value of 16 bits. The output accumulator width is fixed at 32 bits, corresponding to 2*DATA_WIDTH for the default configuration. Note that configurations with DATA_WIDTH less than 5 bits are not supported or may overflow, as the output width is not parameterized to accommodate smaller widths.
+
 Input and Output Signals:
 
-clk - Clock signal for synchronous operation
-rst - Active-high synchronous reset signal
-start - Trigger signal to begin the calculation sequence
-data_in - Input data value [DATA_WIDTH-1:0]
-result - Output accumulator containing the computation result [2*DATA_WIDTH-1:0]
-done - Status flag indicating completion of all calculations
+- clk: Clock signal for synchronous operation
+- rst: Active-high synchronous reset signal
+- start: Trigger signal to begin the calculation sequence
+- data_in: Input data value, width [DATA_WIDTH-1:0], default 16 bits
+- result: Output accumulator containing the computation result, fixed width [31:0]
+- done: Status flag indicating completion of all calculations
 
 Functional Requirements:
 
-The module must implement a state machine with at least IDLE, CALC1, CALC2, CALC3, and DONE states
-When start is asserted in IDLE state, begin the calculation sequence:
-
-CALC1: Multiply the input data by constant 5 (0x0005) and store in result
-CALC2: Multiply the input data by constant 10 (0x000A) and add to the previous result
-CALC3: Multiply the input data by constant 15 (0x000F) and add to the previous result
-
-
-The done signal should be asserted when all calculations are complete
-The module should return to IDLE state after completion, ready for the next calculation
-When reset is asserted, clear the result and return to IDLE state
-Results should be accumulated/updated on each clock cycle as the FSM progresses
+- Implement a state machine with states: IDLE, CALC1, CALC2, CALC3, and DONE
+- When start is asserted in IDLE state, begin the calculation sequence:
+  - CALC1: Multiply input data by constant 5 (0x0005) and store in result
+  - CALC2: Multiply input data by constant 10 (0x000A) and add to previous result
+  - CALC3: Multiply input data by constant 15 (0x000F) and add to previous result
+- Assert done signal when all calculations are complete
+- Return to IDLE state after completion, ready for next calculation
+- On reset, clear result and return to IDLE state
+- Results are accumulated/updated on each clock cycle as FSM progresses
 
 Example Computation Flow:
-For an input value of 100 (0x64):
+For input value 100 (0x64):
+- CALC1: result = 100 × 5 = 500
+- CALC2: result = 500 + (100 × 10) = 1500
+- CALC3: result = 1500 + (100 × 15) = 3000
+- DONE: done = 1, final result = 3000
 
-CALC1: result = 100 × 5 = 500
-CALC2: result = 500 + (100 × 10) = 500 + 1000 = 1500
-CALC3: result = 1500 + (100 × 15) = 1500 + 1500 = 3000
-DONE: done = 1, final result = 3000
+Notes:
+- The output result width is fixed at 32 bits, sufficient for the maximum accumulated value with DATA_WIDTH=16 (maximum input 65535, max result 30*65535=1966050 fits in 21 bits).
+- The module does not support parameter values of DATA_WIDTH less than 5 bits without risk of overflow, as the output width is not adjusted accordingly.
+- To support smaller DATA_WIDTH values safely, the output width must be increased to at least DATA_WIDTH+5 bits, or the parameter DATA_WIDTH must be constrained to be at least 5.
+- The RTL implementation matches this specification with fixed 16-bit input and 32-bit output widths.
```
