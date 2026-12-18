# hard_bubble_sort_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,12 +1,35 @@
-Design a module that implements the bubble sort algorithm within one cycle.  The module takes three inputs:  din, which corresponds to a BITWIDTH-bit unsigned word;  sortit, a 1-bit signal that is asserted in order to start a new sort operation;  and resetn, a synchronous, active-low reset signal.  The module's output is a (8*BITWIDTH+1)-bit unsigned bitstream that corresponds to a sorted vector of (8*BITWIDTH) unsigned words, which were stored in the module's memory when the input sortit is asserted. 
+Design a hardware module that implements the bubble sort algorithm on a fixed set of eight unsigned words, each of BITWIDTH bits, within one clock cycle. The module has four inputs and one output:
 
-Input sortit is an asynchronous signal, coming from another module.  Assume there's no need to flop it.  Inputs are registered only when sortit = 0 and ignored otherwise.  Output dout is valid only when sortit = 1.  That is, the sorted vector is produced only when sortit = 1, or else dout is expected to produce zero.  The output vector is sorted in a descending order.  The BITWIDTH most significant bits correpond to the smallest value whereas the BITWIDTH least significant bits correspond to the largest value.
+Inputs:
+- din: an unsigned input word of BITWIDTH bits.
+- sortit: a 1-bit control signal that, when asserted (logic high), initiates the sorting operation on the previously captured data.
+- clk: the clock signal.
+- resetn: a synchronous, active-low reset signal.
 
-Input and Output Signals
-din - Unsigned data input word
-sortit - Sort input bit
-clk - Clock signal
-resetn - active low, reset signal
-dout - Output word corresponding to the sorted, concantenated memory-stored values when sortit is asserted
-Output signals during reset
-dout - 0
+Output:
+- dout: an unsigned bitstream of width (8*BITWIDTH + 1) bits. The most significant bit (bit 8*BITWIDTH) is always zero and serves as unused padding. The remaining 8*BITWIDTH bits represent the sorted vector of eight BITWIDTH-bit words stored in the module's internal memory.
+
+Functional Description:
+- Parameter BITWIDTH is a positive integer with a minimum legal value of 1.
+- The module contains an internal memory array 'mem' of depth eight, each entry BITWIDTH bits wide, to store input words.
+- When resetn is asserted low, on the rising edge of clk, the internal memory 'mem', the address counter 'addr', and the output register 'dout' are synchronously reset to zero. Reset has priority over all other operations.
+- When resetn is high and sortit is low (0), the module captures input words from 'din' sequentially into 'mem' at the address specified by a 3-bit internal address counter 'addr'. The address counter increments by one on each rising clock edge while sortit=0, thereby capturing exactly eight input words over eight clock cycles. Inputs are ignored when sortit=1.
+- When sortit is asserted high (1), input capture halts. The module performs a combinational bubble sort on the eight stored words in 'mem' in descending order (largest to smallest) within the same clock cycle. The sorted data is stored back into 'mem'.
+- The output 'dout' is updated synchronously on the rising edge of clk with the sorted vector concatenated as follows: dout = {1'b0, s_data[7], s_data[6], s_data[5], s_data[4], s_data[3], s_data[2], s_data[1], s_data[0]}, where s_data is the sorted array with s_data[0] being the largest value and s_data[7] the smallest.
+- The output vector is sorted in descending order by value, but the concatenation places the smallest value in the most significant BITWIDTH bits and the largest value in the least significant BITWIDTH bits.
+- The output 'dout' is valid only during clock cycles when sortit=1; otherwise, dout outputs zero.
+- The input signal 'sortit' is asynchronous but is used synchronously within the module by gating memory writes and output updates inside clocked always_ff blocks, ensuring no metastability or asynchronous glitches occur.
+
+Signal Mapping and Bit Indexing:
+- dout is a (8*BITWIDTH + 1)-bit vector, with bit indices [8*BITWIDTH:0].
+- Bit 8*BITWIDTH (the most significant bit) is always zero.
+- The remaining bits [8*BITWIDTH-1 : 0] are partitioned into eight BITWIDTH-bit fields.
+- For i in 0 to 7, dout[(8 - i)*BITWIDTH - 1 -: BITWIDTH] corresponds to s_data[i], where s_data[0] is the largest sorted word (least significant bits) and s_data[7] is the smallest sorted word (most significant bits).
+
+Timing and Protocol:
+- The module operates synchronously with clk.
+- Input data is captured only when sortit=0, one word per clock cycle, for exactly eight cycles.
+- Sorting and output update occur combinationally within one clock cycle when sortit=1, with the sorted output registered and valid on the rising edge of clk.
+- During reset (resetn=0), all internal state and output are cleared synchronously.
+
+This specification ensures unambiguous behavior, consistent interface sizing, and timing semantics aligned with the provided RTL implementation.
```
