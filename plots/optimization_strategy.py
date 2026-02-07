# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
#!/usr/bin/env python3
"""Creates a plot for different optimization strategies from JSON data"""
import os
import json
import argparse
from typing import Optional
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
from matplotlib.ticker import PercentFormatter
import matplotlib.patheffects as pe

OBJECTIVES = ["area", "delay", "power"]

def collect_records_from_json(json_file: str) -> pd.DataFrame:
    """
    Read JSON file and extract strategy data for each problem and objective.
    Expected JSON structure:
    {
        "problem_name": {
            "category": {
                "area": "strategy_name",
                "delay": "strategy_name",
                "power": "strategy_name"
            },
            ...other fields...
        },
        ...
    }
    """
    records = []
    try:
        with open(json_file, "r") as f:
            data = json.load(f)
    except Exception as e:
        print(f"Error reading JSON file {json_file}: {e}")
        return pd.DataFrame()

    for problem_id, problem_data in data.items():
        if not isinstance(problem_data, dict) or "category" not in problem_data:
            continue
        category_data = problem_data["category"]
        if not isinstance(category_data, dict):
            continue

        for obj in OBJECTIVES:
            strategy = category_data.get(obj, "unknown")
            if strategy is None:
                strategy = "unknown"
            records.append({
                "problem_id": problem_id,
                "objective": obj,
                "strategy": strategy
            })

    return pd.DataFrame.from_records(records)

def to_percent_pivot(df: pd.DataFrame) -> pd.DataFrame:
    counts = (
        df.groupby(["objective", "strategy"]).size()
          .reset_index(name="count")
          .sort_values(["objective", "count"], ascending=[True, False])
    )
    pivot_counts = counts.pivot(index="strategy", columns="objective", values="count").fillna(0).astype(float)

    # Ensure all expected objectives appear
    for obj in OBJECTIVES:
        if obj not in pivot_counts.columns:
            pivot_counts[obj] = 0.0
    pivot_counts = pivot_counts[OBJECTIVES]

    # Sort strategies by total count (nice ordering)
    pivot_counts["__total__"] = pivot_counts.sum(axis=1)
    pivot_counts = pivot_counts.sort_values("__total__", ascending=False).drop(columns="__total__")

    # Column-normalize to percent
    col_sums = pivot_counts.sum(axis=0).replace(0, np.nan)  # avoid div by zero
    pivot_perc = pivot_counts.div(col_sums, axis=1) * 100.0
    pivot_perc = pivot_perc.fillna(0.0)
    return pivot_counts.astype(int), pivot_perc

def plot_heatmap_percent(
    pivot_perc: pd.DataFrame,
    out_path: str,
    font_size: int = 12,
    min_label: float = 3.0,  # kept for API compatibility; ignored
    dpi: int = 300,
    title: Optional[str] = None,
    cmap: str = "viridis"
):
    # Typography tuned for paper figures
    plt.rcParams.update({
        "font.size": font_size,
        "axes.titlesize": font_size + 2,
        "axes.labelsize": font_size,
        "xtick.labelsize": font_size - 1,
        "ytick.labelsize": font_size - 1,
    })

    # Dynamic sizing
    n_rows = max(4, pivot_perc.shape[0])
    fig_height = min(12, 0.35 * n_rows + 1.5)
    fig_width = 6.0  # single-column
    fig = plt.figure(figsize=(fig_width, fig_height))
    ax = plt.gca()

    data = pivot_perc.values
    im = ax.imshow(
        data,
        aspect="auto",
        vmin=0, vmax=100,
        cmap=cmap,
        interpolation="nearest"
    )

    # Axis ticks & labels
    ax.set_yticks(np.arange(pivot_perc.shape[0]))
    ax.set_yticklabels(pivot_perc.index)
    ax.set_xticks(np.arange(len(pivot_perc.columns)))
    ax.set_xticklabels([c.capitalize() for c in pivot_perc.columns])

    # Light grid lines for readability
    ax.set_xticks(np.arange(-.5, data.shape[1], 1), minor=True)
    ax.set_yticks(np.arange(-.5, data.shape[0], 1), minor=True)
    ax.grid(which="minor", color="w", linewidth=0.6, alpha=0.6)
    ax.tick_params(which="minor", bottom=False, left=False)

    # Colorbar with percent formatter
    cbar = fig.colorbar(im, ax=ax, fraction=0.046, pad=0.04)
    cbar.ax.yaxis.set_major_formatter(PercentFormatter(xmax=100))

    # Annotate all non-zero cells (skip those that would display as 0.0%)
    cmap_obj = plt.get_cmap(cmap)
    for i in range(data.shape[0]):
        for j in range(data.shape[1]):
            val = float(data[i, j])
            if round(val, 1) <= 0.0:
                continue
            rgba = cmap_obj(val / 100.0)
            luma = 0.299 * rgba[0] + 0.587 * rgba[1] + 0.114 * rgba[2]
            txt_color = "black" if luma > 0.5 else "white"
            ax.text(j, i, f"{val:.1f}%", ha="center", va="center",
                    fontsize=font_size - 2, color=txt_color,
                    path_effects=[pe.withStroke(linewidth=1.1,
                                                foreground=("white" if txt_color=="black" else "black"))])

    if title:
        ax.set_title(title)

    fig.tight_layout()
    fig.savefig(out_path, dpi=dpi, bbox_inches="tight")
    plt.close(fig)

