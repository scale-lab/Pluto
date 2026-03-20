
# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
#!/usr/bin/env python3
"""
Optimization Strategy Difficulty Heatmap (compact / column-friendly)

- Color modes:
    * diverging  : RdYlGn with midpoint at vcenter (e.g., 0.5) — intuitive hard→easy
    * sequential : magma (or cividis/inferno) — simple "more = darker"
    * categorical: 4 bins (Very hard/Hard/Medium/Easy)

- Auto-contrast text annotations for readability on any background
- Dynamic figure height based on number of strategies
- Compact width for papers (default 5.2 in), slimmer colorbar, smaller fonts

This version removes the title and axis labels.
"""

import json
import glob
import numpy as np
import matplotlib.pyplot as plt
from collections import defaultdict
import argparse
import os

# ------------------------ Data Loading ------------------------ #

MODEL='deepseek-v3'  # Change this to your model name for file naming purposes
P='p2'

def load_metrics():
    """Load all three metrics files (edit paths if needed)."""
    files = {
        'area': f'/oscar/data/sreda/mabdelat/Pluto/output-eval-final/alpha_0.5/deepseek-v3/deepseek-v3/problem_2_20260314_163855/results/metrics_area_problem_2.json',
        'delay': f'/oscar/data/sreda/mabdelat/Pluto/output-eval-final/alpha_0.5/deepseek-v3/deepseek-v3/problem_2_20260314_163855/results/metrics_delay_problem_2.json',
        'power': f'/oscar/data/sreda/mabdelat/Pluto/output-eval-final/alpha_0.5/deepseek-v3/deepseek-v3/problem_2_20260314_163855/results/metrics_power_problem_2.json'
    }
    metrics = {}
    for metric_type, file_path in files.items():
        if not os.path.exists(file_path):
            raise FileNotFoundError(f"Missing metrics file: {file_path}")
        with open(file_path, 'r') as f:
            metrics[metric_type] = json.load(f)
    return metrics

def get_optimization_strategies():
    """Parse category.yaml files to collect declared strategies per problem."""
    strategies = defaultdict(lambda: {'area': '', 'delay': '', 'power': ''})
    category_files = glob.glob('problems/*/*/category.yaml')

    for file_path in category_files:
        try:
            with open(file_path, 'r') as f:
                content = f.read()
            parts = file_path.split('/')
            problem_name = parts[-2]  # folder name
            for line in content.splitlines():
                line = line.strip()
                if line.startswith('area:'):
                    strategies[problem_name]['area'] = line.split(':', 1)[1].strip().strip('"')
                elif line.startswith('delay:'):
                    strategies[problem_name]['delay'] = line.split(':', 1)[1].strip().strip('"')
                elif line.startswith('power:'):
                    strategies[problem_name]['power'] = line.split(':', 1)[1].strip().strip('"')
        except Exception:
            continue
    return strategies

# ------------------------ Colormap Helpers ------------------------ #

from matplotlib.colors import TwoSlopeNorm, ListedColormap, BoundaryNorm

def get_color_mapping(mode: str, vmin: float, vmax: float, vcenter: float):
    """
    Returns (cmap, norm, cbar_ticks, cbar_ticklabels) based on the chosen color mode.
    """
    mode = mode.lower()
    if mode == 'diverging':
        cmap = plt.get_cmap('RdYlGn')
        norm = TwoSlopeNorm(vmin=vmin, vcenter=vcenter, vmax=vmax)
        ticks = np.linspace(vmin, vmax, 6)
        ticklabels = [f"{t:.1f}" for t in ticks]
        return cmap, norm, ticks, ticklabels

    elif mode == 'sequential':
        cmap = plt.get_cmap('magma')  # alt: 'cividis', 'inferno'
        norm = None  # use vmin/vmax in imshow directly
        ticks = np.linspace(vmin, vmax, 6)
        ticklabels = [f"{t:.1f}" for t in ticks]
        return cmap, norm, ticks, ticklabels

    elif mode == 'categorical':
        # Very hard, Hard, Medium, Easy (colorblind-considerate)
        colors = ['#b2182b', '#f4a582', '#92c5de', '#1a9850']
        bounds = [0.0, 0.2, 0.4, 0.6, 1.0]
        cmap = ListedColormap(colors)
        norm = BoundaryNorm(bounds, cmap.N)
        ticks = [0.1, 0.3, 0.5, 0.8]
        ticklabels = ['Very hard', 'Hard', 'Medium', 'Easy']
        return cmap, norm, ticks, ticklabels

    else:
        raise ValueError("Unknown color mode. Use: diverging | sequential | categorical")

