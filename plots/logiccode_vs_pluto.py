#!/usr/bin/env python3
# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.
# BSD-style license in LICENSE in repo root.
"""
Compare LogicCode synthesis metrics against Pluto reference implementations.

Reads:
- logic_code.jsonl (LogicCode submissions)
- problems_yosys_sky130.jsonl (Pluto problems + opt_* synth metrics + unopt baseline)

Per submission (same problem_id):
- Compare area  vs Pluto opt_area.area
- Compare delay vs Pluto opt_delay.delay
- Compare power vs Pluto opt_power.power

A submission is "better than Pluto" if it beats ANY of the three comparisons above.

Outputs (kept):
1) Histogram plots of metric ratios (LogicCode / Pluto-ref) for area, delay, power
2) Scatter plot: Pluto efficiency vs LogicCode efficiency (log-log)
3) Ratio-space scatter panels (rA,rD), (rA,rP), (rD,rP) with quadrant lines
4) Pareto-style panels (normalized multi-objective visualization)
5) 3-panel per-metric strip plots (each dot = submission)

NEW:
6) LeetCode-style distribution plots (one per metric) of a normalized efficiency score in [0,1]
   computed from (pred, gold, limit) using:
     score = max(0, limit - pred) / (limit - gold)
   where:
     gold = opt_{metric}.{metric}
     limit = unopt.{metric} * (1 + alpha)   if upper_bound="unopt"
         or gold.{metric}  * (1 + alpha)   if upper_bound="gold"
"""

from __future__ import annotations

import argparse
import json
from pathlib import Path
from typing import Any, Dict, List, Tuple

import matplotlib.pyplot as plt
import numpy as np

DEFAULT_LOGIC = "/oscar/data/sreda/mabdelat/Pluto/core/data/logic_code_updated.jsonl"
DEFAULT_PLUTO = "/oscar/data/sreda/mabdelat/Pluto/core/data/problems_yosys_sky130.jsonl"
DEFAULT_OUT_DIR = "/oscar/data/sreda/mabdelat/Pluto/plots"

import urllib.request
import numpy as np
from PIL import Image
from matplotlib.offsetbox import OffsetImage, AnnotationBbox

import matplotlib as mpl

mpl.rcParams.update({
    "font.size": 9,
    "axes.labelsize": 10,
    "axes.titlesize": 10,
    "legend.fontsize": 9,
    "pdf.fonttype": 42,   # editable text in Illustrator
    "ps.fonttype": 42,
})

# ----------------------------
# IO + metric helpers
# ----------------------------
def load_pluto_metrics(path: Path) -> Dict[str, Dict[str, Dict[str, float]]]:
    """Return mapping: problem_id -> variant_name -> metric dict."""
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


def safe_pos_float(val: Any) -> float | None:
    try:
        f = float(val)
    except (TypeError, ValueError):
        return None
    if not np.isfinite(f) or f <= 0:
        return None
    return f


def get_pluto_metric(
    pluto: Dict[str, Dict[str, Dict[str, float]]],
    pid: str,
    variant: str,
    metric: str
) -> float | None:
    block = pluto.get(pid, {}).get(variant, {})
    return safe_pos_float(block.get(metric))


def get_pluto_metric_any(
    pluto: Dict[str, Dict[str, Dict[str, float]]],
    pid: str,
    variant: str,
    metrics: List[str],
) -> float | None:
    block = pluto.get(pid, {}).get(variant, {})
    if not isinstance(block, dict):
        return None
    for m in metrics:
        v = safe_pos_float(block.get(m))
        if v is not None:
            return v
    return None


def load_logic_submissions(path: Path) -> List[Dict[str, Any]]:
    rows: List[Dict[str, Any]] = []
    with path.open() as f:
        for line in f:
            rows.append(json.loads(line))
    return rows


# ----------------------------
# Plot helpers
# ----------------------------
def _set_zoom_from_percentiles(ax, pts, lo=0.5, hi=99.5, pad=0.06):
    if pts.shape[0] == 0:
        return
    x = pts[:, 0]
    y = pts[:, 1]
    x0, x1 = np.percentile(x, [lo, hi])
    y0, y1 = np.percentile(y, [lo, hi])

    x0 = max(x0, 1e-6)
    y0 = max(y0, 1e-6)

    dx = (x1 - x0) * pad if x1 > x0 else x0 * pad
    dy = (y1 - y0) * pad if y1 > y0 else y0 * pad

    ax.set_xlim(max(1e-6, x0 - dx), x1 + dx)
    ax.set_ylim(max(1e-6, y0 - dy), y1 + dy)


