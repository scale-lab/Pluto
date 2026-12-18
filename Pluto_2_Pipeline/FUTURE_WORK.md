# Pluto 2.0: Limitations and Future Work

This document tracks known limitations, areas of improvement, and future development tasks for the Pluto 2.0 specification repair pipeline. The current implementation establishes an initial framework for specification repair but does not guarantee complete specification correctness or functional equivalence with reference hardware.

## Stage 1: Repair Classification

**Script:** `pluto_repair_llm_v9.py`

### Limitations

- The pipeline assumes upstream NSE findings are valid rather than independently verifying them.
- Repair classifications depend on LLM reasoning and may be inconsistent across similar findings.
- RTL fixability is initially predicted without inspecting the actual RTL.

### TODOs

- [ ] Evaluate classification accuracy against manually labeled findings.
- [ ] Improve consistency across similar error categories.
- [ ] Investigate classification stability across repeated LLM runs.

## Stage 2: Reference RTL Inspection

**Script:** `pluto_rtl_inspection_v7.py`

### Limitations

- RTL inspection is restricted to findings previously classified as `HUMAN_REVIEW` with `rtl_fixable = True`.
- Inspection primarily relies on `unopt.v` rather than all available reference implementations.
- Reference RTL may itself contain errors or inconsistencies.

### TODOs

- [ ] Investigate inspecting all remaining human-review findings.
- [ ] Incorporate `header.v` and optimized reference RTL variants where appropriate.
- [ ] Detect inconsistencies between reference implementations.
- [ ] Develop stronger validation of RTL-supported repair proposals.

## Stage 3: Grouping and Consolidation

**Script:** `pluto_spec_repair_v1.py`

### Limitations

- Text-based matching may introduce ambiguity when findings are duplicated or reformulated.
- Grouping does not fully resolve conflicting repair proposals.

### TODOs

- [ ] Improve duplicate detection and semantic consolidation.
- [ ] Explicitly represent dependencies and conflicts between repairs.

## Stage 4: Specification Repair

**Script:** `pluto_spec_repair_v8_9.py`

### Limitations

- Greedy repair selection maximizes claimed finding coverage rather than independently verified resolution.
- RTL-supported repairs are deprioritized through weighting, could be more strictly deferred.
- Generated specifications sometimes introduce new ambiguities or unsupported requirements.
- No independent automated post-repair verification is performed.

### TODOs

- [ ] Implement stricter prioritization of independent repairs before RTL-supported repairs.
- [ ] Validate actual finding resolution after each selected repair.
- [ ] Recalculate remaining finding coverage after applying repairs.
- [ ] Introduce a post-generation specification verification stage.
- [ ] Detect newly introduced specification errors.

## Stage 5: Human Review and Dataset Finalization

**Scripts:** `finalize_benchmark.py`, `finalize_batch_v3.py`

### Limitations

- Functional correctness is not established through simulation or formal verification.
- Manual review is time-intensive and difficult to scale, currently LLM assisted.

### TODOs

- [ ] Develop a structured interface for reviewing unresolved findings.
- [ ] Automate additional checks currently performed during human review.

## Stage 6: PPA Evaluation

**Script:** `pluto_ppa_eval_v4.py`

### Limitations

- Equivalence is checked between generated V1 and V2 RTL rather than independently against reference RTL.
- Two equivalent generated implementations may both be functionally incorrect.
- Only 13 of the 52 benchmark pairs satisfied the strict PPA comparability criteria, requires more complex equivalency checking

### TODOs

- [ ] Independently compare generated V1 and V2 RTL against reference RTL.
- [ ] Further investigate interface mismatches and unsuccessful equivalence checks.
- [ ] Perform repeated RTL generations to quantify experimental variability.
- [ ] Improve synthesis and equivalence tool error reporting.

## General Pipeline Improvements

- [ ] Introduce a unified pipeline execution script.
- [ ] Replace hardcoded paths with shared configuration files.
- [ ] Track API usage, execution time, and computational cost across stages.
