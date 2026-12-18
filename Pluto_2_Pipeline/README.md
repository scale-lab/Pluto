# Pluto 2.0: Specification Repair Pipeline

Pluto 2.0 extends the original Pluto benchmark suite with a systematic framework for repairing natural language hardware specifications. The pipeline combines LLM-based reasoning, deterministic Python calculations, reference RTL inspection, and human review to generate corrected specifications.

## Pipeline Overview

1. Repair classification
2. Reference RTL inspection
3. Grouping and consolidation
4. Specification repair
5. Human review
6. Dataset finalization
7. PPA evaluation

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

## Stage 5: Human Review

**Purpose:** Review automated repair drafts, resolve remaining findings, and approve corrected specifications.

**Inputs:**
- Stage 4 generated specifications and repair documentation
- Original specifications
- Reference `unopt.v` and `header.v` files

**Outputs:** `results/approved_repairs/<difficulty>/<benchmark>/`
- `prompt.txt`
- `changes.md`
- `repair_report.json`

**Methodology:**
- Compare original and generated specifications.
- Review individual findings and proposed corrections.
- Resolve remaining ambiguities using reference RTL and module headers.
- Remove unsupported requirements and preserve intended hardware functionality.
- Document resolutions, supporting evidence, and verification limitations.
- Manually approve the corrected specification.

This stage relies on static technical review and human approval rather than simulation or formal equivalence verification. Reference RTL and module headers remain unchanged.
results/initial_approved_repairs/<difficulty>/<benchmark>/
**Archived results:** `results/initial_approved_repairs/` contains the initial LLM-assisted, human-approved repair artifacts prior to subsequent specification and documentation revisions. These files are retained for historical reproducibility.

The authoritative final specifications and standardized repair documentation are located in `problems/`. Final `changes.md` files distinguish automated repairs, manual repairs, and final status and evidence.
