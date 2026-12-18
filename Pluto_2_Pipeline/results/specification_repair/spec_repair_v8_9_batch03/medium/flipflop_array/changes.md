# medium_flipflop_array_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,26 +1,36 @@
-Design a simple 1-read/write (1RW) register file (RF) by using a multidimentional array of flip-flops in Verilog.
+Design a simple 1-read/write (1RW) register file (RF) by using a multidimensional array of flip-flops in SystemVerilog.
 
-The RF should have 8 entries with each entry being an 8-bit digital word. 
+The RF shall have 8 entries, each entry being an 8-bit digital word.
 
-The input word din is written to one of the 8 entries of the RF by using the 3-bit port addr and asserting signal wr.  
+Inputs:
+- din: 8-bit input data port.
+- addr: 3-bit address input selecting one of the 8 entries.
+- wr: write-enable input signal.
+- rd: read-enable input signal.
+- clk: clock signal.
+- resetn: synchronous, active-low reset signal.
 
-An entry is retrieved from the RF by selecting the address and asserting the rd signal.  
+Outputs:
+- dout: 8-bit output data port.
+- error: error signal indicating invalid operation.
 
-If one tries to read from an address that has never been written to, then dout and error should both output zero.
+Functional behavior:
+- All read and write operations are synchronous and occur on the rising edge of clk.
+- The output signals dout and error are updated only on the rising edge of clk.
+- When rd is asserted and wr is deasserted at the rising edge of clk, dout outputs the data stored at the addressed entry.
+- When wr is asserted and rd is deasserted at the rising edge of clk, the input din is written into the addressed entry.
+- If both rd and wr are asserted simultaneously at the rising edge of clk, error is asserted high and dout is set to zero for that cycle. In this case, no write to the memory array occurs; the contents of the register file remain unchanged.
+- If neither rd nor wr is asserted at the rising edge of clk, dout and error are set to zero.
 
-This is a simple RF so it should support only one operation per clock cycle, either a read or write. 
+Reset behavior:
+- The reset is synchronous active-low.
+- When resetn is low at the rising edge of clk, dout and error outputs are synchronously reset to zero.
+- All memory entries are cleared to zero at the same clock edge.
+- dout and error outputs remain stable otherwise and do not change immediately upon resetn changing.
 
-If both rd and wr ports are set to logic level high in a cycle, then error is asserted, and dout is set to zero in order to indicate the operation has failed.
+Additional notes:
+- The design uses a multidimensional array of flip-flops (e.g., reg [7:0] mem [7:0]) to implement the register file.
+- The specification does not define validity bits or error signaling for reading unwritten addresses; thus, reading from an address that has never been written to returns the stored data (which is zero after reset) and error is zero.
+- Only one operation (read or write) is supported per clock cycle.
 
-Input and Output Signals
-din - Input data port
-addr - Address input to the flip-flop array
-wr - Write-enable input signal
-rd - Read-enable input signal
-clk - Clock signal
-resetn - Synchronous, active-low, reset signal
-dout - Output data port
-error - Error signal - Invalid operation
-Output signals during reset
-dout - 0
-error - 0
+This specification aligns with the provided RTL implementation, which uses synchronous read and write operations, synchronous reset, and error signaling for simultaneous rd and wr assertion.
```
