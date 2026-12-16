# Specification Changes: second_largest

## 1. Automated Repairs

- Defined DATA_WIDTH with a default value of 32.
- Specified equal-width unsigned input and output vectors.
- Defined rising-edge input sampling and output updates.
- Clarified synchronous active-low reset and reset priority over input sampling.
- Specified zero output when fewer than two input values have been sampled.
- Defined duplicate handling, including equal maximum values.
- Clarified that every non-reset rising clock edge supplies a valid input.
- Specified undefined output before the first reset edge.
- Introduced contradictory one-cycle output latency wording.
- Prescribed unnecessary greater-than-or-equal comparison operators.

## 2. Manual Repairs

- E002, E020, E043: Removed contradictory latency wording and clarified that the output includes the input sampled on the current rising edge.
- E004, E012, E035, E045: Clarified duplicate handling without prescribing comparison operators.
- E047: Defined the valid input domain as binary logic values.
- Moved the fewer-than-two-inputs requirement to the opening paragraph.
- Restored the undefined startup behavior specified in the automated draft.
- Removed prescribed internal architecture, reference implementation commentary, and redundant descriptions.

## 3. Final Status and Evidence

- Original NSE findings: 48
- Findings addressed automatically: 40
- Findings addressed manually: 8
- Unresolved findings: 0
- Human review status: Approved
- Reference files: `header.v`, `unopt.v`.
- RTL evidence: DATA_WIDTH defaults to 32; equal-width unsigned ports; synchronous active-low reset clears both tracking registers; strict greater-than comparisons correctly handle duplicate values; dout reflects the second-largest value following each rising edge.
- Verification method: Static RTL inspection.
