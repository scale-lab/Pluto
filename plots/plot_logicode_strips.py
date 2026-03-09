#!/usr/bin/env python3
# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.
# BSD-style license in LICENSE in repo root.
"""
One-figure, horizontal "category strip" plot:
Area / Delay / Power ratios all on the same axes (like a strip/swarm plot),
with log x-scale and Better/Worse regions split at x=1.

Outputs: ratio_strips_horizontal.{pdf,png}
"""

from __future__ import annotations

import argparse
import json
from pathlib import Path
from typing import Any, Dict, List, Tuple

import numpy as np
import matplotlib as mpl
import matplotlib.pyplot as plt
import matplotlib.ticker as mticker

DEFAULT_LOGIC = "/oscar/data/sreda/mabdelat/Pluto/core/data/logic_code_updated.jsonl"
DEFAULT_PLUTO = "/oscar/data/sreda/mabdelat/Pluto/core/data/problems_yosys_sky130.jsonl"
DEFAULT_OUT_DIR = "/oscar/data/sreda/mabdelat/Pluto/plots"

AREA_COLOR  = "#8BCB8E"   # soft green
DELAY_COLOR = "#F2C572"   # soft amber
POWER_COLOR = "#C8A8D9"   # soft lavender

mpl.rcParams.update({
    "font.size": 8.5,
    "axes.labelsize": 9.5,
    "axes.titlesize": 9.5,
    "xtick.labelsize": 8.5,
    "ytick.labelsize": 9,
    "axes.linewidth": 0.8,
    "xtick.major.width": 0.8,
    "ytick.major.width": 0.8,
    "xtick.minor.width": 0.5,
    "ytick.minor.width": 0.5,
    "xtick.major.size": 3.2,
    "ytick.major.size": 0,
    "xtick.minor.size": 2.0,
    "legend.fontsize": 8.5,
    "pdf.fonttype": 42,
    "ps.fonttype": 42,
    "savefig.bbox": "tight",
})

# ----------------------------
# IO + metric helpers
# ----------------------------
def load_pluto_metrics(path: Path) -> Dict[str, Dict[str, Dict[str, float]]]:
    out: Dict[str, Dict[str, Dict[str, float]]] = {}
    with path.open() as f:
        for line in f:
            obj = json.loads(line)
            pid = obj.get("problem_id")
            synth = obj.get("synth_metrics") or {}
            if not pid or not isinstance(synth, dict):
                continue
            out[pid] = synth
    return out


def load_logic_submissions(path: Path) -> List[Dict[str, Any]]:
    rows: List[Dict[str, Any]] = []
    with path.open() as f:
        for line in f:
            rows.append(json.loads(line))
    return rows


def safe_pos_float(val: Any) -> float | None:
    try:
        f = float(val)
    except (TypeError, ValueError):
        return None
    if not np.isfinite(f) or f <= 0:
        return None
    return f


def get_pluto_metric(pluto: Dict[str, Dict[str, Dict[str, float]]], pid: str, variant: str, metric: str) -> float | None:
    block = pluto.get(pid, {}).get(variant, {})
    if not isinstance(block, dict):
        return None
    return safe_pos_float(block.get(metric))


def get_pluto_metric_any(pluto: Dict[str, Dict[str, Dict[str, float]]], pid: str, variant: str, metrics: List[str]) -> float | None:
    block = pluto.get(pid, {}).get(variant, {})
    if not isinstance(block, dict):
        return None
    for m in metrics:
        v = safe_pos_float(block.get(m))
        if v is not None:
            return v
    return None


# ----------------------------
# Plot helpers
# ----------------------------
def nice_log_ticks(ax):
    ax.xaxis.set_major_locator(mticker.LogLocator(base=10))
    ax.xaxis.set_minor_locator(mticker.LogLocator(base=10, subs=np.arange(2, 10) * 0.1))
    ax.xaxis.set_minor_formatter(mticker.NullFormatter())

    def _fmt(x, pos):
        if x <= 0:
            return ""
        if np.isclose(x, 1.0):
            return "1"
        exp = np.log10(x)
        if np.isclose(exp, round(exp)):
            if x < 1:
                return f"{x:.1f}".rstrip("0").rstrip(".")
            return f"{int(x)}"
        return ""
    ax.xaxis.set_major_formatter(mticker.FuncFormatter(_fmt))

def compute_shared_xlim(arrs: List[np.ndarray], p_hi: float, force_left_decades: float) -> Tuple[float, float]:
    # left keeps empty "better" visible
    left = 10 ** (-force_left_decades)

    # right from max percentile across arrays, snapped to decade
    qhis = []
    dmins = []
    for a in arrs:
        a = np.asarray(a, dtype=float)
        a = a[np.isfinite(a) & (a > 0)]
        if a.size:
            qhis.append(float(np.percentile(a, p_hi)))
            dmins.append(float(a.min()))
    if not qhis:
        return (left, 10.0)

    q_hi = max(max(qhis), 1.2)
    right = 10 ** np.ceil(np.log10(q_hi))

    # if any real data is < left, extend left to not cut points
    if dmins:
        dmin = min(dmins)
        if dmin < left:
            left = 10 ** np.floor(np.log10(max(dmin, 1e-12)))

    if right <= left:
        right = left * 10.0
    return (left, right)


