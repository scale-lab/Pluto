# medium_mac_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,18 +1,60 @@
-Design a hardware module that computes the dot product of two 4-element vectors. 
-The module multiplies each pair of corresponding vector elements and produces the sum of the four products as the final result. The design should be synchronous with respect to the system clock and provide a control handshake for starting a new computation and signaling when the result is valid.
+Hardware Module Specification: Dot Product of Two 4-Element Vectors
 
-Input and Output Signals:
+Overview:
+This hardware module computes the dot product of two 4-element vectors, each element being an unsigned integer of parameterized bit width W. The module multiplies each pair of corresponding vector elements and accumulates the sum of these four products to produce the final result. The design is synchronous with respect to the system clock and includes a control handshake interface for starting computations and signaling result validity.
 
-clk – Primary system clock signal (positive edge triggered for synchronous operations).
+Parameters:
+- W: Positive integer parameter specifying the bit width of each vector element. Constraint: W >= 1.
 
-rst – Active-high reset signal. Resets internal state, accumulator, and output to zero.
+Input Signals:
+- clk: Primary system clock signal, positive edge triggered.
+- rst: Asynchronous active-high reset signal. When asserted, immediately resets internal state, accumulator, output Z, and done signal to zero or IDLE state, independent of clk. Reset has priority over other inputs.
+- start: 1-bit control input signal. Sampled synchronously on the rising edge of clk. Level-sensitive; a new computation starts only when start is asserted high during the IDLE state. Start does not require a one-cycle pulse and may remain high; however, the module ignores start signals asserted during ongoing computations (RUN or OUT states). A new computation cannot start until the module returns to IDLE.
+- A1, A2, A3, A4: Elements of the first input vector, each an unsigned integer of width W bits, operational range 0 to 2^W - 1.
+- B1, B2, B3, B4: Elements of the second input vector, each an unsigned integer of width W bits, operational range 0 to 2^W - 1.
 
-start – Control signal (1-bit binary input). When asserted high, triggers the start of a new dot product computation.
+Output Signals:
+- Z: Unsigned integer output representing the dot product result. Width is 2*W + 2 bits, declared as [2*W+1:0]. Z holds the final dot product result and retains this value stable after done deasserts until the next computation completes or reset occurs.
+- done: 1-bit status output signal. Registered and asserted high for exactly one clock cycle immediately after the computation completes, indicating that Z holds a valid result. Done is cleared to 0 during reset and at all other times except the single cycle when the result is valid.
 
-A1, A2, A3, A4 – Elements of the first input vector (each W-bit unsigned integers, operational range: 0 to 2^W – 1).
+Functional Description:
+- The module implements a sequential multiply-accumulate datapath using a single multiplier and accumulator.
+- Upon asserting start high during the IDLE state at the rising edge of clk, the module resets its internal accumulator and index counter and transitions to the RUN state.
+- In the RUN state, over four consecutive clock cycles, the module sequentially selects one pair of vector elements (A_i, B_i) per cycle based on an internal 2-bit index counter, multiplies them, zero-extends the 2W-bit product to 2W+2 bits, and accumulates the sum in a 2W+2-bit accumulator.
+- The inputs A1..A4 and B1..B4 are sampled combinationally each clock cycle during RUN based on the current index. Therefore, these inputs must remain stable only during the clock cycle in which their corresponding elements are used; they do not need to be stable throughout the entire computation.
+- After processing all four pairs, the module transitions to the OUT state on the next clock cycle, where it updates output Z with the accumulated sum and asserts done high for one clock cycle.
+- The module then returns to the IDLE state, ready to accept a new start signal.
 
-B1, B2, B3, B4 – Elements of the second input vector (each W-bit unsigned integers, operational range: 0 to 2^W – 1).
+Arithmetic and Data Width Requirements:
+- Each multiplication of two W-bit unsigned operands produces a full 2W-bit unsigned product without truncation.
+- Each product is zero-extended to 2W+2 bits before accumulation to preserve all carries and avoid overflow.
+- The accumulator is 2W+2 bits wide to safely sum all four zero-extended products.
+- All intermediate values and the final sum are represented at these widths to ensure full precision and prevent truncation or overflow.
 
-Z – Dot product result (unsigned integer output, width = 2W + 2 bits to accommodate the sum of four W×W products).
+Control Handshake Protocol:
+- The module implements an internal finite state machine with three states: IDLE, RUN, and OUT.
+- The start input is accepted only when the module is in the IDLE state; if start is asserted during RUN or OUT states, it is ignored.
+- The done output is asserted high for exactly one clock cycle immediately after the computation completes (in the OUT state), signaling that Z is valid.
+- The module returns to IDLE after asserting done, ready for a new computation.
+- The start signal must be deasserted before a new computation can begin; holding start high does not initiate repeated computations.
 
-done – Status signal (1-bit binary output). Asserted high for one clock cycle when the result in Z is valid.
+Timing and Latency:
+- The module operates synchronously on the positive edge of clk.
+- Reset (rst) is asynchronous active-high with immediate effect.
+- Upon start assertion in IDLE, the module begins a multi-cycle computation lasting four clock cycles in RUN state.
+- On the fifth clock cycle (OUT state), the module updates Z and asserts done for one clock cycle.
+- The latency from asserting start to done assertion and valid Z output is five clock cycles.
+- The done and Z signals are registered and updated simultaneously on the rising edge of clk.
+- The done signal is never asserted combinationally and cannot be asserted on the same clock edge as start is accepted.
+
+Reset Behavior:
+- When rst is asserted, the module immediately resets internal state, accumulator, output Z, and done signal to zero or IDLE state, independent of clk.
+- Done is cleared to 0 during reset and remains low until a computation completes.
+- Reset has priority over start and other inputs.
+
+Input Stability Requirements:
+- Inputs A1..A4 and B1..B4 must remain stable during the clock cycle in which their corresponding elements are sampled during RUN state.
+- Inputs do not need to be stable throughout the entire computation period.
+
+Summary:
+This module provides a synchronous, sequential dot product computation of two 4-element vectors with parameterized element width W (W >= 1). It uses a single multiplier and accumulator over multiple clock cycles, with a simple start/done handshake protocol ensuring serialized operation. The output width and intermediate arithmetic widths are sized to prevent overflow and preserve full precision. Reset is asynchronous active-high and clears all internal and output registers. The module requires input stability only during the sampling clock cycles of each vector element pair.
```
