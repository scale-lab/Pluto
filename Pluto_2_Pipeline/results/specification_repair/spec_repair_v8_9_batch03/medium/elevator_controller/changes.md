# medium_elevator_controller_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,7 +1,31 @@
-Design a Verilog module for a simple elevator controller FSM with states IDLE, MOVING_UP, and MOVING_DOWN. The elevator should transition between states based on the input signals up_request and down_request
+Design a Verilog module for a simple elevator controller FSM with states IDLE, MOVING_UP, and MOVING_DOWN. The elevator should transition between states based on the input signals up_request and down_request.
 
-clk - Primary system clock signal (positive edge triggered for synchronous state transitions, frequency-independent design)
-reset - Asynchronous reset signal (active high logic, forces immediate transition to IDLE state for safety and initialization)
-up_request - Upward movement request signal (active high logic, initiates upward elevator movement from IDLE state)
-down_request - Downward movement request signal (active high logic, initiates downward elevator movement from IDLE state when up_request is not asserted)
-state - 2-bit current state output representing elevator operational mode (binary encoded: 00=IDLE, 01=MOVING_UP, 10=MOVING_DOWN)
+Inputs:
+- clk: Primary system clock signal (positive edge triggered for synchronous state transitions, frequency-independent design).
+- reset: Asynchronous reset signal (active high logic, forces immediate transition to IDLE state for safety and initialization).
+- up_request: Upward movement request signal (active high logic, initiates upward elevator movement from IDLE state).
+- down_request: Downward movement request signal (active high logic, initiates downward elevator movement from IDLE state when up_request is not asserted).
+
+Outputs:
+- state: 2-bit current state output representing elevator operational mode (binary encoded: 00=IDLE, 01=MOVING_UP, 10=MOVING_DOWN).
+
+State Transitions:
+- From IDLE:
+  - If up_request is asserted, transition to MOVING_UP.
+  - Else if down_request is asserted and up_request is not asserted, transition to MOVING_DOWN.
+  - Otherwise, remain in IDLE.
+
+- From MOVING_UP:
+  - Transition back to IDLE when up_request is deasserted (goes low), indicating no further upward movement request.
+  - Remain in MOVING_UP while up_request remains asserted.
+
+- From MOVING_DOWN:
+  - Transition back to IDLE when down_request is deasserted (goes low), indicating no further downward movement request.
+  - Remain in MOVING_DOWN while down_request remains asserted.
+
+Additional Notes:
+- The asynchronous reset signal forces immediate transition to IDLE state for safety and initialization.
+- The specification currently does not include inputs for movement completion, floor arrival, door status, obstruction detection, or other physical safety interlocks.
+- The MOVING_UP and MOVING_DOWN states terminate and transition back to IDLE based solely on the deassertion of their respective request signals (up_request and down_request).
+- This design assumes that the request signals reflect the presence or absence of movement commands and that their deassertion implies movement completion or stop.
+- Further enhancements may require additional inputs to safely and unambiguously determine arrival at floors and to handle safety interlocks.
```