def plot_heatmap_percent_flipped_all(
    pivot_perc: pd.DataFrame,  # rows=strategies, cols=objectives; values in 0..100
    out_path: str,
    font_size: int = 12,
    min_label: float = 3.0,    # kept for API compatibility; ignored
    dpi: int = 300,
    title: Optional[str] = None,
    cmap: str = "viridis",
    xrotation: int = 40
):
    if pivot_perc.empty:
        raise ValueError("pivot_perc is empty.")

    # Data & labels (flip = transpose)
    data = pivot_perc.T.values
    ylabels = [c.capitalize() for c in pivot_perc.columns]  # objectives on Y
    xlabels = list(pivot_perc.index)                        # strategies on X (raw)

    n_rows, n_cols = len(ylabels), len(xlabels)

    # Compact height (3 objectives), widen for many strategies
    fig_height = 3.2
    fig_width  = max(7.5, min(22.0, 0.26 * n_cols + 2.8))

    plt.rcParams.update({
        "font.size": font_size,
        "axes.titlesize": font_size + 2,
        "axes.labelsize": font_size,
        "xtick.labelsize": font_size - 1,
        "ytick.labelsize": font_size - 1,
    })

    fig = plt.figure(figsize=(fig_width, fig_height))
    ax = plt.gca()

    im = ax.imshow(
        data,
        aspect="auto",
        vmin=0, vmax=100,      # fixed percent scale
        cmap=cmap,
        interpolation="nearest"
    )

    # Ticks & tilted X labels
    ax.set_yticks(np.arange(n_rows)); ax.set_yticklabels(ylabels)
    ax.set_xticks(np.arange(n_cols))
    ax.set_xticklabels(xlabels, rotation=xrotation, ha="right", rotation_mode="anchor")
    ax.tick_params(axis="x", pad=2)

    # Light gridlines
    ax.set_xticks(np.arange(-.5, n_cols, 1), minor=True)
    ax.set_yticks(np.arange(-.5, n_rows, 1), minor=True)
    ax.grid(which="minor", color="w", linewidth=0.6, alpha=0.6)
    ax.tick_params(which="minor", bottom=False, left=False)

    # Colorbar with percent formatting
    cbar = fig.colorbar(im, ax=ax, fraction=0.046, pad=0.04)
    cbar.ax.yaxis.set_major_formatter(PercentFormatter(xmax=100))

    # Annotate all non-zero cells (skip those that would display as 0.0%)
    cmap_obj = plt.get_cmap(cmap)
    for i in range(n_rows):
        for j in range(n_cols):
            val = float(data[i, j])
            if round(val, 1) <= 0.0:
                continue
            rgba = cmap_obj(val / 100.0)
            luma = 0.299*rgba[0] + 0.587*rgba[1] + 0.114*rgba[2]
            txt_color = "black" if luma > 0.5 else "white"
            ax.text(j, i, f"{val:.1f}%", ha="center", va="center",
                    fontsize=font_size - 2, color=txt_color,
                    path_effects=[pe.withStroke(linewidth=1.1,
                                                foreground=("white" if txt_color=="black" else "black"))])

    if title:
        ax.set_title(title)

    # Extra bottom margin for tilted labels
    fig.tight_layout()
    fig.subplots_adjust(bottom=min(0.40, 0.12 + 0.010 * n_cols))

    fig.savefig(out_path, dpi=dpi, bbox_inches="tight")
    plt.close(fig)

