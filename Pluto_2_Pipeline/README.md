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
