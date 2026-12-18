# accumulator

Approved by user. Static review of original prompt and reference RTL.

No simulation or equivalence verification performed.

```diff
--- original
+++ proposed
@@ -1,9 +1 @@
-
-Design a pipelined accumulator that sums a stream of 8-bit inputs over 4 clock cycles.
-
-Input and Output Signals:
-
-clk - Primary system clock signal (positive edge triggered for synchronous operation, frequency-independent design)
-rst - Synchronous reset signal (active high logic, forces complete state initialization and error recovery)
-x - Streaming 8-bit input data representing values to be accumulated (operational range: 0 to 255, continuous stream)
-out - Registered 16-bit output representing 4-sample accumulation results (updated every 4 clock cycles with extended precision)+Design a pipelined accumulator summing nonoverlapping groups of four unsigned 8-bit samples. Inputs clk, rst (single bit), x[7:0]; output out[15:0] unsigned registered. Asynchronous active-high rst clears accumulation, sample count and out. Each rising clk edge outside reset samples x. On every fourth such edge out becomes the sum of that group, including the current sample, and a new group begins on the next edge. Between group completions out holds its previous value. No valid or handshake port is provided.

```
