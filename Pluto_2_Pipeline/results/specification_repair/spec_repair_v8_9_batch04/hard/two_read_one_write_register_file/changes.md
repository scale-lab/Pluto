# hard_two_read_one_write_register_file_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,25 +1,60 @@
-Implement a programmable bitwidth, 32-word 2-read 1-write (2R1W) register file (RF).
+Implement a programmable bitwidth, 32-word 2-read 1-write (2R1W) register file (RF) with the following specifications:
 
-The RF has 32 entries, each of which being a DATA_WIDTH-bit binary word.  The input word din is written to one of the entries of the RF by using the write address port wad1 and asserting signal wen1.  Entries are read from the RF by selecting the addresses and asserting the ren1 and/or ren2 signals.  The RF must support up to three operations per clock cycle, that is, two reads and one write;  no operations (NOP), one, and two operations must be also supported.
+1. Parameterization:
+- The RF shall declare a Verilog parameter DATA_WIDTH that defines the bitwidth of each register entry. DATA_WIDTH defaults to 32 and must be a positive integer. Behavior for DATA_WIDTH=0 is undefined and considered illegal.
 
-The default value of both dout1 and dout2 is zero.  If, at the rising edge of the clock, one of the read-enable ports is deasserted, then it is expected that its respective data-output port produces the default value (zero).  If one tries to read from an address that has never been written to, then dout1 and/or dout2 produce zero.
+2. Register File Structure:
+- The RF contains 32 entries, each a DATA_WIDTH-bit wide binary word.
+- The address ports wad (write address), rad1 (read address 1), and rad2 (read address 2) are 5 bits wide unsigned signals, addressing entries 0 through 31.
 
-RF's output port collision = 1 when at least two out of three input addresses are equal, and collision = 0 otherwise.  That is, the RF must flag when one tries to write to and read from the same address (wad1 = rad1 or wad1 = rad2), or attempts to read from the same address using both read ports (rad1 or wad1 = rad2).
+3. Input and Output Ports:
+- din: DATA_WIDTH-bit input data port.
+- wad: 5-bit write address input.
+- rad1, rad2: 5-bit read address inputs.
+- wen: write-enable input signal.
+- ren1, ren2: read-enable input signals.
+- clk: clock input signal.
+- resetn: synchronous, active-low reset input signal.
+- dout1, dout2: DATA_WIDTH-bit registered output data ports for read ports 1 and 2.
+- collision: registered output signal indicating address collisions.
 
-Input and Output Signals
-din - Input data port
-wad1 - Write input address 1
-rad1 - Read input address 1
-rad2 - Read input address 2
-wen1 - Write-enable signal 1
-ren1 - Read-enable input signal 1
-ren2 - Read-enable input signal 2
-clk - Clock signal
-resetn - Synchronous, active-low, reset signal
-dout1 - Output data port 1
-dout2 - Output data port 2
-collision - Indicates collisions among read & write addresses
-Output signals during reset
-dout1 - 0
-dout2 - 0
-collision - 0
+4. Operation and Timing:
+- All operations are synchronous and occur on the rising edge of clk.
+- At each rising edge of clk, the inputs din, wad, wen, rad1, rad2, ren1, ren2 are sampled.
+- Write Operation: If wen is asserted at the rising edge, the value of din is written into the register file entry addressed by wad. The corresponding valid bit for wad is set.
+- Read Operations: If ren1 (or ren2) is asserted at the rising edge, dout1 (or dout2) outputs the data from the addressed register if valid, or the input din if a write to the same address occurs simultaneously (write-through/bypass). If ren1 (or ren2) is deasserted, dout1 (or dout2) outputs zero at that clock edge.
+- Outputs dout1 and dout2 are registered and updated synchronously on the rising edge of clk, reflecting the read data with one clock cycle latency.
+
+5. Validity Tracking:
+- The RF maintains a 32-bit valid bit array, reset to zero synchronously on reset, indicating all entries are initially invalid (never written).
+- Reads to addresses with invalid valid bits produce zero.
+- Writes set the valid bit for the written address.
+
+6. Collision Detection:
+- The collision output is a registered signal updated synchronously on the rising edge of clk.
+- On reset (resetn deasserted), collision is set to zero.
+- Collision is asserted (collision=1) if at least two of the three input addresses (wad, rad1, rad2) are equal and their corresponding enable signals are asserted. Specifically:
+  collision = 1 if (wen && ren1 && wad == rad1) or (wen && ren2 && wad == rad2) or (ren1 && ren2 && rad1 == rad2).
+- Otherwise, collision = 0.
+
+7. Reset Behavior:
+- resetn is a synchronous active-low reset.
+- On the rising edge of clk when resetn is low, dout1, dout2, collision, and valid bits are synchronously reset to zero.
+- During reset, no writes or reads occur; wen, ren1, and ren2 are ignored.
+- Outputs remain zero during reset and until the next clock edge after reset deassertion.
+
+8. Supported Operations per Cycle:
+- The RF supports up to three operations per clock cycle: two reads and one write.
+- It supports zero operations (NOP), one operation, or two operations per cycle.
+- The enables wen, ren1, and ren2 are sampled simultaneously on the rising edge of clk.
+
+9. Default Output Values:
+- During reset, dout1, dout2, and collision outputs are zero.
+- When a read-enable port (ren1 or ren2) is deasserted at the rising clock edge, its corresponding output port produces zero.
+- If a read address corresponds to an unwritten location (valid bit not set), the output is zero.
+- These zero outputs are stable and registered, updated only on clock edges.
+
+10. Signal Naming:
+- The write address and write enable signals are named wad and wen respectively, reflecting the single write port.
+
+This specification aligns with the RTL implementation in unopt.v, which defines DATA_WIDTH as a parameter defaulting to 32, 5-bit wide address ports, synchronous registered read and write operations with valid bit tracking, synchronous active-low reset, and collision detection qualified by enable signals and registered on the clock edge.
```
