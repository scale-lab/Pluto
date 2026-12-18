# flipflop_array

Approved by user. Static review of original prompt and reference RTL.

No simulation or equivalence verification performed.

```diff
--- original
+++ proposed
@@ -1,26 +1 @@
-Design a simple 1-read/write (1RW) register file (RF) by using a multidimentional array of flip-flops in Verilog.
-
-The RF should have 8 entries with each entry being an 8-bit digital word. 
-
-The input word din is written to one of the 8 entries of the RF by using the 3-bit port addr and asserting signal wr.  
-
-An entry is retrieved from the RF by selecting the address and asserting the rd signal.  
-
-If one tries to read from an address that has never been written to, then dout and error should both output zero.
-
-This is a simple RF so it should support only one operation per clock cycle, either a read or write. 
-
-If both rd and wr ports are set to logic level high in a cycle, then error is asserted, and dout is set to zero in order to indicate the operation has failed.
-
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
+Design an eight-entry, eight-bit 1RW register file. Inputs din[7:0], addr[2:0], wr, rd, clk, resetn; outputs dout[7:0], error. All operations and outputs update on rising clk edges. Synchronous active-low reset clears all entries and both outputs. Otherwise (wr,rd)=00: hold memory, clear outputs; 10: write din at addr, clear outputs; 01: read addressed entry into dout, clear error; 11: hold memory, set dout=0 and error=1. Entries not written since reset read as zero without error. Outputs hold between edges.

```