def _nondominated_2d(points: np.ndarray) -> np.ndarray:
    """Mask of non-dominated points for 2D minimization."""
    n = points.shape[0]
    keep = np.ones(n, dtype=bool)
    for i in range(n):
        if not keep[i]:
            continue
        xi, yi = points[i, 0], points[i, 1]
        dominates_i = (
            (points[:, 0] <= xi) &
            (points[:, 1] <= yi) &
            ((points[:, 0] < xi) | (points[:, 1] < yi))
        )
        if np.any(dominates_i):
            keep[i] = False
    return keep


def _pareto_curve(points: np.ndarray) -> np.ndarray:
    order = np.argsort(points[:, 0], kind="mergesort")
    pts = points[order]
    pts[:, 1] = np.minimum.accumulate(pts[:, 1])
    return pts


from matplotlib.offsetbox import OffsetImage, AnnotationBbox
import matplotlib.pyplot as plt
import numpy as np

# One-time load (outside plotting function)
# Load once (outside plotting loop)
import numpy as np
from PIL import Image
import urllib.request

url = "https://raw.githubusercontent.com/twitter/twemoji/master/assets/72x72/1fa90.png"
with urllib.request.urlopen(url) as response:
    img = Image.open(response).convert("RGBA")

planet_img = np.array(img)

# Remove background (Twemoji background is purple-ish)
# Detect pixels that are very dark/purple and make them transparent
r, g, b, a = planet_img.T

background = (r < 80) & (g < 80) & (b < 120)  # tweak threshold if needed
planet_img[..., 3][background] = 0  # set alpha = 0

def add_planet_icon(ax, x, y, zoom=0.18):
    imagebox = OffsetImage(planet_img, zoom=zoom)
    ab = AnnotationBbox(
        imagebox,
        (x, y),
        frameon=False,
        box_alignment=(0.5, 0.0),
        zorder=20
    )
    ax.add_artist(ab)

def normalized_score(pred: float, gold: float, limit: float) -> float:
    """Score in [0,1] (clipped), higher is better."""
    denom = (limit - gold)
    if denom <= 0 or not np.isfinite(denom):
        return 0.0
    s = max(0.0, limit - pred) / denom
    if not np.isfinite(s):
        return 0.0
    return float(np.clip(s, 0.0, 1.0))


import numpy as np
from matplotlib.offsetbox import DrawingArea, AnnotationBbox
from matplotlib.patches import Circle

def _add_pluto_icon(ax, x, y, size_px=26, zorder=10):
    """
    Draw a simple 'planet' icon (a filled circle with a small highlight + shadow)
    at data coords (x, y). Uses pixel-sized drawing so it looks consistent.
    """
    da = DrawingArea(size_px, size_px, 0, 0)

    r = 0.45 * size_px
    cx, cy = size_px / 2, size_px / 2

    # Planet body
    body = Circle((cx, cy), r)
    # Shadow (slightly offset darker circle)
    shadow = Circle((cx + 0.10 * r, cy - 0.10 * r), 0.98 * r)
    # Highlight (small bright spot)
    highlight = Circle((cx - 0.25 * r, cy + 0.25 * r), 0.18 * r)

    # Let matplotlib pick colors unless you want to hardcode.
    # If you want a "Pluto-like" warm tone, uncomment the facecolors below.
    # body.set_facecolor("#d08a6a"); body.set_edgecolor("#8b5a44")
    # shadow.set_facecolor("#b87458"); shadow.set_edgecolor("none")
    # highlight.set_facecolor("#f2c3a6"); highlight.set_edgecolor("none")

    body.set_linewidth(1.0)
    shadow.set_linewidth(0.0)
    highlight.set_linewidth(0.0)

    da.add_artist(shadow)
    da.add_artist(body)
    da.add_artist(highlight)

    ab = AnnotationBbox(
        da, (x, y),
        xycoords="data",
        frameon=False,
        box_alignment=(0.5, 0.0),  # align bottom of icon to y
        pad=0.0,
        zorder=zorder
    )
    ax.add_artist(ab)

import numpy as np
import matplotlib.ticker as mticker

