# elevator_controller

Approved by user. Static review of original prompt and reference RTL.

No simulation or equivalence verification performed.

```diff
--- original
+++ proposed
@@ -1,7 +1 @@
-Design a Verilog module for a simple elevator controller FSM with states IDLE, MOVING_UP, and MOVING_DOWN. The elevator should transition between states based on the input signals up_request and down_request
-
-clk - Primary system clock signal (positive edge triggered for synchronous state transitions, frequency-independent design)
-reset - Asynchronous reset signal (active high logic, forces immediate transition to IDLE state for safety and initialization)
-up_request - Upward movement request signal (active high logic, initiates upward elevator movement from IDLE state)
-down_request - Downward movement request signal (active high logic, initiates downward elevator movement from IDLE state when up_request is not asserted)
-state - 2-bit current state output representing elevator operational mode (binary encoded: 00=IDLE, 01=MOVING_UP, 10=MOVING_DOWN)+Design a Verilog elevator controller with single-bit clk, reset, up_request, down_request and state[1:0]. Output encodings are IDLE=00, MOVING_UP=01, MOVING_DOWN=10. The existing three-bit state parameters IDLE=001, MOVING_UP=010, MOVING_DOWN=100 are retained. Active-high asynchronous reset enters IDLE. On rising clk edges in IDLE, enter MOVING_UP if up_request is high, otherwise MOVING_DOWN if down_request is high, otherwise remain IDLE. In MOVING_UP remain there while up_request is high, otherwise enter IDLE. In MOVING_DOWN remain there while down_request is high, otherwise enter IDLE. No direct reversal or separate floor/stop input is provided.

```
