# Specification Changes: mac

## 1. Automated Repairs

- E006, E014, E027, E035, E046: Defined full unsigned arithmetic precision without intermediate product or accumulation truncation.
- E007, E018, E028, E047: Defined W as a positive integer parameter.
- E048: Clarified the output width expression as 2*W+2 and specified unsigned representation.
- E049: Defined done as zero during reset and until a computation completes.
- Attempted to resolve transaction timing, input sampling, reset timing, and output retention ambiguities using the sequential reference architecture.
- Introduced contradictory requirements regarding sustained start assertion.
- Prescribed a single multiplier, accumulator, internal counter, and three-state FSM.

## 2. Manual Repairs

- E001, E010, E019, E031, E039: Defined rising-edge request sampling and permitted implementation-dependent behavior under sustained start assertion.
- E002, E024, E032, E040: Defined guaranteed acceptance of isolated single-cycle requests without requiring additional handshake signals.
- E004, E012, E022, E033, E042: Defined operand stability requirements from request initiation through computation completion.
- E011, E020, E041: Permitted implementation-dependent support for overlapping requests and requests coincident with completion.
- E003, E013, E021, E034, E043: Permitted implementation-dependent computation latency and sequential, parallel, or pipelined architectures.
- E008, E016, E023, E029, E037, E044: Defined the relationship between done assertion and valid registered dot product results.
- E005, E015, E036, E045: Defined output validity during completion cycles without requiring output retention between completions.
- E009, E017, E025, E026, E030, E038: Defined active-high reset, reset priority, computation cancellation, and output initialization while permitting synchronous or asynchronous reset.
- Restored the default parameter value W = 16.
- Removed contradictory start deassertion requirements.
- Removed prescribed internal multiplier, accumulator, counter, and FSM architecture.
- Converted conflicting RTL timing and control behaviors into explicit implementation allowances.

## 3. Final Status and Evidence

- Original NSE findings: 49
- Findings addressed automatically: 11
- Findings addressed manually: 38
- Unresolved findings: 0
- Human review status: Approved
- Reference files: `header.v`, `unopt.v`, `opt_area.v`, `opt_delay.v`, `opt_power.v`.
- RTL evidence: Common unsigned four-element dot product operation, 2*W+2-bit output, active-high reset, and start/done interface. Existing implementations differ in reset timing, computation latency, operand sampling, overlapping request support, and output retention. These differences are explicitly permitted by the final specification.
- Verification method: Static RTL inspection.