def stacked_y_offsets_logbins(x: np.ndarray, bins: int, half_height: float, seed: int) -> np.ndarray:
    """
    For a single metric band: give y offsets that show density, but stay within +-half_height.
    """
    x = np.asarray(x, dtype=float)
    x = x[np.isfinite(x) & (x > 0)]
    if x.size == 0:
        return np.array([], dtype=float)

    lx = np.log10(x)
    lo, hi = np.percentile(lx, [0.5, 99.5])
    if not np.isfinite(lo) or not np.isfinite(hi) or hi <= lo:
        lo, hi = float(lx.min()), float(lx.max() + 1e-6)

    edges = np.linspace(lo, hi, bins + 1)
    b = np.clip(np.searchsorted(edges, lx, side="right") - 1, 0, bins - 1)

    y = np.zeros_like(lx)
    for bi in range(bins):
        idx = np.where(b == bi)[0]
        k = idx.size
        if k == 0:
            continue
        # symmetric stack
        levels = np.zeros(k, dtype=float)
        for j in range(k):
            if j == 0:
                levels[j] = 0.0
            else:
                m = (j + 1) // 2
                levels[j] = m if (j % 2 == 1) else -m

        if k == 1:
            ys = np.array([0.0], dtype=float)
        else:
            ys = levels / np.max(np.abs(levels))
            ys *= half_height

        rng = np.random.default_rng(seed + bi)
        y[idx] = ys[rng.permutation(k)]
    return y


def plot_horizontal_category_strips(
    ax,
    data: List[Tuple[str, np.ndarray]],
    *,
    xlim: Tuple[float, float],
    title: str,
    xlabel: str,
    show_shading: bool = True,
    show_stats_right: bool = True,
    bins_for_y: int = 80,
    half_height: float = 0.16,
    rasterize_points: bool = True,
):
    ax.set_xscale("log")
    ax.set_xlim(*xlim)

    labels = [name for name, _ in data]
    y_centers = np.arange(len(labels)) * 0.55
    half_height = 0.12

    colors = {
        "Area":  "#8BCB8E",
        "Delay": "#F2C572",
        "Power": "#C8A8D9",
    }

    # Background split
    if show_shading:
        ax.axvspan(xlim[0], 1.0, color="#EAF6EA", alpha=0.75, zorder=0)
        ax.axvspan(1.0, xlim[1], color="#FAF3E6", alpha=0.55, zorder=0)

    # Horizontal band guides
    for y0 in y_centers:
        ax.hlines(y0, xlim[0], xlim[1], color="#D9D9D9", linewidth=0.6, zorder=1)

    # Reference line at x=1
    ax.axvline(1.0, color="#555555", linestyle="--", linewidth=1.0, zorder=2)

    for i, (name, ratios) in enumerate(data):
        r = np.asarray(ratios, dtype=float)
        r = r[np.isfinite(r) & (r > 0)]
        if r.size == 0:
            continue

        y0 = y_centers[i]
        dy = stacked_y_offsets_logbins(
            r,
            bins=bins_for_y,
            half_height=half_height,
            seed=12345 + 100 * i
        )
        y = y0 + dy

        sc = ax.scatter(
            r,
            y,
            s=10,
            alpha=0.72,
            color=colors.get(name, "#4C72B0"),
            edgecolors="white",
            linewidths=0.25,
            zorder=3,
        )
        if rasterize_points:
            sc.set_rasterized(True)

        med = float(np.median(r))
        p10 = float(np.percentile(r, 10))
        p90 = float(np.percentile(r, 90))

        # IQR-ish visual summary using 10th-90th line + median bar
        ax.plot([p10, p90], [y0, y0], color="#444444", linewidth=1.4, zorder=4, solid_capstyle="round")
        ax.plot([med, med], [y0 - 0.22, y0 + 0.22], color="#222222", linewidth=1.4, zorder=5)

        if show_stats_right:
            pct_better = 100.0 * np.mean(r < 1.0)
            ax.text(
                xlim[1] / (10 ** 0.018),
                y0,
                f"{pct_better:.0f}%",
                ha="right",
                va="center",
                fontsize=8.2,
                color="#444444",
            )

    ax.set_yticks(y_centers)
    ax.set_yticklabels(labels)
    ax.invert_yaxis()
    ax.set_xlabel(xlabel, labelpad=4)
    ax.set_title(title, pad=6)

    nice_log_ticks(ax)

    ax.grid(True, axis="x", which="major", alpha=0.22, linewidth=0.7, color="#BDBDBD")
    ax.grid(True, axis="x", which="minor", alpha=0.08, linewidth=0.5, color="#CFCFCF")
    ax.grid(False, axis="y")

    for side in ("top", "right", "left"):
        ax.spines[side].set_visible(False)
    ax.spines["bottom"].set_color("#666666")
    ax.spines["bottom"].set_linewidth(0.8)

    ax.tick_params(axis="y", length=0, pad=6)
    ax.tick_params(axis="x", colors="#444444")

    # Cleaner region labels
    ax.text(
        0.002, 1.03, "Better",
        transform=ax.transAxes,
        ha="left", va="bottom",
        fontsize=9, fontweight="semibold", color="#2E6E3E"
    )
    ax.text(
        0.86, 1.03, "Worse",
        transform=ax.transAxes,
        ha="left", va="bottom",
        fontsize=9, fontweight="semibold", color="#9A6A00"
    )

