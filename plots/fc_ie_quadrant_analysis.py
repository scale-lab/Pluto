# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
#!/usr/bin/env python3
"""
High Functional Correctness + Low Efficiency Quadrant Analysis
Focuses only on the FC+IE quadrant with problem names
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

def create_fc_ie_quadrant_plot():
    """Create a plot focusing only on the FC+IE quadrant"""
    
    # Load data
    metrics = load_metrics()
    
    # Create the plot
    fig, ax = plt.subplots(1, 1, figsize=(14, 10))
    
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
    
    # Process data for each metric - only FC+IE quadrant
    fc_ie_problems = []
    
    # Area optimization - FC+IE quadrant only
    for problem, metrics_data in metrics['area'].items():
        if problem != 'overall' and isinstance(metrics_data, dict):
            p1 = metrics_data['pass@1']
            e1 = metrics_data['eff@1']
            if p1 >= 0.5 and e1 < 0.5:  # FC+IE quadrant
                fc_ie_problems.append((problem, p1, e1, 'area'))
    
    # Delay optimization - FC+IE quadrant only
    for problem, metrics_data in metrics['delay'].items():
        if problem != 'overall' and isinstance(metrics_data, dict):
            p1 = metrics_data['pass@1']
            e1 = metrics_data['eff@1']
            if p1 >= 0.5 and e1 < 0.5:  # FC+IE quadrant
                fc_ie_problems.append((problem, p1, e1, 'delay'))
    
    # Power optimization - FC+IE quadrant only
    for problem, metrics_data in metrics['power'].items():
        if problem != 'overall' and isinstance(metrics_data, dict):
            p1 = metrics_data['pass@1']
            e1 = metrics_data['eff@1']
            if p1 >= 0.5 and e1 < 0.5:  # FC+IE quadrant
                fc_ie_problems.append((problem, p1, e1, 'power'))
    
    # Plot FC+IE problems
    for problem, p1, e1, metric_type in fc_ie_problems:
        ax.scatter(p1, e1, alpha=0.8, s=120, c=colors[metric_type], 
                  marker=markers[metric_type], edgecolors='black', linewidth=1.5)
        
        # Add problem name with offset to avoid overlap
        offset_x = 0.02 if metric_type == 'area' else 0.02 if metric_type == 'delay' else 0.02
        offset_y = 0.01 if metric_type == 'area' else 0.01 if metric_type == 'delay' else 0.01
        
        ax.annotate(problem, (p1, e1), xytext=(offset_x, offset_y), textcoords='offset points',
                   fontsize=9, fontweight='bold', color=colors[metric_type],
                   bbox=dict(boxstyle="round,pad=0.3", facecolor="white", alpha=0.9, 
                           edgecolor=colors[metric_type], linewidth=1))
    
    # Set labels and title
    ax.set_xlabel('Pass@1 (Functional Correctness)', fontsize=16, fontweight='bold')
    ax.set_ylabel('Eff@1 (Efficiency)', fontsize=16, fontweight='bold')
    ax.set_title('Functionally Correct but Inefficient Problems\n(Pass@1 ≥ 0.5, Eff@1 < 0.5)', 
                 fontsize=18, fontweight='bold', pad=20)
    
    # Add grid
    ax.grid(True, alpha=0.3, linestyle='-', linewidth=0.5)
    
    # Add quadrant lines
    ax.axhline(y=0.5, color='red', linestyle='--', alpha=0.7, linewidth=3, label='Eff@1 = 0.5')
    ax.axvline(x=0.5, color='red', linestyle='--', alpha=0.7, linewidth=3, label='Pass@1 = 0.5')
    
    # Add quadrant label
    ax.text(0.75, 0.25, 'High Func\nLow Eff\n(FC+IE)', ha='center', va='center', 
            fontsize=14, fontweight='bold',
            bbox=dict(boxstyle="round,pad=0.5", facecolor="lightyellow", alpha=0.8))
    
    # Create legend
    legend_elements = [
        plt.scatter([], [], c=colors['area'], marker=markers['area'], s=120, 
                   label='Area Optimization'),
        plt.scatter([], [], c=colors['delay'], marker=markers['delay'], s=120, 
                   label='Delay Optimization'),
        plt.scatter([], [], c=colors['power'], marker=markers['power'], s=120, 
                   label='Power Optimization')
    ]
    
    # Add threshold lines to legend
    legend_elements.extend([
        plt.Line2D([0], [0], color='red', linestyle='--', linewidth=3, label='Threshold Lines')
    ])
    
    ax.legend(handles=legend_elements, bbox_to_anchor=(0.98, 1.15), loc='upper right', fontsize=14, 
              framealpha=0.95, facecolor='white', edgecolor='black')
    
    # Set axis limits to focus on FC+IE quadrant
    ax.set_xlim(0.45, 1.05)
    ax.set_ylim(-0.05, 0.55)
    ax.set_xticks(np.arange(0.5, 1.1, 0.1))
    ax.set_yticks(np.arange(0, 0.6, 0.1))
    
    # Count problems by metric type
    area_count = sum(1 for _, _, _, m in fc_ie_problems if m == 'area')
    delay_count = sum(1 for _, _, _, m in fc_ie_problems if m == 'delay')
    power_count = sum(1 for _, _, _, m in fc_ie_problems if m == 'power')
    
    
    plt.tight_layout()
    plt.savefig('/oscar/data/sreda/mabdelat/MetricTune/fc_ie_quadrant_analysis.png', 
                dpi=300, bbox_inches='tight')
    plt.show()
    
    return fc_ie_problems

def print_fc_ie_analysis(fc_ie_problems):
    """Print detailed analysis of FC+IE problems"""
    
    print("=" * 80)
    print("FUNCTIONALLY CORRECT BUT INEFFICIENT PROBLEMS ANALYSIS")
    print("Quadrant: High Functional Correctness + Low Efficiency")
    print("=" * 80)
    
    # Group by metric type
    by_metric = {'area': [], 'delay': [], 'power': []}
    for problem, p1, e1, metric in fc_ie_problems:
        by_metric[metric].append((problem, p1, e1))
    
    for metric_type in ['area', 'delay', 'power']:
        print(f"\n{metric_type.upper()} OPTIMIZATION:")
        print("-" * 30)
        
        if by_metric[metric_type]:
            # Sort by efficiency (worst first)
            sorted_problems = sorted(by_metric[metric_type], key=lambda x: x[2])
            for problem, p1, e1 in sorted_problems:
                print(f"  • {problem}: pass@1={p1:.3f}, eff@1={e1:.3f}")
        else:
            print("  • No problems in this category")
    
    # Identify zero efficiency problems
    zero_eff = [(p, p1, e1, m) for p, p1, e1, m in fc_ie_problems if e1 == 0.0]
    print(f"\nZERO EFFICIENCY PROBLEMS (Eff@1 = 0.0):")
    print("-" * 40)
    if zero_eff:
        for problem, p1, e1, metric in zero_eff:
            print(f"  • {problem} ({metric}): pass@1={p1:.3f}")
    else:
        print("  • No zero efficiency problems")
    
    print(f"\nSUMMARY:")
    print(f"  • Total FC+IE problems: {len(fc_ie_problems)}")
    print(f"  • Zero efficiency problems: {len(zero_eff)}")
    print(f"  • Area: {len(by_metric['area'])}, Delay: {len(by_metric['delay'])}, Power: {len(by_metric['power'])}")

if __name__ == "__main__":
    fc_ie_problems = create_fc_ie_quadrant_plot()
    print_fc_ie_analysis(fc_ie_problems)