def rel_luminance(r, g, b):
    return 0.2126*r + 0.7152*g + 0.0722*b

def pick_text_color(val, cmap, norm):
    rgba = cmap(val if norm is None else norm(val))
    lum = rel_luminance(rgba[0], rgba[1], rgba[2])
    return 'black' if lum > 0.6 else 'white'

# ------------------------ Plotting ------------------------ #

def create_strategy_difficulty_heatmap(color_mode='diverging',
                                       vmin=0.0, vmax=1.0, vcenter=0.5,
                                       save_path=f'strategy_difficulty_heatmap_{MODEL}_{P}.png',
                                       dpi=300,
                                       annotate=True,
                                       width=5.2,               # << compact width (inches)
                                       left_pad=0.22,           # margins tuned for narrow figures
                                       right_pad=0.98,
                                       top_pad=0.98,
                                       bottom_pad=0.06,
                                       cbar_shrink=0.82,
                                       cbar_aspect=18,
                                       xtick_fs=9,
                                       ytick_fs=8,
                                       tick_bold=True,
                                       cbar_fs=8,
                                       ann_fs=8):
    """Create and save the heatmap; return underlying data structures."""

    metrics = load_metrics()
    strategies = get_optimization_strategies()

    # Aggregate Eff@1 per (metric_type, strategy)
    strategy_scores = defaultdict(lambda: defaultdict(list))
    for metric_type in ['area', 'delay', 'power']:
        for problem, metrics_data in metrics[metric_type].items():
            if problem == 'overall' or not isinstance(metrics_data, dict):
                continue
            if problem in strategies:
                strategy = strategies[problem][metric_type]
                if strategy and strategy != 'already_optimized':
                    eff1 = metrics_data.get('eff@1', None)
                    if eff1 is not None:
                        strategy_scores[metric_type][strategy].append(eff1)

    # Unique strategies with data
    all_strategies = sorted({
        s for m in ['area','delay','power'] for s in strategy_scores[m].keys()
        if len(strategy_scores[m][s]) > 0
    })
    if not all_strategies:
        raise RuntimeError("No strategies with data found. Check your metrics and category.yaml parsing.")

    # Matrix (rows=strategies, cols=metrics)
    metric_names = ['Area', 'Delay', 'Power']
    heatmap_matrix = []
    for s in all_strategies:
        row = []
        for m in ['area','delay','power']:
            vals = strategy_scores[m].get(s, [])
            row.append(float(np.mean(vals)) if len(vals) else np.nan)
        heatmap_matrix.append(row)
    heatmap_matrix = np.array(heatmap_matrix)

    # Dynamic height scaled by number of strategies
    h = max(4.5, 0.35 * len(all_strategies) + 1.5)
    fig, ax = plt.subplots(1, 1, figsize=(4, 5.2))

    # Colormap
    cmap, norm, cbar_ticks, cbar_ticklabels = get_color_mapping(color_mode, vmin, vmax, vcenter)
    if color_mode == 'sequential':
        im = ax.imshow(heatmap_matrix, cmap=cmap, aspect='auto', vmin=vmin, vmax=vmax)
    else:
        im = ax.imshow(heatmap_matrix, cmap=cmap, norm=norm, aspect='auto')

    # Ticks (keep tick labels, but remove axis labels/title)
    ax.set_xticks(range(len(metric_names)))
    ax.set_xticklabels(metric_names,
                       fontsize=xtick_fs,
                       fontweight=('bold' if tick_bold else 'normal'))
    ax.set_yticks(range(len(all_strategies)))
    ax.set_yticklabels(all_strategies,
                       fontsize=ytick_fs)
    plt.setp(ax.get_yticklabels(), rotation=0)

    # Colorbar (slimmer for narrow figures)
    cbar = plt.colorbar(im, ax=ax, shrink=cbar_shrink, aspect=cbar_aspect, pad=0.02)
    if cbar_ticks is not None:
        cbar.set_ticks(cbar_ticks)
    if cbar_ticklabels is not None:
        cbar.set_ticklabels(cbar_ticklabels)
    cbar.ax.tick_params(labelsize=cbar_fs)
    # cbar.set_label('Eff@1 (higher = easier)', fontsize=cbar_fs+1, fontweight='bold', labelpad=6)

    # Cell annotations
    if annotate:
        for i in range(len(all_strategies)):
            for j in range(len(metric_names)):
                v = heatmap_matrix[i, j]
                if not np.isnan(v):
                    txt_color = pick_text_color(v, im.cmap, getattr(im, 'norm', None))
                    ax.text(j, i, f'{v:.2f}', ha='center', va='center',
                            color=txt_color, fontsize=ann_fs, fontweight='bold')

    # REMOVE title and axis labels (per request)
    ax.set_title('')
    ax.set_xlabel('')
    ax.set_ylabel('')

    # Tighter layout for narrow width
    plt.tight_layout()
    plt.subplots_adjust(left=left_pad, right=right_pad, top=top_pad, bottom=bottom_pad)

    plt.savefig(save_path, dpi=dpi, bbox_inches='tight')
    print(f"[Saved] {save_path}")
    return strategy_scores, heatmap_matrix, all_strategies

