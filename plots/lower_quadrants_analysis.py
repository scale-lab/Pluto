# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
#!/usr/bin/env python3
"""
Lower Quadrants Analysis Plot
Highlights problems in the lower quadrants with problem names
"""

import json
import matplotlib.pyplot as plt
import numpy as np
import seaborn as sns

# Set style
plt.style.use('seaborn-v0_8')
sns.set_palette("Set2")

def load_metrics():
    """Load all three metrics files"""
    metrics = {}
    
    files = {
        'area': '/oscar/data/sreda/mabdelat/MetricTune/output-eval/verithoughts-i:7b/verithoughts-i:7b/problem_1_20250921_195145/results/metrics_area_problem_1.json',
        'delay': '/oscar/data/sreda/mabdelat/MetricTune/output-eval/verithoughts-i:7b/verithoughts-i:7b/problem_1_20250921_195145/results/metrics_delay_problem_1.json',
        'power': '/oscar/data/sreda/mabdelat/MetricTune/output-eval/verithoughts-i:7b/verithoughts-i:7b/problem_1_20250921_195145/results/metrics_power_problem_1.json'
    }
    
    for metric_type, file_path in files.items():
        with open(file_path, 'r') as f:
            metrics[metric_type] = json.load(f)
    
    return metrics

def create_lower_quadrants_plot():
    """Create a plot focusing on the lower quadrants with problem names"""
    
    # Load data
    metrics = load_metrics()
    
    # Create the plot
    fig, ax = plt.subplots(1, 1, figsize=(12, 10))
    
    # Define colors and markers for each metric
    colors = {
        'area': '#1f77b4',      # Blue
        'delay': '#ff7f0e',     # Orange  
        'power': '#2ca02c'      # Green
    }
    
    markers = {
        'area': 'o',           # Circle
        'delay': 's',          # Square
        'power': '^'           # Triangle
    }
    
    # Process data for each metric
    all_data = []
    for metric_type in ['area', 'delay', 'power']:
        data = []
        for problem, metrics_data in metrics[metric_type].items():
            if problem != 'overall' and isinstance(metrics_data, dict):
                data.append((metrics_data['pass@1'], metrics_data['eff@1'], problem, metric_type))
        all_data.extend(data)
    
    # Separate data by metric type
    area_data = [(d[0], d[1], d[2]) for d in all_data if d[3] == 'area']
    delay_data = [(d[0], d[1], d[2]) for d in all_data if d[3] == 'delay']
    power_data = [(d[0], d[1], d[2]) for d in all_data if d[3] == 'power']
    
    # Plot all points first (light colors)
    pass1_area = [d[0] for d in area_data]
    eff1_area = [d[1] for d in area_data]
    pass1_delay = [d[0] for d in delay_data]
    eff1_delay = [d[1] for d in delay_data]
    pass1_power = [d[0] for d in power_data]
    eff1_power = [d[1] for d in power_data]
    
    # Plot all points in light colors
    ax.scatter(pass1_area, eff1_area, alpha=0.3, s=40, c=colors['area'], 
               marker=markers['area'], label='Area Optimization', edgecolors='none')
    ax.scatter(pass1_delay, eff1_delay, alpha=0.3, s=40, c=colors['delay'], 
               marker=markers['delay'], label='Delay Optimization', edgecolors='none')
    ax.scatter(pass1_power, eff1_power, alpha=0.3, s=40, c=colors['power'], 
               marker=markers['power'], label='Power Optimization', edgecolors='none')
    
    # Focus on lower quadrants: Eff@1 < 0.5
    lower_quadrant_problems = []
    
    # Area optimization - lower quadrants
    for i, (p1, e1, problem) in enumerate(area_data):
        if e1 < 0.5:  # Lower quadrants
            ax.scatter(p1, e1, alpha=0.9, s=100, c=colors['area'], 
                      marker=markers['area'], edgecolors='black', linewidth=1.5)
            # Add problem name
            ax.annotate(problem, (p1, e1), xytext=(5, 5), textcoords='offset points',
                       fontsize=8, fontweight='bold', color=colors['area'],
                       bbox=dict(boxstyle="round,pad=0.2", facecolor="white", alpha=0.8, edgecolor=colors['area']))
            lower_quadrant_problems.append((problem, p1, e1, 'area'))
    
    # Delay optimization - lower quadrants
    for i, (p1, e1, problem) in enumerate(delay_data):
        if e1 < 0.5:  # Lower quadrants
            ax.scatter(p1, e1, alpha=0.9, s=100, c=colors['delay'], 
                      marker=markers['delay'], edgecolors='black', linewidth=1.5)
            # Add problem name
            ax.annotate(problem, (p1, e1), xytext=(5, 5), textcoords='offset points',
                       fontsize=8, fontweight='bold', color=colors['delay'],
                       bbox=dict(boxstyle="round,pad=0.2", facecolor="white", alpha=0.8, edgecolor=colors['delay']))
            lower_quadrant_problems.append((problem, p1, e1, 'delay'))
    
    # Power optimization - lower quadrants
    for i, (p1, e1, problem) in enumerate(power_data):
        if e1 < 0.5:  # Lower quadrants
            ax.scatter(p1, e1, alpha=0.9, s=100, c=colors['power'], 
                      marker=markers['power'], edgecolors='black', linewidth=1.5)
            # Add problem name
            ax.annotate(problem, (p1, e1), xytext=(5, 5), textcoords='offset points',
                       fontsize=8, fontweight='bold', color=colors['power'],
                       bbox=dict(boxstyle="round,pad=0.2", facecolor="white", alpha=0.8, edgecolor=colors['power']))
            lower_quadrant_problems.append((problem, p1, e1, 'delay'))
    
    # Set labels and title
    ax.set_xlabel('Pass@1 (Functional Correctness)', fontsize=14, fontweight='bold')
    ax.set_ylabel('Eff@1 (Efficiency)', fontsize=14, fontweight='bold')
    ax.set_title('Lower Quadrants Analysis\n(Low Efficiency: Eff@1 < 0.5)', 
                 fontsize=16, fontweight='bold', pad=20)
    
    # Add grid
    ax.grid(True, alpha=0.3, linestyle='-', linewidth=0.5)
    
    # Add quadrant lines
    ax.axhline(y=0.5, color='red', linestyle='--', alpha=0.7, linewidth=2, label='Eff@1 = 0.5')
    ax.axvline(x=0.5, color='red', linestyle='--', alpha=0.7, linewidth=2, label='Pass@1 = 0.5')
    
    # Add quadrant labels
    ax.text(0.25, 0.25, 'Low Func\nLow Eff', ha='center', va='center', fontsize=12, fontweight='bold',
             bbox=dict(boxstyle="round,pad=0.5", facecolor="lightcoral", alpha=0.7))
    ax.text(0.75, 0.25, 'High Func\nLow Eff\n(FC+IE)', ha='center', va='center', fontsize=12, fontweight='bold',
             bbox=dict(boxstyle="round,pad=0.5", facecolor="lightyellow", alpha=0.7))
    
    # Calculate correlation coefficients
    corr_area = np.corrcoef(pass1_area, eff1_area)[0, 1]
    corr_delay = np.corrcoef(pass1_delay, eff1_delay)[0, 1]
    corr_power = np.corrcoef(pass1_power, eff1_power)[0, 1]
    
    # Add legend with correlation coefficients
    legend_elements = [
        plt.scatter([], [], c=colors['area'], marker=markers['area'], s=100, 
                   label=f'Area (r={corr_area:.3f})'),
        plt.scatter([], [], c=colors['delay'], marker=markers['delay'], s=100, 
                   label=f'Delay (r={corr_delay:.3f})'),
        plt.scatter([], [], c=colors['power'], marker=markers['power'], s=100, 
                   label=f'Power (r={corr_power:.3f})')
    ]
    
    # Add quadrant lines to legend
    legend_elements.extend([
        plt.Line2D([0], [0], color='red', linestyle='--', linewidth=2, label='Threshold Lines')
    ])
    
    ax.legend(handles=legend_elements, loc='upper right', fontsize=12, framealpha=0.9)
    
    # Set axis limits and ticks
    ax.set_xlim(-0.05, 1.05)
    ax.set_ylim(-0.05, 1.05)
    ax.set_xticks(np.arange(0, 1.1, 0.2))
    ax.set_yticks(np.arange(0, 1.1, 0.2))
    
    # Count problems in each lower quadrant
    low_func_low_eff = sum(1 for _, p1, e1, _ in lower_quadrant_problems if p1 < 0.5 and e1 < 0.5)
    high_func_low_eff = sum(1 for _, p1, e1, _ in lower_quadrant_problems if p1 >= 0.5 and e1 < 0.5)
    
    # Add summary text
    summary_text = f"""Lower Quadrants Summary (Eff@1 < 0.5):
Total Problems: {len(lower_quadrant_problems)}

Low Func + Low Eff: {low_func_low_eff} problems
High Func + Low Eff: {high_func_low_eff} problems

Highlighted points show problem names"""
    
    ax.text(0.02, 0.98, summary_text, transform=ax.transAxes, fontsize=11,
             verticalalignment='top', fontfamily='monospace',
             bbox=dict(boxstyle="round,pad=0.5", facecolor="white", alpha=0.9))
    
    plt.tight_layout()
    plt.savefig('/oscar/data/sreda/mabdelat/MetricTune/lower_quadrants_analysis.png', 
                dpi=300, bbox_inches='tight')
    plt.show()
    
    return lower_quadrant_problems

