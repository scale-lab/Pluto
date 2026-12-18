# easy_basic_alu_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,13 +1,53 @@
-Design a simple Arithmetic Logic Unit (ALU) which performs a set of operations on two input operands a and b. The outputs of each operation are sent to the corresponding output signal - a_plus_b, a_minus_b, not_a, a_and_b, a_or_b, and a_xor_b.
+Arithmetic Logic Unit (ALU) Specification:
 
-The ALU is an important part of many modern computing systems. Conventional ALUs receive two operands from an external control unit, as well as an opcode which determines the type of calculation to perform. For this question, we've simplified the behavior such that the ALU produces all outputs at once.
+Overview:
+Design a simple Arithmetic Logic Unit (ALU) that performs a fixed set of operations on two input operands, 'a' and 'b'. The ALU produces all operation results simultaneously as combinational outputs.
 
-Input and Output Signals
-a - First operand input
-b - Second operand input
-a_plus_b - Output a plus b
-a_minus_b - Output a minus b
-not_a - Output not a (ones complement)
-a_and_b - Output a bitwise-and b
-a_or_b - Output a bitwise-or b
-a_xor_b - Output a exclusive-or b
+Parameter:
+- DATA_WIDTH: Integer parameter specifying the bit-width of all input operands and output signals. Default value is 32.
+
+Inputs:
+- a: Unsigned binary vector input operand of width DATA_WIDTH bits.
+- b: Unsigned binary vector input operand of width DATA_WIDTH bits.
+
+Outputs:
+- a_plus_b: Unsigned binary vector output of width DATA_WIDTH bits representing the sum of 'a' and 'b'. The addition is performed modulo 2^DATA_WIDTH, i.e., the result is the lower DATA_WIDTH bits of the sum, with any carry-out discarded.
+- a_minus_b: Unsigned binary vector output of width DATA_WIDTH bits representing the difference 'a - b'. The subtraction is performed modulo 2^DATA_WIDTH, i.e., wrap-around behavior on underflow with no borrow or overflow indication.
+- not_a: Unsigned binary vector output of width DATA_WIDTH bits representing the bitwise one's complement (bitwise NOT) of input 'a'.
+- a_and_b: Unsigned binary vector output of width DATA_WIDTH bits representing the bitwise AND of inputs 'a' and 'b'.
+- a_or_b: Unsigned binary vector output of width DATA_WIDTH bits representing the bitwise OR of inputs 'a' and 'b'.
+- a_xor_b: Unsigned binary vector output of width DATA_WIDTH bits representing the bitwise exclusive OR (XOR) of inputs 'a' and 'b'.
+
+Signal Properties:
+- All inputs and outputs are 2-state logic vectors (no 4-state logic) of width DATA_WIDTH bits.
+- Inputs 'a' and 'b' have equal widths defined by DATA_WIDTH.
+- All outputs have the same width DATA_WIDTH as the inputs.
+
+Operation Semantics:
+- Arithmetic operations (addition and subtraction) are unsigned and performed modulo 2^DATA_WIDTH.
+- Bitwise operations (NOT, AND, OR, XOR) are performed bitwise on the DATA_WIDTH-bit vectors.
+
+Timing and Clocking:
+- The ALU is purely combinational with no clock, reset, enable, or valid signals.
+- All outputs are combinationally derived directly from inputs 'a' and 'b'.
+- Outputs update immediately and simultaneously in response to any changes on inputs.
+
+Interface Summary:
+- Parameter: DATA_WIDTH (default 32)
+- Inputs:
+  - a: input [DATA_WIDTH-1:0], unsigned
+  - b: input [DATA_WIDTH-1:0], unsigned
+- Outputs:
+  - a_plus_b: output [DATA_WIDTH-1:0], unsigned, a + b modulo 2^DATA_WIDTH
+  - a_minus_b: output [DATA_WIDTH-1:0], unsigned, a - b modulo 2^DATA_WIDTH
+  - not_a: output [DATA_WIDTH-1:0], unsigned, bitwise NOT of a
+  - a_and_b: output [DATA_WIDTH-1:0], unsigned, bitwise AND of a and b
+  - a_or_b: output [DATA_WIDTH-1:0], unsigned, bitwise OR of a and b
+  - a_xor_b: output [DATA_WIDTH-1:0], unsigned, bitwise XOR of a and b
+
+Notes:
+- No overflow, carry-out, borrow, saturation, or status flags are provided.
+- No handling of unknown (X) or high-impedance (Z) states is specified; implementation assumes 2-state logic.
+- The ALU module interface and behavior are consistent with the provided RTL evidence, which defines a parameterized 32-bit unsigned combinational ALU.
+
+This specification fully defines the operand widths, signedness, output widths, operation semantics, and timing behavior necessary for unambiguous implementation and verification of the ALU described.
```