# ------------------------ CLI ------------------------ #

def main():
    p = argparse.ArgumentParser(description="Strategy Difficulty Heatmap (compact)")
    p.add_argument('--color-mode', choices=['diverging','sequential','categorical'],
                   default='categorical', help='Colormap style')
    p.add_argument('--vmin', type=float, default=0.0, help='Min value for color scale')
    p.add_argument('--vmax', type=float, default=1.0, help='Max value for color scale')
    p.add_argument('--vcenter', type=float, default=0.5, help='Center for diverging mode')
    p.add_argument('--no-annot', action='store_true', help='Disable cell value annotations')
    p.add_argument('--out', default='/oscar/data/sreda/mabdelat/MetricTune/strategy_difficulty_heatmap.png',
                   help='Output image path')
    p.add_argument('--dpi', type=int, default=300, help='Output DPI')

    # New compactness knobs
    p.add_argument('--width', type=float, default=5.2, help='Figure width in inches (default 5.2)')
    p.add_argument('--cbar-shrink', type=float, default=0.82, help='Colorbar shrink')
    p.add_argument('--cbar-aspect', type=int, default=18, help='Colorbar aspect ratio')
    p.add_argument('--xtick-fs', type=int, default=14, help='X tick font size')
    p.add_argument('--ytick-fs', type=int, default=14, help='Y tick font size')
    p.add_argument('--cbar-fs', type=int, default=12, help='Colorbar tick/label font size')
    p.add_argument('--ann-fs', type=int, default=12, help='Cell annotation font size')

    args = p.parse_args()

    strategy_scores, heatmap_matrix, all_strategies = create_strategy_difficulty_heatmap(
        color_mode=args.color_mode,
        vmin=args.vmin, vmax=args.vmax, vcenter=args.vcenter,
        dpi=args.dpi,
        annotate=not args.no_annot,
        width=args.width,
        cbar_shrink=args.cbar_shrink,
        cbar_aspect=args.cbar_aspect,
        xtick_fs=args.xtick_fs,
        ytick_fs=args.ytick_fs,
        cbar_fs=args.cbar_fs,
        ann_fs=args.ann_fs
    )

    # Optional: quick rankings
    metric_labels = ['Area','Delay','Power']
    print("="*80)
    print("OPTIMIZATION STRATEGY DIFFICULTY (Lower Eff@1 = Harder)")
    print("="*80)
    for col, mname in enumerate(metric_labels):
        pairs = [(all_strategies[i], heatmap_matrix[i, col])
                 for i in range(len(all_strategies)) if not np.isnan(heatmap_matrix[i, col])]
        pairs.sort(key=lambda x: x[1])  # ascending = harder first
        print(f"\n{mname} — hardest → easiest:")
        for rank, (s, sc) in enumerate(pairs, 1):
            tag = "VERY HARD" if sc < 0.2 else "HARD" if sc < 0.4 else "MEDIUM" if sc < 0.6 else "EASY"
            print(f"  {rank:2d}. {s:25s}  {sc:0.3f}  ({tag})")

if __name__ == "__main__":
    main()