# pipelined_fir

Approved by user. Static review of original prompt and reference RTL.

Delay RTL adds three extra edges; area/power hardcode default coefficients.

```diff
--- original
+++ proposed
@@ -1,8 +1 @@
-Implement a 4-tap pipelined FIR filter with 8-bit coefficients and 8-bit input data. 
-
-Input and Output Signals:
-
-clk - Primary system clock signal (positive edge triggered for synchronous filter operation, frequency-independent design)
-rst - Synchronous reset signal (active high logic, forces complete filter state initialization to zero)
-x - 8-bit input signal sample stream (continuous sample sequence for real-time filtering applications)
-y - Registered 16-bit filtered output signal (extended precision with one clock cycle latency for pipelined operation)+Implement a four-tap FIR filter with clk, rst, x[7:0] and registered y[15:0]. Signed eight-bit coefficient parameters h0=2,h1=3,h2=1,h3=4. Interpret x and previous samples as signed two's-complement values. Active-high asynchronous rst clears sample history and y. At each non-reset rising edge sample x[n] and update y to the low 16 bits of h0*x[n]+h1*x[n-1]+h2*x[n-2]+h3*x[n-3], with pre-reset history replaced by zeros. Output bits represent signed two's-complement arithmetic; no saturation or overflow flag. This timing describes the unoptimized reference.

```
