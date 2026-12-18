# Human review: medium_rtllm_fixed_point_subtractor_prompt.txt

These flags are retained even if another repair overlaps. Confirm manually before finalizing.

## E003
Separate integer and fractional subtraction is underspecified and error-prone because a borrow from the integer portion is required when the minuend fractional field is smaller than the subtrahend fractional field. A correct implementation needs either a full encoded-magnitude subtraction or explicit borrow propagation. No fractional/integer field boundaries are defined other than Q.

Questions: Should the subtraction be implemented as a full N-bit two's complement subtraction to handle borrow implicitly, or should fractional and integer parts be subtracted separately with explicit borrow propagation?; How should borrow between fractional and integer parts be handled if separate subtraction is used?

## E007
This requirement is meaningful only for sign-magnitude representation, which remains unspecified. It also does not define whether negative-zero input encodings are legal, whether they must be normalized before arithmetic, or how comparisons involving negative zero behave.

Questions: What fixed-point number representation is used (sign-magnitude, two's complement, or other)?; Are negative-zero input encodings legal, and if so, how should they be handled?; Should inputs be normalized to avoid negative zero before arithmetic?; How should comparisons involving negative zero behave?

## E009
Q does not itself alter the arithmetic when both operands use the same binary-point position; ordinary N-bit subtraction operates on the stored scaled integers. The specification does not define rounding, truncation, rescaling, guard bits, or any precision-loss behavior. Therefore it does not establish the claimed precision behavior.

Questions: How should the parameter Q influence the subtraction operation beyond operand width?; Should rounding, truncation, or guard bits be implemented to maintain precision?; Is any rescaling or normalization required after subtraction?

## E010
Overflow behavior is unspecified. Addition of magnitudes for opposite-sign subtraction and subtraction near the representable endpoints can exceed the N-bit result range. The required behavior could be wraparound, saturation, overflow indication, or assertion, but none is defined. An N-bit res register also cannot preserve a carry/borrow/overflow bit.

Questions: Should the fixed-point subtractor implement wraparound, saturation, overflow indication, or assertion on overflow/underflow?

## E023
This requirement implies a representation that permits signed zero, such as sign-magnitude or one's-complement. Standard two's-complement has only one zero encoding, so explicit sign-bit correction is unnecessary. The statement conflicts with the lack of a defined numeric representation. If magnitude-based logic is used, zero detection must cover all bits of the final arithmetic result, not merely a sign or magnitude subfield.

Questions: What numeric representation is used for the fixed-point numbers (two's complement, sign-magnitude, or one's complement)?; If a signed-zero representation is intended, should zero detection cover all bits of the result to correctly set the sign bit?

## E025
Overflow and underflow behavior are unspecified. A fixed-width result may wrap modulo 2^N, saturate to the representable minimum/maximum, raise a flag, or use an extended result. These are materially different hardware behaviors and must be defined.

Questions: Should the fixed-point subtractor wrap on overflow/underflow, saturate, raise a flag, or produce an extended-width result?

## E026
The proposed sign-case decomposition is unnecessary and error-prone for a two's-complement fixed-point subtractor. A signed N-bit subtraction is the standard architecture. If the intent is sign-magnitude arithmetic instead, the specification must define operand encoding, magnitude comparison, magnitude subtraction ordering, normalization, signed-zero encoding, and conversion rules.

Questions: Should the fixed-point subtractor use standard two's-complement signed arithmetic or sign-magnitude arithmetic with explicit encoding and normalization rules?

## E030
No overflow/underflow policy is specified. An N-bit signed subtraction can require N+1 bits. The design could wrap modulo 2^N, saturate, flag overflow, or use another policy; these produce different results and must be defined.

Questions: What overflow/underflow policy should the fixed-point subtractor implement? Wraparound modulo 2^N, saturation, overflow flagging, or another method?

## E034
The method for detecting zero is not specified. It must be based on the full arithmetic result before any truncation, saturation, or sign manipulation. Detecting zero after an overflowed/truncated N-bit result could incorrectly report zero.

Questions: Should zero detection be performed on the full arithmetic result before any truncation or saturation, or on the truncated N-bit result?

## E042
This is correct only for sign-magnitude-style reasoning: a - (-b) has magnitude |a| + |b|. However, the specification does not define sign-magnitude encoding. Under two's-complement, directly extracting and adding bit-field 'absolute values' requires special handling for the most-negative value, whose positive magnitude is not representable in N signed bits.

Questions: What numeric encoding is used for inputs a and b?; How should the subtraction handle the most-negative value if two's complement encoding is used?

## E044
This requirement implies a separate sign representation such as sign-magnitude or one's-complement. In standard two's-complement, zero is already uniquely all zeros and no explicit sign correction is needed. The requirement is therefore incompatible with an unspecified encoding and does not define how negative zero input operands are treated if sign-magnitude or one's-complement is intended.

Questions: What fixed-point number encoding is used for inputs and outputs (e.g., two's complement, sign-magnitude, one's complement)?; If sign-magnitude or one's complement is used, how should negative zero inputs be handled?

## E047
No overflow behavior is specified. N-bit subtraction can overflow for signed fixed-point operands, particularly when subtracting opposite signs. The design must define wraparound/modulo behavior, saturation, an overflow flag, widened internal arithmetic, or an assertion that overflow cannot occur.

Questions: Should the fixed-point subtractor implement wraparound (modulo) arithmetic, saturation, overflow flagging, or another overflow handling method?

## E050
Q has no defined operational role in the required subtraction. For aligned fixed-point operands with the same Q, subtraction is a plain N-bit signed subtraction; no fractional/integer partitioning is needed. The specification does not state required constraints such as 0 <= Q < N, nor whether operands can have differing binary-point positions.

Questions: Should Q be constrained such that 0 <= Q < N?; Should operands a and b always have the same Q value?; Does Q affect the subtraction operation beyond defining fixed-point format alignment?

## E052
No overflow policy is specified. N-bit subtraction can overflow, for example most-negative minus positive in two's-complement representation. Required behavior must be defined as wraparound, saturation, overflow flag generation, or a wider result.

Questions: What overflow behavior should the fixed_point_subtractor implement: wraparound, saturation, overflow flag generation, or wider result output?

## E055
The phrase is structurally ambiguous and can lead to an incorrect implementation that independently subtracts fields. Borrow/carry must propagate from the fractional field into the integer field. The widths of those fields are only implied as Q and N-Q and no sign-bit placement or encoding is defined.

Questions: What is the sign-bit position and encoding scheme for the fixed-point operands a and b?; Should borrow/carry propagate across fractional and integer parts as a single N-bit subtraction?

## E056
For a - b, this arithmetic statement is correct only conceptually, but it is inconsistent with the subsequent required sign comparison. The sum of a positive magnitude and a negative operand's magnitude is positive, barring overflow; no magnitude comparison is relevant.

Questions: Should the subtraction for operands with different signs be implemented as addition of magnitudes with sign determined by magnitude comparison, or as direct subtraction with sign determined by arithmetic result?

## E061
Merely declaring Q and N does not ensure accuracy. With equal-Q fixed-point inputs, subtraction retains Q fractional bits exactly only when the mathematical result is representable. The specification omits overflow, rounding, truncation, saturation, and guard-bit requirements, so precision and out-of-range behavior are undefined.

Questions: How should overflow be handled (e.g., wrap-around, saturation, error)?; What rounding or truncation policy should be applied to maintain precision?; Are guard bits required to preserve accuracy during subtraction?


## Draft comments
- The specification assumes sign-magnitude encoding as confirmed by RTL evidence, which differs from conventional two's complement fixed-point arithmetic.
- The subtraction logic explicitly handles sign bits and magnitudes separately, including zero sign normalization.
- Parameter constraints ensure valid fixed-point format with sign bit and fractional bits.
- No clock or reset signals are present; the design is purely combinational with output continuously driven from internal register.
- Overflow, rounding, saturation, and guard bits are not handled; results wrap naturally in fixed-width arithmetic.
- The parameter Q defines fractional bits but does not affect the bit-level subtraction operation.
- Magnitude comparisons are unsigned on magnitude bits only, not signed numeric comparisons of full vectors.
- Zero detection and normalization ensure consistent positive zero representation.
- Ambiguities in original specification regarding numeric encoding, sign handling, and arithmetic are resolved by explicit sign-magnitude definition and logic.
- No explicit overflow or saturation policy is defined; users should be aware of wraparound behavior.
