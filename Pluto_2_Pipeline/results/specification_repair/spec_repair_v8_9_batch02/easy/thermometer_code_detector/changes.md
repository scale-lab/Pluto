# easy_thermometer_code_detector_prompt.txt

DRAFT_NEEDS_REVIEW

```diff
--- original
+++ corrected
@@ -1,7 +1,27 @@
-Thermometer (a.k.a. unary) coding is frequently used in digital systems applications to represent a natural number.  In a thermometer code, a N-bit binary number is represented by a (2 ** N)-bit digital word, which has m zeros followed by (N - m) ones or vice-versa.
+Thermometer (a.k.a. unary) coding is frequently used in digital systems applications to represent a natural number. In a thermometer code, an N-bit binary number is represented by a 2**N-bit digital word, which has m zeros followed by (2**N - m) ones or vice-versa.
 
-Implement a thermometer code detector.  The module has two ports, codeIn and isThermemeter.  The former is a DATA_WIDTH-bit unsigned binary word, and the latter is the signal that indicates whether or not the input is a thermometer code.  The circuit must support both types of thermometer representations.  For instance, for an input word that is N-bit long, the detector must detect thermometer representations that use m zeros followed by (N - m) ones or m ones followed by (N - m) zeros.  Output isThermemeter is one when a thermometer word is detected at the input and zero otherwise.
+Implement a thermometer code detector module with the following interface and behavior:
 
-Input and Output Signals
-codeIn - Thermometer input word
-isThermometer - Output bit that indicates whether or not an input word is a thermometer code
+Parameters:
+- N: integer parameter representing the binary-value width.
+
+Ports:
+- codeIn: input port, a 2**N-bit unsigned binary word representing the thermometer code input.
+- isThermometer: output port, a 1-bit signal that indicates whether or not the input word is a valid thermometer code.
+
+Functionality:
+- The detector must support both types of thermometer representations:
+  - m zeros followed by (2**N - m) ones
+  - m ones followed by (2**N - m) zeros
+- For an input word of length 2**N bits, the detector asserts isThermometer to 1 when the input matches either thermometer code pattern, and 0 otherwise.
+
+Input and Output Signals:
+- codeIn: Thermometer input word, a 2**N-bit unsigned vector.
+- isThermometer: Output bit that indicates whether or not the input word is a thermometer code.
+
+Notes:
+- The parameter N must be defined and set appropriately by the user of the module.
+- The legal range and parameterization mechanism for N should be specified in the implementation environment.
+- The behavior for N=0 or codeIn width=1 is implementation-dependent and should be handled accordingly.
+
+This specification clarifies that the input width corresponds to 2**N bits, aligning the interface with the thermometer code definition.
```