def main():
    parser = argparse.ArgumentParser(description="Generate Strategy x Objective heatmap (percent).")
    parser.add_argument("--json_file", type=str, default="./core/data/problemstb0.2.json",
                        help="JSON file containing problem data with category strategies.")
    parser.add_argument("--out_png", type=str, default="strategies_heatmap.png",
                        help="Output PNG path for (strategy on Y, objective on X).")
    parser.add_argument("--out_flipped_png", type=str, default="strategies_heatmap_flipped_all.png",
                        help="Output PNG path for flipped heatmap (objectives on Y).")
    parser.add_argument("--out_svg", type=str, default=None, help="Optional output SVG path.")
    parser.add_argument("--font_size", type=int, default=12, help="Base font size.")
    parser.add_argument("--min_label", type=float, default=3.0,
                        help="(Ignored) kept for compatibility; zero values are not annotated.")
    parser.add_argument("--dpi", type=int, default=300, help="PNG resolution.")
    parser.add_argument("--cmap", type=str, default="cividis",
                        help="Matplotlib colormap (e.g., viridis, cividis, magma, inferno, plasma, Greys).")
    args = parser.parse_args()

    if not os.path.exists(args.json_file):
        raise SystemExit(f"JSON file not found: {args.json_file}")

    df = collect_records_from_json(args.json_file)
    if df.empty:
        raise SystemExit(f"No valid data found in JSON file: {args.json_file}")

    pivot_counts, pivot_perc = to_percent_pivot(df)

    # Save CSVs alongside figures
    base_dir = os.path.dirname(os.path.abspath(args.out_png))
    counts_csv = os.path.join(base_dir, "strategy_vs_objective_counts.csv")
    perc_csv = os.path.join(base_dir, "strategy_vs_objective_percent.csv")
    pivot_counts.to_csv(counts_csv)
    pivot_perc.to_csv(perc_csv)

    # Plot and save (standard orientation)
    plot_heatmap_percent(
        pivot_perc=pivot_perc,
        out_path=args.out_png,
        font_size=args.font_size,
        min_label=args.min_label,  # ignored
        dpi=args.dpi,
        title=None,
        cmap=args.cmap
    )

    # Flipped heatmap (objectives on Y), with tilted X labels
    plot_heatmap_percent_flipped_all(
        pivot_perc=pivot_perc,
        out_path=args.out_flipped_png,
        font_size=args.font_size,
        min_label=args.min_label,  # ignored
        dpi=args.dpi,
        title=None,
        cmap=args.cmap,
        xrotation=40
    )

    if args.out_svg:
        plot_heatmap_percent(
            pivot_perc=pivot_perc,
            out_path=args.out_svg,
            font_size=args.font_size,
            min_label=args.min_label,  # ignored
            dpi=args.dpi,
            title=None,
            cmap=args.cmap
        )

    print(f"Wrote: {args.out_png}")
    print(f"Wrote: {args.out_flipped_png}")
    if args.out_svg:
        print(f"Wrote: {args.out_svg}")
    print(f"Wrote: {counts_csv}")
    print(f"Wrote: {perc_csv}")

if __name__ == "__main__":
    main()
