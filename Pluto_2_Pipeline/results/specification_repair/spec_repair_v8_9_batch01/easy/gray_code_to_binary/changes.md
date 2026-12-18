# easy_gray_code_to_binary_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,9 +1,38 @@
-Given a value, output its index in the standard Gray code sequence. This is known as converting a Gray code value to binary.
+Specification: Gray Code to Binary Index Conversion
 
-Each input value's binary representation is an element in the Gray code sequence, and your circuit should output the index of the Gray code sequence the input value corresponds to.
+Overview:
+This specification defines a hardware module that converts an N-bit binary-reflected Gray code (BRGC) value into its corresponding binary index. The Gray code sequence is defined by the canonical equation G(k) = k XOR (k >> 1), where k is the binary index, '^' denotes bitwise XOR, and '>>' denotes logical right shift. The input 'gray' is an N-bit Gray code word representing G(k), and the output 'bin' is the N-bit binary number equal to the index k.
 
-In the standard encoding the least significant bit follows a repetitive pattern of 2 on, 2 off ( ... 11001100 ... ); the next digit a pattern of 4 on, 4 off ( ... 1111000011110000 ... ); the nth least significant bit a pattern of 2n on 2n off.
+Parameters:
+- DATA_WIDTH (integer): The bit width N of the Gray code input and binary output signals. This parameter defines the size of the input and output vectors.
 
-Input and Output Signals
-gray - Input signal, interpreted as an element of the Gray code sequence
-bin - Index of the Gray code sequence the input corresponds to
+Input Signal:
+- gray [DATA_WIDTH-1:0]: An unsigned N-bit input vector representing a Gray code word from the binary-reflected Gray code sequence defined by G(k) = k ^ (k >> 1). Each bit gray[i] corresponds to the ith bit of the Gray code word, with i=0 as the least significant bit (LSB).
+
+Output Signal:
+- bin [DATA_WIDTH-1:0]: An unsigned N-bit output vector representing the binary index k corresponding to the input Gray code word. The output bin is the decoded binary number such that gray = bin ^ (bin >> 1).
+
+Functional Description:
+- The module converts the input Gray code word 'gray' to its binary index 'bin' using the standard Gray-to-binary decoding algorithm.
+- The conversion is defined by the relation: bin[DATA_WIDTH-1] = gray[DATA_WIDTH-1]; for i from DATA_WIDTH-2 down to 0, bin[i] = bin[i+1] XOR gray[i].
+- Equivalently, each bit bin[i] is computed as the XOR of gray bits from bit i up to the most significant bit.
+
+Bit Pattern Clarification:
+- The Gray code sequence is the binary-reflected Gray code (BRGC) starting at index 0.
+- For example, the least significant bit (LSB) of the Gray code follows a repeating pattern of 0,1,1,0,... corresponding to runs of 2^0 on and 2^0 off.
+- The next bit follows a pattern consistent with gray[i] = bin[i+1] XOR bin[i], resulting in run lengths of 2^1 on and 2^1 off, and so forth for higher bits.
+- The nth least significant bit (where n=0 for LSB) follows a pattern of 2^n on, 2^n off.
+
+Interface and Timing:
+- The conversion is implemented as purely combinational logic with no clock or reset signals.
+- The output 'bin' updates combinationally and immediately upon changes in the input 'gray', with zero cycle latency.
+
+Signal Width and Representation:
+- Both 'gray' and 'bin' are unsigned vectors of width DATA_WIDTH bits, indexed from DATA_WIDTH-1 (MSB) down to 0 (LSB).
+- The output 'bin' represents an unsigned integer in the range 0 to 2^DATA_WIDTH - 1.
+
+Error and Unknown Input Handling:
+- The specification does not define behavior for unknown (X/Z) input bits. Implementations may propagate unknowns or handle them as per design requirements.
+
+Summary:
+Given an N-bit input 'gray' representing a binary-reflected Gray code word G(k), the module outputs the N-bit binary index 'bin' equal to k, computed by the standard Gray-to-binary decoding formula. The interface is parameterized by DATA_WIDTH, with both input and output vectors of equal width, and the conversion is combinational with zero latency.
```
