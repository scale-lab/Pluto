# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
"""Compute optimization improvements
"""
import os 
import json
import statistics
from typing import Dict, Any, List
from collections import defaultdict

from huggingface_hub import login
from datasets import load_dataset


def summarize_pluto_improvements(json_path: str):
    with open(json_path, "r") as f:
        data: Dict[str, Any] = json.load(f)

    area_improvements: List[float] = []
    delay_improvements: List[float] = []
    power_improvements: List[float] = []

    area_by_src = defaultdict(list)   
    delay_by_src = defaultdict(list)
    power_by_src = defaultdict(list)

    def classify_source(name: str) -> str:
        if name.startswith("Prob"):
            return "verilogeval"
        if name.startswith("rtllm-") or name.startswith("rtllm_"):
            return "rtllm"
        return "other"

    for name, entry in data.items():
        metrics = entry.get("synth_metrics", {})
        unopt = metrics.get("unopt")
        opt_area = metrics.get("opt_area")
        opt_delay = metrics.get("opt_delay")
        opt_power = metrics.get("opt_power")

        if not unopt:
            continue

        src = classify_source(name)

        if opt_area and unopt.get("area", 0) > 0:
            imp = (unopt["area"] - opt_area["area"]) / unopt["area"]
            area_improvements.append(imp)
            area_by_src[src].append(imp)

        if opt_delay and unopt.get("delay", 0) > 0:
            imp = (unopt["delay"] - opt_delay["delay"]) / unopt["delay"]
            delay_improvements.append(imp)
            delay_by_src[src].append(imp)

        if opt_power and unopt.get("power", 0) > 0:
            imp = (unopt["power"] - opt_power["power"]) / unopt["power"]
            power_improvements.append(imp)
            power_by_src[src].append(imp)

    def summarize(values: List[float]) -> Dict[str, float]:
        if not values:
            return {"mean": float("nan"), "stdev": float("nan"), "n": 0}
        return {
            "mean": statistics.mean(values),
            "stdev": statistics.stdev(values) if len(values) > 1 else 0.0,
            "n": len(values),
        }

    results: Dict[str, Dict[str, Dict[str, float]]] = {}

    results["all"] = {
        "area": summarize(area_improvements),
        "delay": summarize(delay_improvements),
        "power": summarize(power_improvements),
    }

    results["verilogeval"] = {
        "area": summarize(area_by_src["verilogeval"]),
        "delay": summarize(delay_by_src["verilogeval"]),
        "power": summarize(power_by_src["verilogeval"]),
    }

    results["rtllm"] = {
        "area": summarize(area_by_src["rtllm"]),
        "delay": summarize(delay_by_src["rtllm"]),
        "power": summarize(power_by_src["rtllm"]),
    }

    def pretty_print_group(group_name: str, stats_dict: Dict[str, Dict[str, float]]) -> None:
        print(f"\n=== {group_name} ===")
        for metric in ["area", "delay", "power"]:
            stats_m = stats_dict[metric]
            if stats_m["n"] > 0:
                mean_pct = 100.0 * stats_m["mean"]
                std_pct = 100.0 * stats_m["stdev"]
                print(
                    f"{metric.capitalize()} improvement: "
                    f"mean = {mean_pct:.2f}% , std = {std_pct:.2f}% "
                    f"(n = {stats_m['n']})"
                )
            else:
                print(f"{metric.capitalize()} improvement: no data")

    pretty_print_group("All problems", results["all"])
    pretty_print_group("VerilogEval (keys starting with 'prob')", results["verilogeval"])
    pretty_print_group("RTLLM (keys starting with 'rtllm-')", results["rtllm"])

    return results



def main():
    access_token = os.getenv('HF_ACCESS_TOKEN')
    login(token=access_token)
    # dataset = load_dataset("scale-lab/Pluto", , token=access_token)

    summarize_pluto_improvements(
        "./core/data/problems_yosys_sky130.json"
    )


if __name__ == '__main__':
    main()