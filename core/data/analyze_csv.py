import argparse
import csv
import hashlib
import json
import os
import re
import shutil

from core.synth.synth import run_synth


def safe_name(s: str, max_len: int = 80) -> str:
    s = (s or "").strip()
    s = re.sub(r"\s+", "_", s)
    s = re.sub(r"[^a-zA-Z0-9_.-]+", "", s)
    return (s or "untitled")[:max_len]


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--csv", help="Input CSV path", default="./core/data/logic_code_submissions.csv")
    parser.add_argument(
        '--liberty',
        type=str,
        default="sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib",
        help="Liberty path relative to $PDK_ROOT or absolute."
    )
    parser.add_argument(
        '--target_clock_period',
        type=float,
        default=20.0,
        help="Target clock period in ns (float allowed)."
    )
    parser.add_argument(
        '--output_dir',
        type=str,
        default="./output",
        help="Directory for logs/artifacts."
    )
    parser.add_argument(
        '--output_json',
        type=str,
        default="./core/data/problems_augmented_2.json",
        help="Path to write updated JSON."
    )
    parser.add_argument(
        '--tool',
        type=str,
        default="yosys",
        help="Path to write updated JSON."
    )
    args = parser.parse_args()

    csv_path = args.csv 
    liberty_arg = args.liberty
    tool = args.tool
    output_dir = os.path.abspath(args.output_dir)
    clk_ns = float(args.target_clock_period)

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
 

    out_jsonl = os.path.join(output_dir, "logic_code.jsonl")
    results = []
    with open(csv_path, "r", encoding="utf-8", errors="replace", newline="") as f:
        reader = csv.DictReader(f)
        for i, row in enumerate(reader):
            title = (row.get("Problem Title") or "").strip()
            statement = (row.get("Problem Statement") or "").strip()
            code = (row.get("Submitted Code") or "").strip()
            
            vname = safe_name(title) + ".v"
            vpath = os.path.join(output_dir, vname)

            with open(vpath, "w") as f:
                f.write(code)

            metrics = run_synth(
                design=vpath,
                liberty=liberty,
                tool=tool,
                target_clock_period=clk_ns,
                output_dir=os.path.join(output_dir, f"synth_{vname}")
            )

            print(metrics)
            record = {
                "row_index": i,
                "problem_id": vname,
                "problem_title": title,
                "problem_statement": statement,
                "submitted_code": code,
                "tool": tool,
                "synth_metrics": {
                    "area": metrics["area"],
                    "delay": metrics["delay"],
                    "power": metrics["total_power"]
                },
            }

            with open(out_jsonl, "a", encoding="utf-8") as jf:
                jf.write(json.dumps(record) + "\n")



if __name__ == "__main__":
    main()
