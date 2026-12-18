# hard_multibit_fifo_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,22 +1,38 @@
-Design a multi-bit First In First Out (FIFO) circuit with parameterizable depth and data width. The FIFO should have FIFO_DEPTH entries (default 2) of size DATA_WIDTH bits (default 8) and requires zero output latency.
+Design a multi-bit First In First Out (FIFO) circuit with parameterizable depth and data width. The FIFO has FIFO_DEPTH entries (default 2) of size DATA_WIDTH bits (default 8) and requires zero output latency.
 
-Upon assertion of resetn (active-low), the FIFO is reset to zero and the empty signal is set to logic high to indicate the FIFO is empty.  Once resetn is unpressed, the operation starts.  The FIFO has a two-entry bank of flip-flops that can be written to by using inputs din (data in) and wr (write-enable).  If wr is set to logic low, the input din does not get written to the FIFO.
+Upon assertion of resetn (active-low), the FIFO is reset to zero and the empty signal is set to logic high to indicate the FIFO is empty. Once resetn is deasserted, the operation starts.
 
-As the FIFO is being written to, its output port dout should imediatelly reflect the first-in data, i.e., there should be no latency between inputs and outputs.  Once all entries are written to, the FIFO should output full = 1 in order to indicate it is full.  Writing to a full FIFO is a valid operation and the output full must be set to one.
+The FIFO contains a FIFO_DEPTH-entry bank of flip-flops that can be written to using inputs din (data in) and wr (write-enable). The wr signal is active-high. If wr is low, no write occurs.
 
-Important
-There are at least three possible states in this design:  (1) Empty;  (2) Intermediate;  (3) Full.  Whenever the FIFO is reset, it transitions to state (1).  As the entries are updated, the state switches from (1) to (2), and finally from (2) to (3), once completely filled.  Use a mux to direct the intermediate stages of the FIFO to the output port dout to achieve a low latency design.
+This FIFO design does not include any read-enable, dequeue, pop, or consumer interface signals. Instead, data removal and FIFO advancement are implemented implicitly by shifting stored entries towards higher indices on each write operation. Specifically, on each asserted wr, the input din is written into fifo[0], and existing entries are shifted towards higher indices (fifo[i] <= fifo[i-1] for i=1 to FIFO_DEPTH-1). This effectively discards the oldest entry at fifo[FIFO_DEPTH-1].
 
+The wr_count signal tracks the number of valid entries in the FIFO, incrementing by one on each write until it reaches FIFO_DEPTH. It does not decrement, as there is no explicit read or dequeue operation.
 
-Input and Output Signals
-clk - Clock signal
-resetn - Active-low, reset signal
-din - FIFO input data
-wr - Active-high, write signal
-dout - FIFO output data
-full - Full FIFO indicator
-empty - Empty FIFO indicator
-Output signals during reset
-dout - 0
-full - 0
-empty - 1
+The output port dout combinationally reflects the oldest valid entry in the FIFO, i.e., fifo[wr_count-1], providing zero output latency. When the FIFO is empty (wr_count == 0), dout outputs zero.
+
+The empty signal is asserted (logic high) when wr_count is zero, indicating the FIFO is empty. The full signal is asserted (logic high) when wr_count equals FIFO_DEPTH, indicating the FIFO is full. Writing to a full FIFO is allowed and does not change the full signal.
+
+There are three logical states in this design:
+1. Empty: wr_count == 0, FIFO contains no valid data.
+2. Intermediate: 0 < wr_count < FIFO_DEPTH, FIFO partially filled.
+3. Full: wr_count == FIFO_DEPTH, FIFO completely filled.
+
+On reset, the FIFO transitions to the Empty state. As writes occur, the FIFO transitions from Empty to Intermediate, and finally to Full. Because there is no read or dequeue operation, the FIFO cannot transition back to Empty or Intermediate states without reset.
+
+A multiplexer is used internally to select the appropriate fifo entry for dout based on wr_count to achieve zero output latency.
+
+Input and Output Signals:
+- clk: Clock signal.
+- resetn: Active-low reset signal.
+- din: FIFO input data (DATA_WIDTH bits).
+- wr: Active-high write enable signal.
+- dout: FIFO output data (DATA_WIDTH bits), reflects oldest valid entry or zero if empty.
+- full: Full FIFO indicator, asserted when FIFO is full.
+- empty: Empty FIFO indicator, asserted when FIFO is empty.
+
+Output signals during reset:
+- dout: 0
+- full: 0
+- empty: 1
+
+Note: This FIFO design does not support explicit data removal or dequeue operations. Data advances implicitly on each write by shifting entries. Consequently, the FIFO cannot provide general FIFO behavior with read pointers or dequeue handshakes. This design is suitable for applications where data is consumed externally without explicit read control signals, or where only write operations and immediate output of the oldest valid data are required.
```
