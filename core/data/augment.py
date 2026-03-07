# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
#!/usr/bin/env python3
"""Augment JSON dataset with synth metrics
"""
import os
import sys
import json
import argparse
import pathlib

from datetime import datetime

from core.synth.synth import run_synth
from core.eval.dataset import read_json_file


def ensure_dir(path) -> None:
    pathlib.Path(path).mkdir(parents=True, exist_ok=True)

def materialize_verilog(candidate_value: str, out_dir: str, stem: str) -> str:
    if candidate_value and os.path.exists(candidate_value) and os.path.isfile(candidate_value):
        return os.path.abspath(candidate_value)

    ensure_dir(out_dir)
    out_path = os.path.join(out_dir, f"{stem}.v")
    with open(out_path, "w") as f:
        f.write(candidate_value if candidate_value is not None else "")
    return out_path


def main():
    parser = argparse.ArgumentParser(
        description="Synthesize opt_area/opt_delay/opt_power for each JSON entry and attach metrics."
    )
    parser.add_argument(
        '--json',
        type=str,
        required=False,
        default="./core/data/problemstb0.2.json",
        help="Path to input JSON dataset (dict keyed by name, each with opt_area/opt_delay/opt_power strings)."
    )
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

    json_path = os.path.abspath(args.json)
    liberty_arg = args.liberty
    tool = args.tool
    output_dir = os.path.abspath(args.output_dir)
    clk_ns = float(args.target_clock_period)

    ensure_dir(output_dir)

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

    try:
        data = read_json_file(json_path)
    except Exception as e:
        print(f"ERROR: Failed to read JSON {json_path}: {e}", file=sys.stderr)
        sys.exit(1)

    if not isinstance(data, dict):
        print("ERROR: Expected top-level JSON to be a dict keyed by sample name.", file=sys.stderr)
        sys.exit(1)

    tmp_root = os.path.join(output_dir, "tmp_synth")
    ensure_dir(tmp_root)

    for name, sample in data.items():
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S_%f")
        sample_tmp = os.path.join(tmp_root, f"{name.replace(os.sep, '_')}_{timestamp}")
        ensure_dir(sample_tmp)

        variants = {}
        for key in ("opt_area", "opt_delay", "opt_power", "unopt"):
            if key in sample and sample[key] is not None:
                variants[key] = materialize_verilog(sample[key], sample_tmp, key)
                
        
        synth_metrics = sample.setdefault("synth_metrics", {})

        for key, vpath in variants.items():
            try:
                metrics = run_synth(
                    design=vpath,
                    liberty=liberty,
                    tool=tool,
                    target_clock_period=clk_ns,
                    output_dir=os.path.join(output_dir, key)
                )
            except Exception as e:
                synth_metrics[key] = {
                    "area": None,
                    "delay": None,
                    "power": None,
                    "error": f"{type(e).__name__}: {e}",
                }
                print(f"[{name}] {key}: synthesis failed: {e}", file=sys.stderr)
                continue

            synth_metrics[key] = {
                "area": metrics.get("area"),
                "delay": metrics.get("delay"),
                "power": metrics.get("total_power"),
            }
            print(f"[{name}] {key}: area={metrics.get('area')} delay={metrics.get('delay')} power={metrics.get('total_power')}")
        
    out_json = os.path.abspath(args.output_json)
    try:
        with open(out_json, "w") as f:
            json.dump(data, f, indent=2)
        print(f" Wrote updated JSON to: {out_json}")
    except Exception as e:
        print(f"ERROR: Failed to write updated JSON: {e}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
