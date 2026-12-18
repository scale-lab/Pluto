# Pluto 2.0: Specification Repair Pipeline

Pluto 2.0 extends the original Pluto benchmark suite with a systematic framework for repairing natural language hardware specifications. The pipeline combines LLM-based reasoning, deterministic Python calculations, reference RTL inspection, and human review to generate corrected specifications.

## Pipeline Overview

1. Repair classification
2. Reference RTL inspection
3. Grouping and consolidation
4. Specification repair
5. Human review and Dataset Finalization
6. PPA evaluation

## Stage 1: Repair Classification

**Script:** `repair/pluto_repair_llm_v9.py`

**Purpose:** Determine the appropriate repair action for each previously identified specification error.

**Inputs:**
- `data/pluto_all_nse_results.csv`
- `data/all_prompts.txt`

**Output:**
- `data/repair_decisions_llm_v9_full.csv`

**Methodology:** Classify each finding using the original specification and upstream error explanation.

| Action | Description |
|---|---|
| `DIRECT_FIX` | Unambiguous correction or established convention |
| `PYTHON_FIX` | Deterministic calculation or algorithmic correction |
| `HUMAN_REVIEW` | Unresolved design decision requiring clarification |

An independent `rtl_fixable` flag predicts whether reference RTL may resolve the error. No specifications are modified.

**Execution (from repository root):**

```bash
python Pluto_2_Pipeline/repair/pluto_repair_llm_v9.py \
    --results Pluto_2_Pipeline/data/pluto_all_nse_results.csv \
    --prompts Pluto_2_Pipeline/data/all_prompts.txt \
    --output repair_decisions_llm_v9.csv
```

## Stage 2: Reference RTL Inspection

**Script:** `repair/pluto_rtl_inspection_v7.py`

**Purpose:** Resolve specification errors using explicit reference RTL evidence.

**Inputs:**
- `data/repair_decisions_llm_v9_full.csv`
- `problems/<difficulty>/<benchmark>/unopt.v` (repository-relative)

**Output:**
- `data/rtl_inspection_results_v7_full.csv`

**Methodology:**
- Inspect successful `HUMAN_REVIEW` findings with `rtl_fixable = True`.
- Locate and analyze the corresponding reference RTL.
- Reclassify findings as `DIRECT_FIX` only when explicitly resolved by RTL.
- Extract supporting source lines and record proposed edits.
- Retain unresolved findings and explicit specification–RTL conflicts as `HUMAN_REVIEW`.

**Execution (from repository root):**

```bash
python Pluto_2_Pipeline/repair/pluto_rtl_inspection_v7.py \
    --decisions Pluto_2_Pipeline/data/repair_decisions_llm_v9_full.csv \
    --rtl-root problems \
    --output rtl_inspection_results_v7.csv
```

## Stage 3: Grouping and Consolidation

**Script:** `repair/pluto_spec_repair_v1.py`

**Purpose:** Merge repair classification and RTL inspection results into benchmark-level repair inventories.

**Inputs:**
- `data/repair_decisions_llm_v9_full.csv`
- `data/rtl_inspection_results_v7_full.csv`

**Outputs:**
- `data/grouped_repairs.json`
- `data/repair_summary.csv`

**Methodology:**
- Match findings by benchmark, error category, and error explanation.
- Incorporate successful RTL-based repair proposals.
- Preserve original findings, dependencies, evidence, and repair decisions.
- Identify blockers and assign benchmark-specific error IDs.
- Generate grouped repair inventories and summary statistics.

This stage is deterministic and requires no LLM calls.

**Execution (from repository root):**

```bash
python Pluto_2_Pipeline/repair/pluto_spec_repair_v1.py \
    --decisions Pluto_2_Pipeline/data/repair_decisions_llm_v9_full.csv \
    --rtl-results Pluto_2_Pipeline/data/rtl_inspection_results_v7_full.csv \
    --output-dir spec_repair_v1_results
```

## Stage 4: Specification Repair

**Script:** `repair/pluto_spec_repair_v8_9.py`

**Purpose:** Generate revised specifications using consolidated repair proposals.

**Inputs:**
- `data/grouped_repairs.json`
- Original benchmark `prompt.txt` files
- Reference `unopt.v` files, when available

