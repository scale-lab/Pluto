# fibonacci

Approved by user. Static review of original prompt and reference RTL.

No simulation or equivalence verification performed.

```diff
--- original
+++ proposed
@@ -1,5 +1 @@
-Implement a Verilog module to generate the Fibonacci sequence up to n terms, where n is a signed 8-bit integer and each Fibonacci number is a signed 16-bit integer
-
-Input and Output Signals:
-in_0 - Signed 8-bit input representing the desired Fibonacci sequence term index (operational range: typically 0 to 127, with negative values handled as edge cases)
-out - Signed 16-bit output containing the computed Fibonacci sequence value corresponding to the input index (with extended precision for mathematical accuracy)+Implement a combinational Verilog module using the supplied interface: signed in_0[7:0] and signed out[15:0]. For in_0<=0 output zero; for positive n=in_0 output Fibonacci F(n), with F(0)=0, F(1)=1 and F(n)=F(n-1)+F(n-2). Retain the low 16 bits, interpreted as signed two's complement. No clock, reset or handshake is provided.

```
