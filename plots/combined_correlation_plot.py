# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
#!/usr/bin/env python3
"""
Combined Correlation Plot for All Optimization Types
Creates a standalone Pass@1 vs Eff@1 correlation plot combining area, delay, and power optimizations
"""

import json
import matplotlib.pyplot as plt
import numpy as np
import seaborn as sns

# Set style
plt.style.use('seaborn-v0_8')
sns.set_palette("Set2")

MODEL='verithoughts'  # Change this to your model name for file naming purposes
P='p1'
def load_metrics():
    """Load all three metrics files"""
    metrics = {}
    
    files = {
        'area': f'/oscar/data/sreda/mnouh/ScaleLab/Pluto/output-eval-final/alpha_0.5/verithoughts-i:7b/verithoughts-i:7b/problem_1_20260315_141211/results/metrics_area_problem_1.json',
        'delay': f'/oscar/data/sreda/mnouh/ScaleLab/Pluto/output-eval-final/alpha_0.5/verithoughts-i:7b/verithoughts-i:7b/problem_1_20260315_141211/results/metrics_delay_problem_1.json',
        'power': f'/oscar/data/sreda/mnouh/ScaleLab/Pluto/output-eval-final/alpha_0.5/verithoughts-i:7b/verithoughts-i:7b/problem_1_20260315_141211/results/metrics_power_problem_1.json'
    }
    
    for metric_type, file_path in files.items():
        with open(file_path, 'r') as f:
            metrics[metric_type] = json.load(f)
    
    return metrics

def create_combined_correlation_plot():
    """Create a standalone combined correlation plot"""
    
    # Load data
    metrics = load_metrics()
    
    # Create the plot
    fig, ax = plt.subplots(1, 1, figsize=(6, 5.2))
    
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
    
    # Extract coordinates
    pass1_area = [d[0] for d in area_data]
    eff1_area = [d[1] for d in area_data]
    pass1_delay = [d[0] for d in delay_data]
    eff1_delay = [d[1] for d in delay_data]
    pass1_power = [d[0] for d in power_data]
    eff1_power = [d[1] for d in power_data]
    
    # Plot each metric type
    ax.scatter(pass1_area, eff1_area, alpha=0.7, s=80, c=colors['area'], 
               marker=markers['area'], label='Area Optimization', edgecolors='black', linewidth=0.5)
    ax.scatter(pass1_delay, eff1_delay, alpha=0.7, s=80, c=colors['delay'], 
               marker=markers['delay'], label='Delay Optimization', edgecolors='black', linewidth=0.5)
    ax.scatter(pass1_power, eff1_power, alpha=0.7, s=80, c=colors['power'], 
               marker=markers['power'], label='Power Optimization', edgecolors='black', linewidth=0.5)
    
    # Set labels and title
    ax.set_xlabel('Pass@1 (Functional Correctness)', fontsize=14, fontweight='bold')
    ax.set_ylabel('Eff@1 (Efficiency)', fontsize=14, fontweight='bold')
    # ax.set_title('Pass@1 vs Eff@1 Correlation\nAll Optimization Types Combined', 
    #              fontsize=16, fontweight='bold', pad=20)
    
    # Add grid
    ax.grid(True, alpha=0.3, linestyle='-', linewidth=0.5)
    
    # Add quadrant lines
    ax.axhline(y=0.5, color='red', linestyle='--', alpha=0.7, linewidth=2, label='Eff@1 = 0.5')
    ax.axvline(x=0.5, color='red', linestyle='--', alpha=0.7, linewidth=2, label='Pass@1 = 0.5')
    
    # Add quadrant labels
    ax.text(0.25, 0.75, 'Low Func\nHigh Eff', ha='center', va='center', fontsize=12, fontweight='bold',
             bbox=dict(boxstyle="round,pad=0.5", facecolor="lightblue", alpha=0.7))
    ax.text(0.75, 0.75, 'High Func\nHigh Eff', ha='center', va='center', fontsize=12, fontweight='bold',
             bbox=dict(boxstyle="round,pad=0.5", facecolor="lightgreen", alpha=0.7))
    ax.text(0.25, 0.25, 'Low Func\nLow Eff', ha='center', va='center', fontsize=12, fontweight='bold',
             bbox=dict(boxstyle="round,pad=0.5", facecolor="lightcoral", alpha=0.7))
    ax.text(0.75, 0.25, 'High Func\nLow Eff', ha='center', va='center', fontsize=12, fontweight='bold',
             bbox=dict(boxstyle="round,pad=0.5", facecolor="lightyellow", alpha=0.7))
    
    # Calculate and display correlation coefficients
    corr_area = np.corrcoef(pass1_area, eff1_area)[0, 1]
    corr_delay = np.corrcoef(pass1_delay, eff1_delay)[0, 1]
    corr_power = np.corrcoef(pass1_power, eff1_power)[0, 1]
    
    # Add correlation coefficients to legend
    legend_elements = [
        plt.scatter([], [], c=colors['area'], marker=markers['area'], s=80, 
                   label=f'Area'),
        plt.scatter([], [], c=colors['delay'], marker=markers['delay'], s=80, 
                   label=f'Delay'),
        plt.scatter([], [], c=colors['power'], marker=markers['power'], s=80, 
                   label=f'Power')
    ]
    
    # Add quadrant lines to legend
    legend_elements.extend([
        plt.Line2D([0], [0], color='red', linestyle='--', linewidth=2, label='Threshold Lines')
    ])
    
    ax.legend(handles=legend_elements, loc='upper left', fontsize=12, framealpha=0.9)
    
    # Set axis limits and ticks
    ax.set_xlim(-0.05, 1.05)
    ax.set_ylim(-0.05, 1.05)
    ax.set_xticks(np.arange(0, 1.1, 0.2))
    ax.set_yticks(np.arange(0, 1.1, 0.2))
    
    # Count points in each quadrant for legend
    fc_ie_area = sum(1 for p1, e1 in zip(pass1_area, eff1_area) if p1 >= 0.5 and e1 < 0.5)
    fc_ie_delay = sum(1 for p1, e1 in zip(pass1_delay, eff1_delay) if p1 >= 0.5 and e1 < 0.5)
    fc_ie_power = sum(1 for p1, e1 in zip(pass1_power, eff1_power) if p1 >= 0.5 and e1 < 0.5)
    
    plt.tight_layout()
    plt.savefig(f'combined_correlation_plot_{MODEL}_{P}.png', 
                dpi=300, bbox_inches='tight')
    plt.show()
    
    return {
        'area': (pass1_area, eff1_area, corr_area),
        'delay': (pass1_delay, eff1_delay, corr_delay),
        'power': (pass1_power, eff1_power, corr_power)
    }

if __name__ == "__main__":
    results = create_combined_correlation_plot()
    
    print("=" * 60)
    print("COMBINED CORRELATION PLOT ANALYSIS")
    print("=" * 60)
    print(f"Area Optimization: {len(results['area'][0])} problems, correlation = {results['area'][2]:.3f}")
    print(f"Delay Optimization: {len(results['delay'][0])} problems, correlation = {results['delay'][2]:.3f}")
    print(f"Power Optimization: {len(results['power'][0])} problems, correlation = {results['power'][2]:.3f}")
    print("\nPlot saved as: combined_correlation_plot.png")