def print_lower_quadrants_analysis(lower_quadrant_problems):
    """Print detailed analysis of lower quadrant problems"""
    
    print("=" * 80)
    print("LOWER QUADRANTS ANALYSIS (Eff@1 < 0.5)")
    print("=" * 80)
    
    # Separate by quadrant
    low_func_low_eff = [(p, p1, e1, m) for p, p1, e1, m in lower_quadrant_problems if p1 < 0.5 and e1 < 0.5]
    high_func_low_eff = [(p, p1, e1, m) for p, p1, e1, m in lower_quadrant_problems if p1 >= 0.5 and e1 < 0.5]
    
    print(f"\nLOW FUNCTIONAL CORRECTNESS + LOW EFFICIENCY (Pass@1 < 0.5, Eff@1 < 0.5):")
    print("-" * 70)
    if low_func_low_eff:
        for problem, p1, e1, metric in sorted(low_func_low_eff, key=lambda x: x[2]):
            print(f"  • {problem} ({metric}): pass@1={p1:.3f}, eff@1={e1:.3f}")
    else:
        print("  • No problems in this category")
    
    print(f"\nHIGH FUNCTIONAL CORRECTNESS + LOW EFFICIENCY (Pass@1 ≥ 0.5, Eff@1 < 0.5):")
    print("-" * 70)
    if high_func_low_eff:
        for problem, p1, e1, metric in sorted(high_func_low_eff, key=lambda x: x[2]):
            print(f"  • {problem} ({metric}): pass@1={p1:.3f}, eff@1={e1:.3f}")
    else:
        print("  • No problems in this category")
    
    print(f"\nSUMMARY:")
    print(f"  • Total problems in lower quadrants: {len(lower_quadrant_problems)}")
    print(f"  • Low func + low eff: {len(low_func_low_eff)}")
    print(f"  • High func + low eff: {len(high_func_low_eff)}")

if __name__ == "__main__":
    lower_quadrant_problems = create_lower_quadrants_plot()
    print_lower_quadrants_analysis(lower_quadrant_problems)
