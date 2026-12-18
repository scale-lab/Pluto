# hard_gradient_descent_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,11 +1,73 @@
-Implement a Verilog module to perform a single step of gradient descent for the weight update. The inputs are the gradient, learning rate, and current weight. The output should be the updated weight.
+Verilog Module Specification: Single Step Gradient Descent Weight Update
 
-Input and Output Signals:
+Parameters:
+- DATA_WIDTH (integer): Bit width of signed fixed-point inputs and outputs representing gradient and weights. Must be >= 2.
+- LR_WIDTH (integer, default 8): Bit width of unsigned fixed-point learning_rate input. Typically smaller than DATA_WIDTH for area optimization.
+- FRAC_BITS (integer, default 8): Number of fractional bits in fixed-point representation for gradient, current_weight, and learning_rate. Must satisfy 0 <= FRAC_BITS < DATA_WIDTH + LR_WIDTH.
 
-clk - Primary system clock signal (positive edge triggered for synchronous operation, frequency-independent design)
-rst - Synchronous reset signal (active high logic, forces deterministic weight initialization to zero state)
-enable - Conditional update enable signal (active high logic, controls when weight updates are applied to the output register)
-gradient - Signed gradient input representing the computed loss function derivative (width: DATA_WIDTH bits, fixed-point format with FRAC_BITS fractional precision)
-learning_rate - Unsigned learning rate hyperparameter controlling update step size (width: LR_WIDTH bits, typically smaller precision for area optimization)
-current_weight - Signed current weight value representing the parameter being updated (width: DATA_WIDTH bits, fixed-point format matching gradient precision)
-updated_weight - Registered signed output weight representing the gradient descent updated parameter (width: DATA_WIDTH bits, synchronized to clock edge with enable control)
+Inputs:
+- clk (wire): Primary system clock signal, positive edge triggered for synchronous operation.
+- rst (wire): Synchronous reset signal, active high logic. On the rising edge of clk, if rst=1, the updated_weight register is synchronously reset to signed zero (all bits zero).
+- enable (wire): Conditional update enable signal, active high logic. Controls when weight updates are applied to the output register.
+- gradient (wire signed [DATA_WIDTH-1:0]): Signed gradient input representing the computed loss function derivative, in fixed-point format with FRAC_BITS fractional bits.
+- learning_rate (wire [LR_WIDTH-1:0]): Unsigned learning rate hyperparameter controlling update step size, in fixed-point format with FRAC_BITS fractional bits (Q-format).
+- current_weight (wire signed [DATA_WIDTH-1:0]): Signed current weight value representing the parameter being updated, in fixed-point format matching gradient precision.
+
+Output:
+- updated_weight (reg signed [DATA_WIDTH-1:0]): Registered signed output weight representing the gradient descent updated parameter. Updated synchronously on the positive edge of clk when enable is high and rst is low.
+
+Functional Description:
+- On each rising edge of clk:
+  - If rst is asserted (rst=1), updated_weight is synchronously reset to signed zero (all bits zero), regardless of enable.
+  - Else if enable is asserted (enable=1), updated_weight is updated with the new weight computed as:
+    updated_weight = current_weight - ((gradient * learning_rate) >>> FRAC_BITS)
+    where:
+      - '*' denotes signed multiplication.
+      - '>>>' denotes arithmetic right shift (signed) by FRAC_BITS bits, implementing fixed-point scaling.
+      - The multiplication is performed with the learning_rate input explicitly sign-extended to a signed value of width LR_EXT_WIDTH = DATA_WIDTH + LR_WIDTH bits before multiplication with the signed gradient.
+      - The intermediate product width is LR_EXT_WIDTH bits, signed.
+      - The subtraction is performed at DATA_WIDTH bits width.
+  - Else (enable=0 and rst=0), updated_weight holds its previous value.
+
+Arithmetic and Fixed-Point Details:
+- gradient and current_weight are signed fixed-point numbers with DATA_WIDTH bits and FRAC_BITS fractional bits.
+- learning_rate is an unsigned fixed-point number with LR_WIDTH bits and FRAC_BITS fractional bits.
+- The multiplication of gradient (signed) and learning_rate (unsigned) is performed by first sign-extending learning_rate to signed LR_EXT_WIDTH bits (LR_EXT_WIDTH = DATA_WIDTH + LR_WIDTH), then multiplying by gradient, producing a signed LR_EXT_WIDTH-bit product.
+- The product is rescaled by arithmetic right shifting by FRAC_BITS bits (using the Verilog '>>>' operator), which implements truncation rounding (floor behavior for negative values).
+- No saturation or round-to-nearest is applied during rescaling.
+- The subtraction current_weight - scaled_update is performed at DATA_WIDTH bits width, with standard two's complement wrap-around behavior on overflow.
+
+State Architecture and Data Flow:
+- The module accepts current_weight as an external input representing the current parameter value to be updated.
+- The updated_weight output is a registered value updated synchronously on clk when enable is asserted.
+- The module does not internally feed back updated_weight to current_weight; it relies on external logic to provide the appropriate current_weight input for each update cycle.
+- If enable is low, updated_weight retains its previous value, and changes in current_weight do not affect updated_weight until enable is asserted.
+
+Timing and Latency:
+- The updated_weight output is registered and updated synchronously on the positive edge of clk.
+- The update latency from input sampling to updated_weight output is one clock cycle.
+- There is no additional pipeline stage.
+
+Clock and Reset:
+- The module uses a single positive edge triggered clock input clk for synchronous operation.
+- The reset rst is synchronous and active high, which initializes updated_weight to zero.
+- No timing or frequency independence guarantees are provided or required.
+
+Overflow and Corner Cases:
+- The multiplication uses an intermediate width of DATA_WIDTH + LR_WIDTH bits to prevent overflow during multiplication.
+- The subtraction uses DATA_WIDTH bits width and follows two's complement wrap-around semantics on overflow.
+- No saturation or error signaling is applied for overflow or underflow.
+- For corner cases such as gradient = -2^(DATA_WIDTH-1), behavior is defined by the intermediate wider multiplication and standard two's complement arithmetic without saturation.
+
+Parameter Constraints:
+- DATA_WIDTH >= 2
+- LR_WIDTH >= 1 and typically smaller than DATA_WIDTH
+- 0 <= FRAC_BITS < DATA_WIDTH + LR_WIDTH
+
+Mixed Signed/Unsigned Arithmetic Handling:
+- The unsigned learning_rate input is explicitly sign-extended to signed LR_EXT_WIDTH bits before multiplication with the signed gradient.
+- The product lr_times_grad is signed with width LR_EXT_WIDTH bits.
+- The arithmetic right shift preserves the signed nature of the scaled update.
+
+Summary:
+This module implements a single step of gradient descent weight update with fixed-point arithmetic, synchronous reset and enable control, registered output, explicit fixed-point scaling and rounding behavior, and defined arithmetic widths and sign handling consistent with the provided RTL implementation.
```
