# easy_stopwatch_timer_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,16 +1,57 @@
-Build a module which controls a stopwatch timer.
+Stopwatch Timer Module Specification
 
-The timer starts counting when the start button (start) is pressed (pulses) and increases by 1 every clock cycle. When the stop button (stop) is pressed, the timer stops counting. When the reset button (reset) is pressed, the count resets to 0 and the timer stops counting.
+Overview:
+This module implements a stopwatch timer controlled by synchronous start, stop, and reset signals. The timer counts upwards from 0 to a parameterized maximum value (MAX), incrementing by 1 on each rising edge of the clock while running. The timer supports synchronous reset, stop, and start controls with defined priority and behavior.
 
-If count ever reaches MAX, then it restarts from 0 on the next cycle.
+Parameters:
+- DATA_WIDTH (integer, default 16): Bit width of the count output and internal registers.
+- MAX (integer, default 99): Terminal count value. The count cycles through 0 to MAX inclusive.
 
-stop's functionality takes priority over start's functionality, and reset's functionality takes priority over both stop and start's functionality.
+Inputs:
+- clk (input, wire): Clock signal. The timer updates on the rising edge of clk.
+- reset (input, wire): Active-high synchronous reset signal. When asserted high at a rising clk edge, the timer resets count to 0 and stops counting.
+- start (input, wire): Level-sensitive synchronous start signal sampled on rising clk edge. When asserted (high) and stop is not asserted, the timer runs and increments count.
+- stop (input, wire): Level-sensitive synchronous stop signal sampled on rising clk edge. When asserted (high), the timer stops counting regardless of start. Stop has priority over start.
 
-Input and Output Signals
-clk - Clock signal
-reset - Synchronous reset signal
-start - Start signal
-stop - Stop signal
-count - Current count
-Output signals during reset
-count - 0 when reset is active
+Outputs:
+- count (output, unsigned [DATA_WIDTH-1:0]): Current count value of the timer. It increments by 1 on each clock cycle while running, resets to 0 synchronously on reset, and wraps to 0 after reaching MAX.
+
+Behavior and Timing:
+- The timer maintains an internal running state (state), which is a 1-bit register:
+  - On reset asserted (reset=1 at rising clk), state is cleared to 0 (stopped), and count is reset to 0.
+  - On stop asserted (stop=1 at rising clk and reset=0), state is cleared to 0 (stopped), count holds its current value.
+  - On start asserted (start=1 at rising clk, stop=0, reset=0), or if already running (state=1), state is set to 1 (running).
+  - If neither reset, stop, nor start is asserted, the state remains unchanged.
+
+- Count increment and wrap:
+  - While running (state=1), on each rising clk edge, count increments by 1.
+  - When count equals MAX, the next increment wraps count back to 0 on the following clock cycle.
+  - The count holds the value MAX for one full clock cycle before wrapping to 0.
+
+- Priority order:
+  1. reset (highest priority): resets count to 0 and stops timer immediately.
+  2. stop: stops timer immediately, holding count constant.
+  3. start: starts or continues counting.
+  4. wrap-around: occurs only when timer is running and count reaches MAX.
+
+- Interaction details:
+  - If stop is asserted while count equals MAX, the timer stops and holds count at MAX; wrap-around does not occur until the timer is running again.
+  - The wrap-around from MAX to 0 occurs only during an enabled counting cycle (start asserted and stop deasserted).
+  - After reset is deasserted, the timer remains stopped until start is asserted.
+  - Pressing start while the timer is already running has no effect other than maintaining running state.
+
+- Signal sampling:
+  - All inputs (reset, start, stop) are synchronous and sampled on the rising edge of clk.
+  - The timer updates count and state synchronously on the rising edge of clk.
+
+- Count output behavior:
+  - The count output reflects the current value of the internal count register.
+  - On the clock cycle when reset is sampled high, count is set to 0.
+  - Count is not combinationally forced to 0 during reset assertion; it updates synchronously.
+
+Data Types and Widths:
+- count is an unsigned integer vector of width DATA_WIDTH bits.
+- DATA_WIDTH must be at least W bits, where W = max(1, ceil(log2(MAX + 1))) to represent all count values from 0 to MAX.
+
+Summary:
+This stopwatch timer module counts from 0 up to MAX inclusive, incrementing by 1 each clock cycle while running. It supports synchronous active-high reset, level-sensitive stop and start inputs with defined priority (reset > stop > start). The count wraps to 0 after reaching MAX, holding MAX for one full clock cycle. The timer stops counting immediately on reset or stop, and resumes counting on start if stop and reset are not asserted. All signals are synchronous to the rising edge of clk.
```