# ----------------------------
# Main
# ----------------------------
def main() -> int:
    ap = argparse.ArgumentParser(description="One-figure horizontal category strips for Area/Delay/Power ratios.")
    ap.add_argument("--logic", default=DEFAULT_LOGIC, help="Path to logic_code.jsonl")
    ap.add_argument("--pluto", default=DEFAULT_PLUTO, help="Path to problems_yosys_sky130.jsonl")
    ap.add_argument("--out-dir", default=DEFAULT_OUT_DIR, help="Output directory")
    ap.add_argument("--name", default="ratio_strips_horizontal", help="Output basename (no extension)")
    ap.add_argument("--p-hi", type=float, default=99.0, help="High percentile for right x-limit")
    ap.add_argument("--force-left-decades", type=float, default=0.1, help="Always show N decades left of 1 (1 -> 0.1)")
    ap.add_argument("--bins", type=int, default=80, help="Log bins for density-aware y placement")
    ap.add_argument("--half-height", type=float, default=0.15, help="Half-height of each category band")
    ap.add_argument("--no-shading", action="store_true", help="Disable better/worse background shading")
    ap.add_argument("--no-stats-right", action="store_true", help="Disable right-side '%<1' annotations per band")
    ap.add_argument("--no-rasterize", action="store_true", help="Keep points as vector in PDF (bigger files)")
    ap.add_argument("--w", type=float, default=9.0, help="Figure width in inches")
    ap.add_argument("--h", type=float, default=3.2, help="Figure height in inches")
    args = ap.parse_args()

    out_dir = Path(args.out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)

    pluto = load_pluto_metrics(Path(args.pluto))
    logic_rows = load_logic_submissions(Path(args.logic))

    ratio_area: List[float] = []
    ratio_delay: List[float] = []
    ratio_power: List[float] = []

    miss_logic = 0
    miss_pluto = 0

    for row in logic_rows:
        pid = row.get("problem_id")
        synth = row.get("synth_metrics") or {}
        if not pid or not isinstance(synth, dict):
            miss_logic += 1
            continue

        l_area = safe_pos_float(synth.get("area"))
        l_delay = safe_pos_float(synth.get("delay"))
        l_power = safe_pos_float(synth.get("power")) or safe_pos_float(synth.get("total_power"))
        if l_area is None or l_delay is None or l_power is None:
            miss_logic += 1
            continue

        p_area = get_pluto_metric(pluto, pid, "opt_area", "area")
        p_delay = get_pluto_metric(pluto, pid, "opt_delay", "delay")
        p_power = get_pluto_metric_any(pluto, pid, "opt_power", ["power", "total_power"])
        if p_area is None or p_delay is None or p_power is None:
            miss_pluto += 1
            continue

        ratio_area.append(l_area / p_area)
        ratio_delay.append(l_delay / p_delay)
        ratio_power.append(l_power / p_power)

    print(f"Total logic rows: {len(logic_rows)}")
    print(f"Comparable rows: {len(ratio_area)}")
    print(f"Missing logic metrics: {miss_logic}")
    print(f"Missing pluto refs: {miss_pluto}")

    rA = np.asarray(ratio_area, dtype=float)
    rD = np.asarray(ratio_delay, dtype=float)
    rP = np.asarray(ratio_power, dtype=float)

    xlim = compute_shared_xlim([rA, rD, rP], p_hi=args.p_hi, force_left_decades=args.force_left_decades)

    fig, ax = plt.subplots(1, 1, figsize=(5, 1.8))

    plot_horizontal_category_strips(
        ax,
        data=[
            ("Area", rA),
            ("Delay", rD),
            ("Power", rP),
        ],
        xlim=xlim,
        title="",
        xlabel="user solution metric / Pluto optimized reference metric",
        show_shading=not args.no_shading,
        show_stats_right=not args.no_stats_right,
        bins_for_y=args.bins,
        half_height=args.half_height,
        rasterize_points=not args.no_rasterize,
    )

    fig.tight_layout(pad=0.05)

    pdf_path = out_dir / f"{args.name}.pdf"
    png_path = out_dir / f"{args.name}.png"
    fig.savefig(pdf_path)
    fig.savefig(png_path, dpi=300)
    plt.close(fig)

    print(f"Saved {pdf_path}")
    print(f"Saved {png_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())