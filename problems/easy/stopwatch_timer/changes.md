# Specification Changes: stopwatch_timer

## 1. Automated Repairs

- Defined DATA_WIDTH with a default value of 16 and MAX with a default value of 99.
- Specified signal directions, widths, signedness, and control polarities.
- Defined rising-edge sampling and level-sensitive start and stop controls.
- Specified synchronous active-high reset.
- Defined reset, stop, and start priority.
- Specified count retention while stopped, including when count equals MAX.
- Clarified that starting an already-running timer does not reset the count.
- Defined the counter range and parameter-dependent width requirements.
- Introduced contradictory rollover conditions requiring start to remain asserted.
- Left first-increment timing ambiguous.
- Left initial behavior before reset unspecified.

## 2. Manual Repairs

- E004, E025, E034, E043: Explicitly defined the first increment on the rising edge that samples start high, provided reset and stop are low.
- E006, E008, E018, E022, E024, E039, E047: Corrected rollover semantics to occur on enabled counting edges regardless of whether start remains asserted.
- E011, E019, E040: Defined initial behavior before the first reset edge as unspecified.
- Clarified that DATA_WIDTH must be positive and MAX must be nonnegative and representable by DATA_WIDTH bits.
- Clarified that no running-state output is provided.
- Removed prescribed internal register architecture and redundant descriptions.

## 3. Final Status and Evidence

- Original NSE findings: 52
- Findings addressed automatically: 38
- Findings addressed manually: 14
- Unresolved findings: 0
- Human review status: Approved
- Reference files: `header.v`, `unopt.v`.
- RTL evidence: DATA_WIDTH defaults to 16 and MAX defaults to 99; synchronous active-high reset; reset takes priority over stop and start; the start || state condition enables counting; rollover occurs when the current count equals MAX on an enabled counting edge.
- Verification method: Static RTL inspection.
