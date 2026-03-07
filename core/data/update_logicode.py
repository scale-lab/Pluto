#!/usr/bin/env python3
"""
Read a JSON (single object OR list of objects OR JSONL), run synthesis on each
record's submitted_code, and update synth_metrics {area, delay, power}.

Example:
  python update_synth_metrics.py \
    --input_json ./input.json \
    --output_json ./output.updated.json \
    --liberty sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib \
    --target_clock_period 20 \
    --tool yosys \
    --output_dir ./output
"""

import argparse
import json
import os
import re
import sys
from typing import Any, Dict, List, Tuple, Union
from datetime import datetime

from core.synth.synth import run_synth


def safe_name(s: str, max_len: int = 80) -> str:
    s = (s or "").strip()
    s = re.sub(r"\s+", "_", s)
    s = re.sub(r"[^a-zA-Z0-9_.-]+", "", s)
    return (s or "untitled")[:max_len]


def load_json_any(path: str) -> Tuple[Union[Dict[str, Any], List[Dict[str, Any]]], str]:
    """
    Returns (data, fmt) where fmt in {"json", "jsonl"}.
    - If file ends with .jsonl or looks like JSONL -> list of dicts.
    - If JSON parses as dict -> single dict.
    - If JSON parses as list -> list of dicts.
    """
    with open(path, "r", encoding="utf-8", errors="replace") as f:
        raw = f.read().strip()

    # Heuristic for JSONL (multiple lines, each line is JSON object)
    if path.lower().endswith(".jsonl"):
        lines = [ln.strip() for ln in raw.splitlines() if ln.strip()]
        objs = [json.loads(ln) for ln in lines]
        return objs, "jsonl"

    # Try normal JSON
    obj = json.loads(raw)
    if isinstance(obj, dict):
        return obj, "json"
    if isinstance(obj, list):
        return obj, "json"
    raise ValueError("Unsupported JSON top-level type (expected object or array).")


def write_verilog(code: str, out_dir: str, base: str) -> str:
    os.makedirs(out_dir, exist_ok=True)
    vname = safe_name(base) + ".v"
    vpath = os.path.join(out_dir, vname)
    with open(vpath, "w", encoding="utf-8") as f:
        f.write(code)
    return vpath


def update_record_metrics(
    record: Dict[str, Any],
    liberty: str,
    tool: str,
    clk_ns: float,
    output_dir: str,
) -> Dict[str, Any]:
    # Pick a stable name for artifacts
    pid = (record.get("problem_id") or "").strip()
    title = (record.get("problem_title") or "").strip()
    base = pid or title or f"row_{record.get('row_index', 'unknown')}"

    code = (record.get("submitted_code") or "").strip()
    if not code:
        record.setdefault("synth_metrics", {})
        record["synth_metrics"].update({"area": -1, "delay": -1, "power": -1})
        record["synth_error"] = "empty submitted_code"
        return record

    vpath = write_verilog(code, out_dir=output_dir, base=base)

    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S_%f")
    synth_out = os.path.join(output_dir, f"synth_{safe_name(base)}_{timestamp}")
    os.makedirs(synth_out, exist_ok=True)

    try:
        metrics = run_synth(
            design=vpath,
            liberty=liberty,
            tool=tool,
            target_clock_period=clk_ns,
            output_dir=synth_out,
        )

        # Your example uses metrics["total_power"], so map to synth_metrics.power
        area = metrics.get("area", -1)
        delay = metrics.get("delay", -1)
        power = metrics.get("total_power", metrics.get("power", -1))

        record["tool"] = tool
        record["synth_metrics"] = {"area": area, "delay": delay, "power": power}
        record.pop("synth_error", None)
        return record

    except Exception as e:
        record["tool"] = tool
        record["synth_metrics"] = {"area": -1, "delay": -1, "power": -1}
        record["synth_error"] = f"{type(e).__name__}: {e}"
        return record


def main() -> None:
    p = argparse.ArgumentParser()
    p.add_argument("--input_json", required=False, help="Input .json or .jsonl path.", default="./core/data/logic_code.jsonl")
    p.add_argument("--output_json", required=False, help="Output path (.json or .jsonl).",  default="./core/data/logic_code_updated.jsonl")
    p.add_argument(
        "--liberty",
        type=str,
        default="sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib",
        help="Liberty path relative to $PDK_ROOT or absolute.",
    )
    p.add_argument("--target_clock_period", type=float, default=20.0, help="Clock period in ns.")
    p.add_argument("--tool", type=str, default="yosys", help="Synthesis tool (e.g., yosys).")
    p.add_argument("--output_dir", type=str, default="./output", help="Directory for logs/artifacts.")
    args = p.parse_args()

    output_dir = os.path.abspath(args.output_dir)
    clk_ns = float(args.target_clock_period)
    tool = args.tool

    liberty_arg = args.liberty
    if os.path.isabs(liberty_arg):
        liberty = liberty_arg
    else:
        pdk_root = os.getenv("PDK_ROOT")
        if not pdk_root:
            print("ERROR: --liberty is relative but $PDK_ROOT is not set.", file=sys.stderr)
            sys.exit(1)
        liberty = os.path.join(pdk_root, liberty_arg)

    if not os.path.exists(liberty):
        print(f"ERROR: Liberty file not found: {liberty}", file=sys.stderr)
        sys.exit(1)

    data, fmt = load_json_any(args.input_json)

    # Normalize to list for processing
    single_obj = isinstance(data, dict)
    records: List[Dict[str, Any]] = [data] if single_obj else list(data)

    updated: List[Dict[str, Any]] = []
    for rec in records:
        updated.append(update_record_metrics(rec, liberty=liberty, tool=tool, clk_ns=clk_ns, output_dir=output_dir))

    # Write output in same "shape" as input unless output extension forces JSONL
    out_is_jsonl = args.output_json.lower().endswith(".jsonl")

    if out_is_jsonl:
        os.makedirs(os.path.dirname(os.path.abspath(args.output_json)) or ".", exist_ok=True)
        with open(args.output_json, "w", encoding="utf-8") as f:
            for rec in updated:
                f.write(json.dumps(rec) + "\n")
    else:
        out_obj: Union[Dict[str, Any], List[Dict[str, Any]]] = updated[0] if single_obj else updated
        os.makedirs(os.path.dirname(os.path.abspath(args.output_json)) or ".", exist_ok=True)
        with open(args.output_json, "w", encoding="utf-8") as f:
            json.dump(out_obj, f, indent=2)

    # Tiny summary
    n_ok = sum(1 for r in updated if "synth_error" not in r)
    n_fail = len(updated) - n_ok
    print(f"Done. Updated {len(updated)} record(s): {n_ok} ok, {n_fail} failed.")
    if n_fail:
        print("Failures have synth_error populated in the output.")


if __name__ == "__main__":
    main()