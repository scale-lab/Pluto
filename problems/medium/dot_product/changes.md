# dot_product

Approved by user. Static review of original prompt and reference RTL.

No simulation or equivalence verification performed.

```diff
--- original
+++ proposed
@@ -1,13 +1 @@
-In this question, implement a module that produces the dot product (scalar product) of two equal-length, single dimensional vectors, A = [a1, a2, a3] and B = [b1, b2, b3].  The module has one 8-bit port, din, that is used for entering the input sequences of numbers.  It also has two outputs, run, and dout, which return computation status and dot product of the inputs, respectively.
-
-Assume the sequence is read in the following order: a1, a2, a3, b1, b2, b3.  A counter can be used to keep track of the sequence of numbers.  Once the 6th number has been registered, output run is asserted, and output dout returns a scalar 18-b unsigned number corresponding to the dot product of the inputs.  In the next cycles, run is de-asserted whereas dout sustains its previous valid value til the next six numbers of input vectors A and B are entered.  At any rising edge of clk, if resetn is logic low, then zero is written to the module's internal registers.  When resetn transitions back from zero to one, run is asserted and dout is produces zero as A · B = 0.
-
-Input and Output Signals
-din - 8-bit unsigned data input word
-clk - Clock signal
-resetn - Synchronous, active low, reset signal
-dout - Output word corresponding to a dot b operation
-run - Single-bit output signal to indicate a new dot product operation
-Output signals during reset
-dout - 0
-run - 1+Compute the unsigned dot product of two three-element vectors. Inputs din[7:0], clk, resetn; outputs dout[17:0] unsigned and run (single bit), both registered. On rising clk edges with resetn low, discard partial groups, set dout=0 and run=1. Otherwise sample din on every rising edge, in repeated groups ordered a1,a2,a3,b1,b2,b3. On the sixth edge publish a1*b1+a2*b2+a3*b3 and set run=1. On other non-reset edges run=0 and dout holds its previous value. The first non-reset edge samples a1 and clears run. No additional enable or handshake is provided.

```
