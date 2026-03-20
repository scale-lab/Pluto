#!/usr/bin/env python3
"""
Compute average Pluto-reference improvements over community submissions.

For each LogicCode submission with matching Pluto references:
- area  is compared against Pluto opt_area.area
- delay is compared against Pluto opt_delay.delay
- power is compared against Pluto opt_power.power (or total_power)

Reported percentage per metric is:

    improvement = 100 * (submission - pluto_ref) / submission

So a positive percentage means Pluto is better (lower metric).

Example output:
    Pluto refs achieve 12.34%, 8.91%, and 5.67% lower area, delay, and power.
"""

from __future__ import annotations

import argparse
import json
from pathlib import Path
from typing import Any, Dict, List
import numpy as np

DEFAULT_LOGIC = "/oscar/data/sreda/mabdelat/Pluto/core/data/logic_code_updated.jsonl"
DEFAULT_PLUTO = "/oscar/data/sreda/mabdelat/Pluto/core/data/problems_yosys_sky130.jsonl"


def safe_pos_float(val: Any) -> float | None:
    try:
        f = float(val)
    except (TypeError, ValueError):
        return None
    if not np.isfinite(f) or f <= 0:
        return None
    return f


def load_pluto_metrics(path: Path) -> Dict[str, Dict[str, Dict[str, float]]]:
    out: Dict[str, Dict[str, Dict[str, float]]] = {}
    with path.open() as f:
        for line in f:
            obj = json.loads(line)
            pid = obj.get("problem_id")
            synth = obj.get("synth_metrics") or {}
            if pid and isinstance(synth, dict):
                out[pid] = synth
    return out


def load_logic_rows(path: Path) -> List[Dict[str, Any]]:
    rows: List[Dict[str, Any]] = []
    with path.open() as f:
        for line in f:
            rows.append(json.loads(line))
    return rows


def get_metric(
    pluto: Dict[str, Dict[str, Dict[str, float]]],
    pid: str,
    variant: str,
    metric_names: List[str],
) -> float | None:
    block = pluto.get(pid, {}).get(variant, {})
    if not isinstance(block, dict):
        return None
    for name in metric_names:
        v = safe_pos_float(block.get(name))
        if v is not None:
            return v
    return None


def mean_pct(vals: List[float]) -> float:
    arr = np.asarray(vals, dtype=float)
    arr = arr[np.isfinite(arr)]
    if arr.size == 0:
        return float("nan")
    return 100.0 * float(arr.mean())


def median_pct(vals: List[float]) -> float:
    arr = np.asarray(vals, dtype=float)
    arr = arr[np.isfinite(arr)]
    if arr.size == 0:
        return float("nan")
    return 100.0 * float(np.median(arr))


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--logic", default=DEFAULT_LOGIC, help="Path to LogicCode jsonl")
    parser.add_argument("--pluto", default=DEFAULT_PLUTO, help="Path to Pluto problems jsonl")
    args = parser.parse_args()

    logic_rows = load_logic_rows(Path(args.logic))
    pluto = load_pluto_metrics(Path(args.pluto))

    area_improvements: List[float] = []
    delay_improvements: List[float] = []
    power_improvements: List[float] = []

    comparable = 0
    missing_logic = 0
    missing_pluto = 0

    for row in logic_rows:
        pid = row.get("problem_id")
        synth = row.get("synth_metrics") or {}
        if not pid or not isinstance(synth, dict):
            missing_logic += 1
            continue

        logic_area = safe_pos_float(synth.get("area"))
        logic_delay = safe_pos_float(synth.get("delay"))
        logic_power = safe_pos_float(synth.get("power"))
        if logic_power is None:
            logic_power = safe_pos_float(synth.get("total_power"))

        if logic_area is None or logic_delay is None or logic_power is None:
            missing_logic += 1
            continue

        pluto_area = get_metric(pluto, pid, "opt_area", ["area"])
        pluto_delay = get_metric(pluto, pid, "opt_delay", ["delay"])
        pluto_power = get_metric(pluto, pid, "opt_power", ["power", "total_power"])

        if pluto_area is None or pluto_delay is None or pluto_power is None:
            missing_pluto += 1
            continue

        # Relative reduction of Pluto vs submission
        area_improvements.append((logic_area - pluto_area) / logic_area)
        delay_improvements.append((logic_delay - pluto_delay) / logic_delay)
        power_improvements.append((logic_power - pluto_power) / logic_power)

        comparable += 1

    mean_area = mean_pct(area_improvements)
    mean_delay = mean_pct(delay_improvements)
    mean_power = mean_pct(power_improvements)

    median_area = median_pct(area_improvements)
    median_delay = median_pct(delay_improvements)
    median_power = median_pct(power_improvements)

    print(f"Total LogicCode submissions: {len(logic_rows)}")
    print(f"Comparable submissions: {comparable}")
    print(f"Missing LogicCode metrics: {missing_logic}")
    print(f"Missing Pluto refs: {missing_pluto}")
    print()

    print("Mean relative improvement of Pluto refs over community submissions:")
    print(f"  Area : {mean_area:.2f}%")
    print(f"  Delay: {mean_delay:.2f}%")
    print(f"  Power: {mean_power:.2f}%")
    print()

    print("Median relative improvement of Pluto refs over community submissions:")
    print(f"  Area : {median_area:.2f}%")
    print(f"  Delay: {median_delay:.2f}%")
    print(f"  Power: {median_power:.2f}%")
    print()

    print(
        "Paper sentence:\n"
        f"Pluto-eval's references achieve {mean_area:.2f}%, {mean_delay:.2f}%, "
        f"and {mean_power:.2f}% lower area, delay, and power, respectively, "
        "on average compared to community-submitted solutions."
    )

    return 0


if __name__ == "__main__":
    raise SystemExit(main())