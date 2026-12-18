# hard_matrix_vector_mult_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,9 +1,52 @@
-Implement a Verilog module to multiply a 4x4 matrix by a 4x1 vector. The output should be a 4x1 vector. The input and output should be flattened
+Module Name: unopt_model
 
-Input and Output Signals:
+Parameter:
+- parameter int DATA_WIDTH = 4; // Defines the bit-width of each matrix and vector element, must be a positive integer.
 
-clk - Primary system clock signal (positive edge triggered for synchronous operation, frequency-independent design)
-rst - Synchronous reset signal (active high logic, forces deterministic output state initialization)
-matrix_flat - Flattened 4×4 matrix representation as packed vector (16×DATA_WIDTH bits, row-major ordering with signed elements)
-vector_flat - Flattened 4×1 vector representation as packed vector (4×DATA_WIDTH bits, linear ordering with signed elements)
-result_flat - Registered flattened 4×1 result vector as packed output (4×2×DATA_WIDTH bits, extended precision with synchronized timing)
+Ports:
+- input wire clk; // Primary system clock signal, positive edge triggered for synchronous operation.
+- input wire rst; // Synchronous reset signal, active high logic, forces deterministic output state initialization.
+- input wire signed [16*DATA_WIDTH-1:0] matrix_flat; // Flattened 4×4 matrix representation as a signed packed vector.
+- input wire signed [4*DATA_WIDTH-1:0] vector_flat; // Flattened 4×1 vector representation as a signed packed vector.
+- output reg signed [4*2*DATA_WIDTH-1:0] result_flat; // Registered flattened 4×1 result vector as a signed packed output.
+
+Data Packing and Ordering:
+- matrix_flat packs the 16 matrix elements in row-major order, with element matrix[0][0] occupying the least significant DATA_WIDTH bits (bits [DATA_WIDTH-1:0]), element matrix[0][1] occupying bits [2*DATA_WIDTH-1:DATA_WIDTH], continuing similarly up to matrix[3][3] at the most significant bits.
+- vector_flat packs the 4 vector elements in little-endian order, with vector element 0 occupying bits [DATA_WIDTH-1:0], element 1 occupying bits [2*DATA_WIDTH-1:DATA_WIDTH], and so forth.
+- result_flat packs the 4 output elements as concatenated signed vectors, with the row 0 result occupying the least significant 2*DATA_WIDTH bits, row 1 next, up to row 3 at the most significant bits.
+
+Arithmetic Definition:
+- For each output element i in 0 to 3:
+  result[i] = sum_{j=0}^{3} matrix[i][j] * vector[j]
+- Each matrix[i][j] and vector[j] is a signed DATA_WIDTH-bit two's complement number.
+- Multiplication and accumulation are performed using two's complement signed arithmetic.
+- Each product is 2*DATA_WIDTH bits wide.
+- Accumulation is performed with an extended width of 2*DATA_WIDTH + 2 bits (ROW_W) to avoid overflow.
+- The final output elements are truncated to 2*DATA_WIDTH bits by discarding the two most significant bits of the accumulator sum, without saturation or rounding.
+
+Timing and Control:
+- The module operates synchronously with the positive edge of clk.
+- Inputs matrix_flat and vector_flat are sampled on the rising edge of clk.
+- The combinational matrix-vector multiplication is computed from the current inputs.
+- The output result_flat is registered and updated on the rising edge of clk.
+- On the rising edge of clk, if rst is asserted high, result_flat is synchronously reset to all zeros.
+- Reset has priority over normal result registration.
+- The output latency is one clock cycle from input sampling to stable output availability.
+- There is no input-valid, output-valid, or enable signal; inputs are assumed stable at the clock edge, and outputs update every cycle with a latency of one clock cycle.
+
+Signedness and Casting:
+- matrix_flat and vector_flat are declared as signed packed vectors.
+- Each extracted DATA_WIDTH-bit slice from matrix_flat and vector_flat must be treated as signed (either by declaring slices as signed or by explicit casting) to ensure correct signed arithmetic.
+- Multiplication and accumulation use signed arithmetic preserving two's complement semantics.
+- The output result_flat is a signed registered packed vector.
+
+Reset Behavior:
+- On the rising edge of clk, if rst is asserted high, result_flat is synchronously reset to zero.
+- Reset has priority over normal computation.
+- Only the output register result_flat is reset; no internal pipeline or other registers exist or require reset.
+
+Bit Ordering Within Elements:
+- Within each DATA_WIDTH-bit element, bits descend from most significant to least significant bit.
+
+Summary:
+This module, named unopt_model, multiplies a signed 4×4 matrix by a signed 4×1 vector, both flattened into packed vectors with little-endian element ordering (element 0 at least significant bits). The output is a registered signed 4×1 vector with each element truncated to 2*DATA_WIDTH bits from an extended precision accumulator of width 2*DATA_WIDTH + 2 bits. The output is updated synchronously on the rising edge of clk with a synchronous active-high reset that clears the output to zero. The latency from input sampling to output availability is one clock cycle. All arithmetic is performed using two's complement signed operations with explicit signed casting of each extracted element to preserve correct signed behavior.
```
