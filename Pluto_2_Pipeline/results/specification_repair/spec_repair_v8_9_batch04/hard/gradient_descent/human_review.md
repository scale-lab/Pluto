# Human review: hard_gradient_descent_prompt.txt

These flags are retained even if another repair overlaps. Confirm manually before finalizing.

## E004
Overflow and underflow behavior is unspecified. Subtracting the scaled update from current_weight can exceed the DATA_WIDTH signed range. The design must define wraparound, saturation to signed minimum/maximum, error signaling, or another policy.

Questions: What overflow and underflow behavior should updated_weight implement? Wraparound, saturation, error signaling, or another policy?

## E008
No constraints are supplied for zero, negative, or inconsistent parameter values, such as DATA_WIDTH < 2, LR_WIDTH < 1, FRAC_BITS < 0, or FRAC_BITS exceeding applicable operand widths. These can create illegal vector ranges or invalid shifts.

Questions: What are the valid minimum and maximum values for DATA_WIDTH, LR_WIDTH, and FRAC_BITS?; Should FRAC_BITS be constrained relative to DATA_WIDTH and LR_WIDTH to avoid invalid vector ranges or shifts?

## E020
No overflow policy is defined for multiplication, subtraction, or conversion back to DATA_WIDTH. Required behavior for positive/negative overflow could be wraparound, saturation, truncation, error signaling, or another policy; these produce materially different hardware behavior.

Questions: What overflow behavior should be implemented for multiplication, subtraction, and conversion to DATA_WIDTH? (e.g., wraparound, saturation, truncation, error signaling)


## Draft comments
- The specification does not define overflow or underflow handling policy for updated_weight arithmetic (e.g., wraparound, saturation). The RTL implies two's complement wrap-around behavior.
- Valid ranges and relationships for DATA_WIDTH, LR_WIDTH, and FRAC_BITS parameters are recommended but not fully specified.
- The phrase 'frequency-independent design' is removed as it is not a verifiable hardware requirement.
- The module relies on external logic to provide current_weight input; no internal feedback or iterative weight register is implemented.
- Rounding behavior after fixed-point multiplication is truncation via arithmetic right shift (floor for negative values).
- Mixed signed/unsigned arithmetic is explicitly handled by sign-extending learning_rate before multiplication.
- Reset has priority over enable on the same clock edge.
- When enable is low and rst is low, updated_weight holds its previous value.
- The updated_weight output reflects the updated value computed from inputs sampled at the current rising clock edge with one-cycle latency.
- Corner cases involving minimum signed gradient values are handled by wider intermediate multiplication and standard two's complement arithmetic without saturation.