def plot_leetcode_hist(
    ax,
    scores: np.ndarray,
    xlabel: str,
    bins: int = 28,
    show_pluto: bool = True,
    pluto_score: float | None = None,     # NEW: where to place the star (0..1)
    pluto_label: str = "Pluto (opt_*)",
    show_p90: bool = True,                # NEW
    same_ylim: float | None = None,       # NEW: if you want identical y-axis across panels
):
    scores = np.asarray(scores, dtype=float)
    scores = scores[np.isfinite(scores)]
    if scores.size == 0:
        ax.set_xlabel(xlabel)
        ax.set_ylabel("Submissions (%)")
        ax.text(0.5, 0.5, "no data", transform=ax.transAxes, ha="center", va="center")
        return

    scores = np.clip(scores, 0.0, 1.0)

    eps = 1.0 / bins
    p0 = 100.0 * np.mean(scores <= eps)
    p1 = 100.0 * np.mean(scores >= 1.0 - eps)

    ax.text(
        0.02, 0.80,
        f"≤{eps:.2f}: {p0:.1f}%\n≥{1-eps:.2f}: {p1:.1f}%",
        transform=ax.transAxes,
        ha="left", va="top",
        fontsize=8,
        bbox=dict(boxstyle="round,pad=0.2", facecolor="white", edgecolor="none", alpha=0.85),
    )

    # Histogram -> percentages
    hist, edges = np.histogram(scores, bins=bins, range=(0.0, 1.0))
    total = max(1, hist.sum())
    pct = 100.0 * hist / total
    centers = 0.5 * (edges[:-1] + edges[1:])
    width = (edges[1] - edges[0]) * 0.92

    # Bars
    ax.bar(centers, pct, width=width, linewidth=0.0)

    # Axes / ticks
    ax.set_yscale("log")
    ax.yaxis.set_major_locator(mticker.LogLocator(base=10))
    ax.yaxis.set_minor_locator(mticker.NullLocator())
    ax.set_ylabel("Submissions (%) (log)")

    ax.set_xlabel(xlabel)
    ax.set_xlim(0.0, 1.0)
    ax.set_xticks([0.0, 0.25, 0.50, 0.75, 1.0])
    ax.xaxis.set_major_formatter(mticker.FormatStrFormatter("%.2g"))

    # Grid + subtle spines
    ax.grid(True, axis="y", alpha=0.18, linewidth=0.8)
    ax.grid(False, axis="x")
    for side in ("top", "right"):
        ax.spines[side].set_visible(False)
    ax.spines["left"].set_linewidth(0.8)
    ax.spines["bottom"].set_linewidth(0.8)
    ax.tick_params(axis="both", which="major", labelsize=9, width=0.8, length=3)

    # Stats
    med = float(np.median(scores))
    p90 = float(np.percentile(scores, 90))

    # Reference lines
    ax.axvline(med, linestyle="--", linewidth=1.0, alpha=0.9, zorder=3)
    if show_p90:
        ax.axvline(p90, linestyle=":", linewidth=1.0, alpha=0.9, zorder=3)

    # Stats box (top-left)
    stats_lines = [f"median={med:.2f}", f"P90={p90:.2f}"]
    ax.text(
        0.02, 0.98,
        "\n".join(stats_lines),
        transform=ax.transAxes,
        ha="left", va="top",
        fontsize=8,
        bbox=dict(boxstyle="round,pad=0.2", facecolor="white", edgecolor="none", alpha=0.85),
        zorder=10,
    )

    # Determine a nice y-limit (headroom + rounding)
    y_peak = float(pct.max()) if pct.size else 0.0

    # Pluto marker (placed at pluto_score)
    pluto_y = None
    if show_pluto and (pluto_score is not None) and np.isfinite(pluto_score):
        x = float(np.clip(pluto_score, 0.0, 1.0))

        # Find the bin that contains x so the star sits on the corresponding bar height
        bin_idx = int(np.clip(np.searchsorted(edges, x, side="right") - 1, 0, len(pct) - 1))
        pluto_y = float(pct[bin_idx])

        ax.plot(
            x,
            pluto_y,
            marker="*",
            markersize=10,
            markerfacecolor="white",
            markeredgecolor="black",
            markeredgewidth=0.9,
            zorder=6,
        )

        # Optional tiny label near the star (paper-safe)
        ax.annotate(
            pluto_label,
            xy=(x, pluto_y),
            xytext=(6, 6),
            textcoords="offset points",
            fontsize=8,
            ha="left",
            va="bottom",
            zorder=7,
        )

    # Final y-limit
    y_target = max(y_peak, (pluto_y or 0.0)) * 1.18 + 0.25
    y_target = float(np.ceil(y_target / 5.0) * 5.0)  # round to nearest 5%
    if same_ylim is not None:
        ax.set_ylim(0.0, float(same_ylim))
    else:
        ax.set_ylim(0.0, max(5.0, y_target))


