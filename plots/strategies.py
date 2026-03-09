#!/usr/bin/env python3
import json
import argparse
from pathlib import Path
from collections import Counter

import numpy as np
import matplotlib.pyplot as plt
import matplotlib.patheffects as pe
from matplotlib.colors import LinearSegmentedColormap


def load_json(path):
    with open(path, "r", encoding="utf-8") as f:
        return json.load(f)


def compute_strategy_percentages(data, metrics=("area", "delay", "power")):
    counts = {m: Counter() for m in metrics}

    for _, entry in data.items():
        category = entry.get("category", {})
        for m in metrics:
            strat = category.get(m, None)
            if strat is not None and strat != "already_optimized":
                counts[m][strat] += 1

    all_strategies = sorted(set().union(*[set(counts[m].keys()) for m in metrics]))
    matrix = np.zeros((len(all_strategies), len(metrics)), dtype=float)

    for j, m in enumerate(metrics):
        total = sum(counts[m].values())
        for i, strat in enumerate(all_strategies):
            if total > 0:
                matrix[i, j] = 100.0 * counts[m][strat] / total

    return all_strategies, matrix


def order_strategies(strategies, matrix):
    scores = []
    for i, s in enumerate(strategies):
        row = matrix[i]
        scores.append((s, np.max(row), np.sum(row)))
    ordered = [s for s, _, _ in sorted(scores, key=lambda x: (-x[1], -x[2], x[0]))]
    idx = [strategies.index(s) for s in ordered]
    return ordered, matrix[idx, :]


def prettify_strategy_name(name):
    name = name.replace("_", " ")
    name = name.replace("fsm", "FSM")
    return name


import matplotlib.cm as cm
from matplotlib.colors import LinearSegmentedColormap

def make_cmap():
    base = cm.get_cmap("Blues")
    colors = base(np.linspace(0.15, 1, 256))  # avoid pure white
    return LinearSegmentedColormap.from_list("paper_blues", colors)
    
def plot_heatmap(strategies, matrix, output_stem):
    col_labels = ["Area", "Delay", "Power"]
    row_labels = [prettify_strategy_name(s) for s in strategies]

    n_rows, n_cols = matrix.shape

    fig_w = 5.6
    fig_h = max(4.8, 0.34 * n_rows + 0.7)

    fig, ax = plt.subplots(figsize=(fig_w, fig_h), dpi=300)
    cmap = make_cmap()

    vmax = max(30, np.max(matrix))

    im = ax.imshow(
        matrix,
        cmap=cmap,
        vmin=0,
        vmax=vmax,
        aspect="auto",
        interpolation="nearest"
    )

    ax.set_xticks(np.arange(n_cols))
    ax.set_xticklabels(col_labels, fontsize=12)
    ax.set_yticks(np.arange(n_rows))
    ax.set_yticklabels(row_labels, fontsize=10)

    # subtle cell borders
    ax.set_xticks(np.arange(-0.5, n_cols, 1), minor=True)
    ax.set_yticks(np.arange(-0.5, n_rows, 1), minor=True)
    ax.grid(which="minor", color="#f0f0f0", linestyle="-", linewidth=0.8)
    ax.tick_params(which="minor", bottom=False, left=False)

    # slightly stronger outer frame
    for spine in ax.spines.values():
        spine.set_linewidth(0.9)
        spine.set_color("#222222")

    # annotate all nonzero cells, including the tiny ones at the bottom
    for i in range(n_rows):
        for j in range(n_cols):
            val = matrix[i, j]
            if val <= 0:
                continue

            # White text for darker cells, black for lighter ones
            if val >= 0.58 * vmax:
                color = "white"
                effects = [pe.withStroke(linewidth=1.2, foreground="black", alpha=0.22)]
            else:
                color = "#111111"
                effects = None

            # Slightly smaller font for tiny values to reduce clutter
            if val < 2.0:
                fs = 8
            elif val < 5.0:
                fs = 8.5
            else:
                fs = 9.5

            txt = ax.text(
                j, i, f"{val:.1f}%",
                ha="center",
                va="center",
                fontsize=fs,
                color=color
            )
            if effects is not None:
                txt.set_path_effects(effects)

    cbar = fig.colorbar(
        im,
        ax=ax,
        fraction=0.05,   # width of the bar
        pad=0.02,        # space between heatmap and bar
        aspect=45        # smaller -> longer bar
    )
    cbar.set_label("Tasks (%)", fontsize=11)
    cbar.ax.tick_params(labelsize=10)

    plt.tight_layout()

    output_stem = Path(output_stem)
    output_stem.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(output_stem.with_suffix(".png"), bbox_inches="tight", dpi=400)
    fig.savefig(output_stem.with_suffix(".pdf"), bbox_inches="tight")
    plt.close(fig)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "json_file",
        type=str,
        nargs="?",
        default="./core/data/problems_yosys_sky130.json",
        help="Path to JSON file"
    )
    parser.add_argument(
        "--output",
        type=str,
        default="strategies_heatmap",
        help="Output file stem"
    )
    args = parser.parse_args()

    data = load_json(args.json_file)
    strategies, matrix = compute_strategy_percentages(data)
    strategies, matrix = order_strategies(strategies, matrix)
    plot_heatmap(strategies, matrix, args.output)


if __name__ == "__main__":
    main()