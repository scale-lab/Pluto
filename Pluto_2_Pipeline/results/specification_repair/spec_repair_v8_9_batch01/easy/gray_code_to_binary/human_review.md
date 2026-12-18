# Human review: easy_gray_code_to_binary_prompt.txt

These flags are retained even if another repair overlaps. Confirm manually before finalizing.

## E002
Taken together as simultaneous output-bit patterns, these patterns do not define a Gray sequence: consecutive positions can repeat the same multi-bit codeword, and other transitions can change multiple bits. For example, the first two positions have identical low two bits, while the transition from the fourth to fifth position changes both listed bits. A Gray sequence must have unique successive codewords differing by exactly one bit.

Questions: Should the Gray code sequence follow the standard reflected Gray code definition where each successive codeword differs by exactly one bit?; Are the described bit patterns for each bit position accurate, or should they be revised to match a valid Gray code sequence?

## E004
The sequence orientation and exact encoding equation are not specified. "Standard Gray code" is not sufficient for an implementation interface because Gray-code conventions can differ in bit ordering, sequence direction, starting codeword, and whether the relation is G=B^(B>>1). The specification should explicitly define the required relation and index origin.

Questions: What is the exact Gray code encoding equation to be used?; What is the bit ordering (LSB to MSB or MSB to LSB)?; What is the sequence direction and starting codeword?; From which index does the sequence start (e.g., zero)?

## E011
The mathematical notation is malformed/ambiguous: "2n" can mean 2*n, whereas the preceding examples imply a power of two, likely 2^n. In addition, no indexing convention is defined: whether the least-significant bit is n=0 or n=1 changes the formula. Even if corrected to 2^n, a simple equal on/off run-length rule does not describe standard Gray-code bits.

Questions: Does '2n' denote multiplication (2*n) or exponentiation (2^n)?; Is the least significant bit indexed as n=0 or n=1?; Can you provide a precise description or formula for the bit patterns in the standard Gray code sequence?

## E018
The mathematical notation is invalid or ambiguous: "2n" normally means 2 times n, while a run length in this context would likely intend 2^n. More importantly, the claimed run behavior is not true for BRGC bits because each Gray bit is the XOR of two adjacent binary-index bits. The indexing of n is also unspecified: "nth least significant" could be zero-based or one-based.

Questions: Is the 'nth least significant bit' indexing zero-based (n=0 for LSB) or one-based (n=1 for LSB)?; Should the run lengths be powers of two (2^n) rather than multiples (2*n)?; Should the Gray code bits be defined as XOR of adjacent binary bits (standard BRGC) or by the described run-length pattern?; Can you provide a precise mathematical definition or formula for each Gray code bit pattern?

## E021
The phrase does not state the expected behavior for X/Z/unknown input bits in a hardware simulation, nor does it specify whether the circuit must propagate unknowns, produce an unknown result, or use any error indication. This is necessary for a complete RTL-level interface specification.

Questions: How should the circuit behave when the input gray code contains unknown (X/Z) bits? Should the output propagate unknowns, produce an error indication, or use another approach?

## E024
The mathematical notation is ambiguous/incorrect: "2n" can mean 2*n, while the intended run length appears to be 2^n. The indexing of n is also unspecified. If n is one-based (n=1 is the LSB), each run length is 2^n; if n is zero-based, each run length is 2^(n+1). The phase of each bit is additionally omitted, and phase is required to define an index.

Questions: Does '2n' mean 2 multiplied by n or 2 raised to the power n?; Is n zero-based (LSB is n=0) or one-based (LSB is n=1)?; What is the phase (starting bit value) of each bit's pattern in the Gray code sequence?

## E027
The sequence origin and ordering are not explicitly defined. Although conventional reflected Gray code is commonly G(i)=i XOR (i>>1) with G(0)=0, the supplied bit-pattern examples contradict that convention. A decoder cannot unambiguously select between the conventional mapping and the phase-shifted mapping implied by the examples.

Questions: Should the Gray code sequence follow the conventional reflected Gray code definition G(i) = i XOR (i >> 1) with G(0) = 0, or the phase-shifted pattern implied by the examples?

## E031
The shown phase does not match the conventional reflected Gray-code sequence indexed upward from zero. For G(i)=i xor (i>>1), the Gray LSB for indices 0,1,2,... is 0,1,1,0,0,1,1,0,... (01100110...), not 11001100.... The stated pattern is phase-shifted, so it conflicts with the claimed standard encoding unless an unstated sequence origin or indexing convention is intended.

Questions: Is the Gray code sequence indexed starting at zero with G(i) = i xor (i >> 1) as standard reflected Gray code?; If not, what is the intended sequence origin or indexing convention that justifies the stated LSB pattern?


## Draft comments
- The original specification contained incorrect and phase-shifted bit pattern descriptions for the Gray code bits inconsistent with the standard binary-reflected Gray code sequence. These were replaced with accurate definitions based on the canonical Gray code equation G(k) = k ^ (k >> 1).
- The ambiguous expression '2n' was clarified to mean 2^n with zero-based indexing for bits (n=0 for LSB).
- Input and output widths and unsigned representation were explicitly specified, matching the RTL evidence showing a parameter DATA_WIDTH defining vector widths.
- The conversion is combinational with zero latency, as supported by the RTL always_comb block and absence of clock/reset signals.
- The specification does not address handling of unknown or invalid input bits; this remains an open consideration for implementation.
- The original text's references to 'standard Gray code sequence' were replaced with explicit definition of the binary-reflected Gray code and its indexing starting at zero.
- The output 'bin' is defined as the binary index corresponding to the input Gray code word, computed by prefix XOR decoding.
- No contradictory or phase-shifted bit patterns remain; the specification aligns with the RTL implementation and standard Gray code theory.
- Ambiguities and imprecisions in the original text were resolved to produce a clear, unambiguous hardware specification suitable for implementation and verification.