# ----------------------------
# Main
# ----------------------------
def main() -> int:
    parser = argparse.ArgumentParser(description="Compare LogicCode metrics vs Pluto opt metrics")
    parser.add_argument("--logic", default=DEFAULT_LOGIC, help="Path to logic_code.jsonl")
    parser.add_argument("--pluto", default=DEFAULT_PLUTO, help="Path to problems_yosys_sky130.jsonl")
    parser.add_argument("--out-dir", default=DEFAULT_OUT_DIR, help="Output directory for plots")

    # Existing plots
    parser.add_argument("--plot-name", default="logiccode_vs_pluto_hist.png", help="Histogram plot filename")
    parser.add_argument("--scatter-name", default="logiccode_vs_pluto_eff_scatter.png", help="Efficiency scatter filename")

    # Existing pareto plot
    parser.add_argument("--pareto-name", default="logiccode_vs_pluto_pareto.png", help="Pareto scatter filename")
    parser.add_argument("--pareto-sample", type=int, default=0,
                        help="If >0, randomly downsample LogicCode points per panel to this many. 0=all.")
    parser.add_argument("--seed", type=int, default=0, help="RNG seed.")
    parser.add_argument("--log-scales", action="store_true",
                        help="Use log scale on Pareto axes (useful if you disable normalization).")
    parser.add_argument("--no-normalize", action="store_true",
                        help="Disable per-problem normalization for Pareto plots.")

    parser.add_argument("--eff", choices=["adp", "ad"], default="adp",
                        help="Efficiency formula: adp=area*delay*power, ad=area*delay")

    # Existing: ratio-space scatter plot filename
    parser.add_argument("--ratio-scatter-name", default="logiccode_vs_pluto_ratio_scatter.png",
                        help="Objective-ratio scatter panels filename")

    # Existing/new: per-metric strip plot filename
    parser.add_argument("--metric-strip-name", default="logiccode_metric_strips.png",
                        help="3-panel per-metric strip plot filename")

    # NEW: LeetCode-style distributions
    parser.add_argument("--leetcode-name", default="logiccode_leetcode_efficiency.png",
                        help="LeetCode-style efficiency distribution plot filename")
    parser.add_argument("--alpha", type=float, default=0.5,
                        help="Slack for upper bound: limit = base*(1+alpha)")
    parser.add_argument("--upper-bound", choices=["unopt", "gold"], default="gold",
                        help="Upper bound base for normalized score (unopt or gold).")
    parser.add_argument("--leetcode-bins", type=int, default=28,
                        help="Number of bins for LeetCode-style distribution bars.")

    args = parser.parse_args()

    logic_path = Path(args.logic)
    pluto_path = Path(args.pluto)
    out_dir = Path(args.out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)

    pluto = load_pluto_metrics(pluto_path)
    logic_rows = load_logic_submissions(logic_path)

    better_rows: List[Tuple[Dict[str, Any], Dict[str, bool], Dict[str, float]]] = []
    ratio_area: List[float] = []
    ratio_delay: List[float] = []
    ratio_power: List[float] = []
    eff_pairs: List[Tuple[float, float]] = []

    # LeetCode-style scores
    score_area: List[float] = []
    score_delay: List[float] = []
    score_power: List[float] = []
    score_adp: List[float] = []
    score_app: List[float] = []
    score_pdp: List[float] = []
    score_adpp: List[float] = []

    # For Pareto plots
    logic_norm_ad: List[Tuple[float, float]] = []
    logic_norm_ap: List[Tuple[float, float]] = []
    logic_norm_dp: List[Tuple[float, float]] = []
    pluto_norm_ad: List[Tuple[float, float]] = []
    pluto_norm_ap: List[Tuple[float, float]] = []
    pluto_norm_dp: List[Tuple[float, float]] = []

    missing_pluto = 0
    missing_logic = 0
    missing_unopt = 0

    for row in logic_rows:
        pid = row.get("problem_id")
        synth = row.get("synth_metrics") or {}
        if not pid or not isinstance(synth, dict):
            missing_logic += 1
            continue

        l_area = safe_pos_float(synth.get("area"))
        l_delay = safe_pos_float(synth.get("delay"))
        l_power = safe_pos_float(synth.get("power")) or safe_pos_float(synth.get("total_power"))
        if l_area is None or l_delay is None or l_power is None:
            missing_logic += 1
            continue

        # Objective-specific Pluto references (gold per dimension)
        p_area = get_pluto_metric(pluto, pid, "opt_area", "area")
        p_delay = get_pluto_metric(pluto, pid, "opt_delay", "delay")
        p_power = get_pluto_metric_any(pluto, pid, "opt_power", ["power", "total_power"])

        if p_area is None or p_delay is None or p_power is None:
            missing_pluto += 1
            continue

        # Unoptimized baseline (for limit)
        u_area = get_pluto_metric(pluto, pid, "unopt", "area")
        u_delay = get_pluto_metric(pluto, pid, "unopt", "delay")
        u_power = get_pluto_metric_any(pluto, pid, "unopt", ["power", "total_power"])

        if u_area is None or u_delay is None or u_power is None:
            missing_unopt += 1

        better = {"area": l_area < p_area, "delay": l_delay < p_delay, "power": l_power < p_power}
        if any(better.values()):
            better_rows.append(
                (
                    row,
                    better,
                    {
                        "logic_area": l_area,
                        "logic_delay": l_delay,
                        "logic_power": l_power,
                        "pluto_area": p_area,
                        "pluto_delay": p_delay,
                        "pluto_power": p_power,
                    },
                )
            )

        # Ratios
        ratio_area.append(l_area / p_area)
        ratio_delay.append(l_delay / p_delay)
        ratio_power.append(l_power / p_power)

        # Efficiency scatter (using objective refs)
        if args.eff == "adp":
            p_eff = p_area * p_delay * p_power
            l_eff = l_area * l_delay * l_power
        else:
            p_eff = p_area * p_delay
            l_eff = l_area * l_delay
        if p_eff > 0 and l_eff > 0:
            eff_pairs.append((p_eff, l_eff))

        # LeetCode-style normalized scores (skip if unopt missing and upper_bound=unopt)
        have_limits = True
        if args.upper_bound == "unopt":
            if u_area is None or u_delay is None or u_power is None:
                have_limits = False
            else:
                lim_a = u_area * (1.0 + args.alpha)
                lim_d = u_delay * (1.0 + args.alpha)
                lim_p = u_power * (1.0 + args.alpha)
        else:
            lim_a = p_area * (1.0 + args.alpha)
            lim_d = p_delay * (1.0 + args.alpha)
            lim_p = p_power * (1.0 + args.alpha)

        if have_limits:
            sa = normalized_score(l_area, p_area, lim_a)
            sd = normalized_score(l_delay, p_delay, lim_d)
            sp = normalized_score(l_power, p_power, lim_p)

            score_area.append(sa)
            score_delay.append(sd)
            score_power.append(sp)

            # composites (same weights as your function)
            score_adp.append(0.5 * sa + 0.5 * sd)
            score_pdp.append(0.5 * sp + 0.5 * sd)
            score_app.append(0.5 * sa + 0.5 * sp)
            score_adpp.append((sa + sd + sp) / 3.0)

        # ------------------------------------------------------------
        # Pareto point collection (kept)
        # ------------------------------------------------------------
        if args.no_normalize:
            la, ld, lp = l_area, l_delay, l_power
            pluto_points = [
                ("opt_area", (
                    p_area,
                    get_pluto_metric(pluto, pid, "opt_area", "delay"),
                    get_pluto_metric_any(pluto, pid, "opt_area", ["power", "total_power"]),
                )),
                ("opt_delay", (
                    get_pluto_metric(pluto, pid, "opt_delay", "area"),
                    p_delay,
                    get_pluto_metric_any(pluto, pid, "opt_delay", ["power", "total_power"]),
                )),
                ("opt_power", (
                    get_pluto_metric(pluto, pid, "opt_power", "area"),
                    get_pluto_metric(pluto, pid, "opt_power", "delay"),
                    p_power,
                )),
            ]
        else:
            la, ld, lp = (l_area / p_area), (l_delay / p_delay), (l_power / p_power)
            denom_a, denom_d, denom_p = p_area, p_delay, p_power

            def _p(optname: str) -> Tuple[float, float, float] | None:
                aa = get_pluto_metric(pluto, pid, optname, "area")
                dd = get_pluto_metric(pluto, pid, optname, "delay")
                pp2 = get_pluto_metric_any(pluto, pid, optname, ["power", "total_power"])
                if aa is None or dd is None or pp2 is None:
                    return None
                return (aa / denom_a, dd / denom_d, pp2 / denom_p)

            pluto_points = [("opt_area", _p("opt_area")), ("opt_delay", _p("opt_delay")), ("opt_power", _p("opt_power"))]

        logic_norm_ad.append((la, ld))
        logic_norm_ap.append((la, lp))
        logic_norm_dp.append((ld, lp))

        for _, tpl in pluto_points:
            if tpl is None:
                continue
            pa_n, pd_n, pp_n = tpl
            if pa_n is None or pd_n is None or pp_n is None:
                continue
            pluto_norm_ad.append((pa_n, pd_n))
            pluto_norm_ap.append((pa_n, pp_n))
            pluto_norm_dp.append((pd_n, pp_n))

    # ----------------------------
    # Print summary
    # ----------------------------
    print("LogicCode submissions better than Pluto (any objective-specific metric):")
    for row, better, metrics in better_rows:
        pid = row.get("problem_id")
        idx = row.get("row_index")
        flags = ",".join([k for k, v in better.items() if v])
        print(
            f"- problem_id={pid} row_index={idx} better=[{flags}] "
            f"logic(area={metrics['logic_area']:.6g}, delay={metrics['logic_delay']:.6g}, power={metrics['logic_power']:.6g}) "
            f"pluto(area={metrics['pluto_area']:.6g}, delay={metrics['pluto_delay']:.6g}, power={metrics['pluto_power']:.6g})"
        )
        print(row.get("submitted_code"))

    print("")
    print(f"Total logic submissions: {len(logic_rows)}")
    print(f"Comparable submissions: {len(ratio_area)}")
    print(f"Better submissions: {len(better_rows)}")
    print(f"Missing logic metrics: {missing_logic}")
    print(f"Missing pluto refs: {missing_pluto}")
    print(f"Missing unopt baselines: {missing_unopt}")

    # ----------------------------
    # 1) Histogram plots (kept)
    # ----------------------------
    fig, axes = plt.subplots(1, 3, figsize=(15, 4), sharey=True)
    fig.suptitle("LogicCode / Pluto Ref Ratios (lower is better)")

    def _hist(ax, data, title):
        ax.hist(data, bins=40, alpha=0.8)
        ax.axvline(1.0, linewidth=1, linestyle="--")
        ax.set_title(title)
        ax.set_xlabel("ratio")
        ax.set_ylabel("count")
        ax.grid(True, alpha=0.3)

    _hist(axes[0], ratio_area, "Area ratio (vs opt_area.area)")
    _hist(axes[1], ratio_delay, "Delay ratio (vs opt_delay.delay)")
    _hist(axes[2], ratio_power, "Power ratio (vs opt_power.power)")

    out_path = out_dir / args.plot_name
    fig.tight_layout(rect=[0, 0, 1, 0.92])
    fig.savefig(out_path, dpi=200)
    print(f"\nSaved plot to {out_path}")

    # ----------------------------
    # 2) Efficiency scatter (kept)
    # ----------------------------
    if eff_pairs:
        px = [p for p, _ in eff_pairs]
        ly = [l for _, l in eff_pairs]
        fig2, ax = plt.subplots(1, 1, figsize=(6, 6))
        ax.scatter(px, ly, s=12, alpha=0.6)
        min_v = min(min(px), min(ly))
        max_v = max(max(px), max(ly))
        ax.plot([min_v, max_v], [min_v, max_v], linestyle="--", linewidth=1)
        ax.set_xlabel("Pluto efficiency (objective refs)")
        ax.set_ylabel("LogicCode efficiency")
        ax.set_title(f"LogicCode vs Pluto efficiency (per submission, {args.eff})")
        ax.set_xscale("log")
        ax.set_yscale("log")
        ax.grid(True, alpha=0.3)

        scatter_path = out_dir / args.scatter_name
        fig2.tight_layout()
        fig2.savefig(scatter_path, dpi=200)
        print(f"Saved plot to {scatter_path}")

    # ----------------------------
    # 3) Ratio-space scatter (kept) + quadrant labels
    # ----------------------------
    rA = np.asarray(ratio_area, dtype=float)
    rD = np.asarray(ratio_delay, dtype=float)
    rP = np.asarray(ratio_power, dtype=float)

    def _ratio_panel(ax, x, y, xlabel, ylabel, title):
        ax.scatter(x, y, s=18, alpha=0.30, edgecolors="none")
        ax.axvline(1.0, linestyle="--", linewidth=1)
        ax.axhline(1.0, linestyle="--", linewidth=1)
        ax.set_title(title)
        ax.set_xlabel(xlabel)
        ax.set_ylabel(ylabel)
        ax.set_xscale("log")
        ax.set_yscale("log")
        ax.grid(True, alpha=0.25)

        pts = np.column_stack([x, y])
        _set_zoom_from_percentiles(ax, pts, lo=1.0, hi=99.0)
        ax.margins(0.02)

        # quadrant labels (in axes coords)
        ax.text(0.02, 0.04, "better both", transform=ax.transAxes, fontsize=9)
        ax.text(0.62, 0.04, "better y only", transform=ax.transAxes, fontsize=9)
        ax.text(0.02, 0.92, "better x only", transform=ax.transAxes, fontsize=9)
        ax.text(0.62, 0.92, "worse both", transform=ax.transAxes, fontsize=9)

    fig_rs, axs_rs = plt.subplots(1, 3, figsize=(16, 4.8))
    fig_rs.suptitle("Objective-specific ratio scatter (lower-left is better)")

    _ratio_panel(
        axs_rs[0], rA, rD,
        xlabel="Area ratio (logic / opt_area.area)",
        ylabel="Delay ratio (logic / opt_delay.delay)",
        title="Area–Delay ratios",
    )
    _ratio_panel(
        axs_rs[1], rA, rP,
        xlabel="Area ratio (logic / opt_area.area)",
        ylabel="Power ratio (logic / opt_power.power)",
        title="Area–Power ratios",
    )
    _ratio_panel(
        axs_rs[2], rD, rP,
        xlabel="Delay ratio (logic / opt_delay.delay)",
        ylabel="Power ratio (logic / opt_power.power)",
        title="Delay–Power ratios",
    )

    ratio_scatter_path = out_dir / args.ratio_scatter_name
    fig_rs.tight_layout(rect=[0, 0, 1, 0.92])
    fig_rs.savefig(ratio_scatter_path, dpi=250)
    print(f"Saved plot to {ratio_scatter_path}")

    # ----------------------------
    # 4) Per-metric strip plots (kept)
    # ----------------------------
    if rA.size > 0:
        rng3 = np.random.default_rng(args.seed)
        jA = rng3.uniform(-0.15, 0.15, size=rA.shape[0])
        jD = rng3.uniform(-0.15, 0.15, size=rD.shape[0])
        jP = rng3.uniform(-0.15, 0.15, size=rP.shape[0])

        fig_ms, axs_ms = plt.subplots(1, 3, figsize=(16, 3.2), sharey=True)
        fig_ms.suptitle("Per-metric strips vs Pluto refs (each dot = 1 submission)")

        def _strip(ax, x, jitter, title, xlabel):
            ax.scatter(x, jitter, s=18, alpha=0.5, edgecolors="none")
            ax.axvline(1.0, linestyle="--", linewidth=1)
            ax.set_xscale("log")
            ax.set_yticks([])
            ax.set_title(title)
            ax.set_xlabel(xlabel)
            ax.grid(True, axis="x", alpha=0.25)
            ax.text(0.02, 0.90, "Better (<1)", transform=ax.transAxes, fontsize=10)
            ax.text(0.72, 0.90, "Worse (>1)", transform=ax.transAxes, fontsize=10)

        _strip(axs_ms[0], rA, jA, "Area ratio", "logic_area / opt_area.area")
        _strip(axs_ms[1], rD, jD, "Delay ratio", "logic_delay / opt_delay.delay")
        _strip(axs_ms[2], rP, jP, "Power ratio", "logic_power / opt_power.power")

        metric_strip_path = out_dir / args.metric_strip_name
        fig_ms.tight_layout(rect=[0, 0, 1, 0.90])
        fig_ms.savefig(metric_strip_path, dpi=250)
        print(f"Saved plot to {metric_strip_path}")

    # ------------------------------------------------------------
    # 5) Pareto scatter panels (kept)
    # ------------------------------------------------------------
    rng = np.random.default_rng(args.seed)

    def _maybe_downsample(xy: List[Tuple[float, float]]) -> np.ndarray:
        arr = np.asarray(xy, dtype=float)
        if arr.size == 0:
            return arr.reshape(0, 2)
        if args.pareto_sample and arr.shape[0] > args.pareto_sample:
            idx = rng.choice(arr.shape[0], size=args.pareto_sample, replace=False)
            arr = arr[idx]
        return arr

    logic_ad = _maybe_downsample(logic_norm_ad)
    logic_ap = _maybe_downsample(logic_norm_ap)
    logic_dp = _maybe_downsample(logic_norm_dp)

    pluto_ad = np.asarray(pluto_norm_ad, dtype=float).reshape(-1, 2)
    pluto_ap = np.asarray(pluto_norm_ap, dtype=float).reshape(-1, 2)
    pluto_dp = np.asarray(pluto_norm_dp, dtype=float).reshape(-1, 2)

    def _panel(ax, logic_pts: np.ndarray, pluto_pts: np.ndarray, xlabel: str, ylabel: str, title: str):
        if logic_pts.shape[0] > 0:
            ax.scatter(logic_pts[:, 0], logic_pts[:, 1], s=30, alpha=0.30, edgecolors="none", label="LogicCode")

        if pluto_pts.shape[0] > 0:
            ax.scatter(pluto_pts[:, 0], pluto_pts[:, 1], s=40, alpha=0.85, marker="*", label="Pluto refs", zorder=5)
            nd_mask = _nondominated_2d(pluto_pts)
            nd = pluto_pts[nd_mask]
            if nd.shape[0] >= 2:
                front = _pareto_curve(nd.copy())
                ax.plot(front[:, 0], front[:, 1], linewidth=2.0, alpha=0.9, zorder=6)

        ax.set_title(title)
        ax.set_xlabel(xlabel)
        ax.set_ylabel(ylabel)
        ax.grid(True, alpha=0.25)

        if args.log_scales:
            ax.set_xscale("log")
            ax.set_yscale("log")

        _set_zoom_from_percentiles(ax, logic_pts, lo=1.0, hi=99.0)
        ax.margins(0.02)

    fig3, axs = plt.subplots(1, 3, figsize=(16, 4.8))
    norm_note = "normalized (1.0 = Pluto opt per-dim)" if not args.no_normalize else "raw metrics"
    fig3.suptitle(f"LogicCode submissions vs Pluto Pareto front ({norm_note}; lower is better)")

    _panel(axs[0], logic_ad, pluto_ad, xlabel="Area",  ylabel="Delay", title="Area–Delay")
    _panel(axs[1], logic_ap, pluto_ap, xlabel="Area",  ylabel="Power", title="Area–Power")
    _panel(axs[2], logic_dp, pluto_dp, xlabel="Delay", ylabel="Power", title="Delay–Power")

    handles, labels = axs[0].get_legend_handles_labels()
    if handles:
        fig3.legend(handles, labels, loc="upper center", ncol=3, frameon=False, bbox_to_anchor=(0.5, 0.98))

    pareto_path = out_dir / args.pareto_name
    fig3.tight_layout(rect=[0, 0, 1, 0.92])
    fig3.savefig(pareto_path, dpi=250)
    print(f"Saved plot to {pareto_path}")

    # ------------------------------------------------------------
    # 6) NEW: LeetCode-style efficiency distributions
    # ------------------------------------------------------------
    # NOTE: scores are only computed when limits are available (esp. upper_bound=unopt)
    figL, axsL = plt.subplots(1, 3, figsize=(16, 4))
    # figL.suptitle(f"LeetCode-style efficiency distributions "
    #               f"(upper_bound={args.upper_bound}, alpha={args.alpha:g})")

    plot_leetcode_hist(axsL[0], np.array(score_area),   bins=args.leetcode_bins,  xlabel="Area Efficiency Score")
    plot_leetcode_hist(axsL[1], np.array(score_delay),  bins=args.leetcode_bins, xlabel="Delay Efficiency Score")
    plot_leetcode_hist(axsL[2], np.array(score_power), bins=args.leetcode_bins, xlabel="Power Efficiency Score")


    leet_path = out_dir / args.leetcode_name
    figL.tight_layout(rect=[0, 0, 1, 0.92])
    figL.savefig(leet_path, dpi=250)
    print(f"Saved plot to {leet_path}")

    # Optional: composites in one extra figure (ADP/APP/PDP/ADPP)
    if len(score_adp) > 0:
        figC, axsC = plt.subplots(1, 4, figsize=(20, 4))
        figC.suptitle(f"Composite efficiency distributions (alpha={args.alpha:g}, upper_bound={args.upper_bound})")
        plot_leetcode_hist(axsC[0], np.array(score_adp),  "ADP (0.5A+0.5D)", bins=args.leetcode_bins)
        plot_leetcode_hist(axsC[1], np.array(score_app),  "APP (0.5A+0.5P)", bins=args.leetcode_bins)
        plot_leetcode_hist(axsC[2], np.array(score_pdp),  "PDP (0.5P+0.5D)", bins=args.leetcode_bins)
        plot_leetcode_hist(axsC[3], np.array(score_adpp), "ADPP (avg A,D,P)", bins=args.leetcode_bins)
        comp_path = out_dir / ("leetcode_composites_" + args.leetcode_name)
        figC.tight_layout(rect=[0, 0, 1, 0.90])
        figC.savefig(comp_path, dpi=250)
        print(f"Saved plot to {comp_path}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())