**Outputs:**
- Per benchmark: `prompt.txt`, `generated_prompt.txt` (on successful generation), `original_prompt.txt`, `repair_log.json`, `unresolved_findings.json`, `human_review.md`, `changes.md`
- Per batch: `repair_summary.csv`, `needs_review.json`, `human_review_summary.csv`

**Methodology:**
- Classify findings as independent, RTL-supported, human-review, or processing issues.
- Generate overlapping candidate repairs through a batched LLM request.
- Execute supported arithmetic calculations locally.
- Greedily select repairs based on newly covered findings, weighting independent repairs by 1.0 and RTL-dependent repairs by 0.75.
- Generate a complete revised specification, retaining unresolved findings for human review.

This stage uses at most two logical API calls per benchmark. Generated specifications require subsequent manual review.

**Execution (from repository root):**

```bash
python Pluto_2_Pipeline/repair/pluto_spec_repair_v8_9.py \
    --input Pluto_2_Pipeline/data/grouped_repairs.json \
    --rtl-root /path/to/original/Pluto/problems \
    --output-dir spec_repair_v8_9_run \
    --all \
    --workers 4
```

The RTL root must contain the original, unrepaired benchmark specifications. Use `--problem` instead of `--all` to select individual benchmarks.
Archived results: results/specification_repair/ contains the original automated repair outputs from batches 01–04 and the retry run, prior to manual review and finalization.


## Stage 5: Human Review and Dataset Finalization

**Scripts:**
- `repair/finalize_benchmark.py`
- `repair/finalize_batch_v3.py`

**Purpose:** Review automated repair drafts, resolve remaining findings, and safely incorporate approved specifications into the benchmark dataset.

**Inputs:**
- Stage 4 generated specifications and repair documentation
- Original specifications
- Reference `unopt.v` and `header.v` files
- Manually approved repair artifacts

**Outputs:** `problems/<difficulty>/<benchmark>/`
- `prompt.txt`
- `original_prompt.txt`
- `generated_prompt.txt`
- `changes.md`
- `repair_report.json`

**Methodology:**
- Conduct LLM-assisted human review of proposed repairs.
- Resolve remaining ambiguities using reference RTL and module headers.
- Remove unsupported requirements and approve corrected specifications.
- Validate original specifications, finding counts, approval status, and repository state.
- Install approved files while preserving original and generated specifications.
- Commit repaired benchmarks individually, leaving zero-finding benchmarks untouched.
- Perform subsequent specification and documentation revisions to standardize final repair records.

**Final results:** The authoritative reviewed specifications and repair documentation are located in `problems/`.

## Stage 6: PPA Evaluation

**Scripts:**
- `evaluation/pluto_ppa_eval_v4.py`
- `evaluation/run_ppa_eval_v4.sh`

**Purpose:** Evaluate the impact of specification repairs on RTL generation, synthesis success, and hardware efficiency.

**Inputs:**
- Original and repaired specifications
- Original Pluto synthesis infrastructure
- SKY130 Liberty file and synthesis container
- OSS CAD Suite

**Outputs:**
- Generated RTL and generation metadata
- Interface inspection and equivalence results
- Area, delay, total power, and gate count measurements
- `comparison.csv`, `summary.json`, and `run_config.json`

**Methodology:**
- Generate RTL from original and repaired specifications using matching LLM settings.
- Inspect elaborated interfaces and parameter defaults using Yosys.
- Measure PPA using Pluto's existing Yosys/OpenSTA synthesis infrastructure.
- Compare generated RTL using EQY.
- Restrict percentage improvements to equivalent pairs with matching interfaces, parameter defaults, and successful synthesis.

**Experimental results:** 52 repaired benchmarks were evaluated, yielding 44 complete PPA pairs and 13 strictly comparable pairs. Synthesis success increased from 84.62% to 92.31%.

**Archived results:** `results/ppa_evaluation/` contains experimental configurations, generated RTL, measurements, and comparison results. Temporary tool workspaces are excluded.

**Implementation notes:** The evaluation scripts retain Oscar-specific environment paths. Equivalence is checked between generated V1 and V2 RTL, rather than independently against reference RTL.
