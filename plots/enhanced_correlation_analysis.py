# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
#!/usr/bin/env python3
"""
Enhanced Pass@1 vs Eff@1 Correlation Analysis
Creates separate correlation plots for each metric with adjusted quadrant thresholds
"""

import json
import matplotlib.pyplot as plt
import numpy as np
import seaborn as sns
from collections import defaultdict, Counter
import glob
import pandas as pd

# Set style
plt.style.use('seaborn-v0_8')
sns.set_palette("Set2")

MODEL = 'DeepSeek-V3'  # Change this to your model name for file naming purposes
def load_metrics():
    """Load all three metrics files"""
    metrics = {}
    
    files = {
        'area': '/oscar/data/sreda/mabdelat/Pluto/output-eval-final/alpha_0.5/deepseek-v3/deepseek-v3/problem_1_20260316_210553/results/metrics_area_problem_1.json',
        'delay': '/oscar/data/sreda/mabdelat/Pluto/output-eval-final/alpha_0.5/deepseek-v3/deepseek-v3/problem_1_20260316_210553/results/metrics_delay_problem_1.json',
        'power': '/oscar/data/sreda/mabdelat/Pluto/output-eval-final/alpha_0.5/deepseek-v3/deepseek-v3/problem_1_20260316_210553/results/metrics_power_problem_1.json'
    }
    
    for metric_type, file_path in files.items():
        with open(file_path, 'r') as f:
            metrics[metric_type] = json.load(f)
    
    return metrics

def get_optimization_strategies():
    """Get optimization strategies for all problems"""
    strategies = defaultdict(lambda: {'area': '', 'delay': '', 'power': ''})
    
    # Find all category.yaml files
    category_files = glob.glob('core/benchmarks/*/*/category.yaml')
    
    for file_path in category_files:
        try:
            with open(file_path, 'r') as f:
                content = f.read()
                lines = content.strip().split('\n')
                
                # Extract problem name from path
                parts = file_path.split('/')
                problem_name = parts[-2]
                
                for line in lines:
                    if line.startswith('area:'):
                        strategies[problem_name]['area'] = line.split(':')[1].strip().strip('"')
                    elif line.startswith('delay:'):
                        strategies[problem_name]['delay'] = line.split(':')[1].strip().strip('"')
                    elif line.startswith('power:'):
                        strategies[problem_name]['power'] = line.split(':')[1].strip().strip('"')
        except:
            continue
    
    return strategies

def create_enhanced_correlation_plots():
    """Create enhanced correlation plots with separate metrics and adjusted quadrants"""
    
    # Load data
    metrics = load_metrics()
    strategies = get_optimization_strategies()
    
    # Create the main plot
    fig = plt.figure(figsize=(18, 12))
    
    # Define colors for each metric
    colors = {
        'area': '#1f77b4',      # Blue
        'delay': '#ff7f0e',     # Orange  
        'power': '#2ca02c'      # Green
    }
    
    # Process data for each metric
    metric_data = {}
    for metric_type in ['area', 'delay', 'power']:
        data = []
        for problem, metrics_data in metrics[metric_type].items():
            if problem != 'overall' and isinstance(metrics_data, dict):
                data.append((metrics_data['pass@1'], metrics_data['eff@1'], problem))
        metric_data[metric_type] = data
    
    # 1. Area Optimization Correlation Plot
    ax1 = plt.subplot(2, 3, 1)
    area_data = metric_data['area']
    pass1_area = [d[0] for d in area_data]
    eff1_area = [d[1] for d in area_data]
    
    # Color points by quadrant
    colors_area = []
    for i, (p1, e1) in enumerate(zip(pass1_area, eff1_area)):
        if p1 >= 0.5 and e1 < 0.5:
            colors_area.append('red')      # Functionally correct but inefficient
        elif p1 >= 0.5 and e1 >= 0.5:
            colors_area.append('green')    # Both good
        elif p1 < 0.5 and e1 >= 0.5:
            colors_area.append('blue')     # Low func, high eff
        else:
            colors_area.append('gray')     # Both poor
    
    scatter = ax1.scatter(pass1_area, eff1_area, c=colors_area, alpha=0.7, s=60)
    ax1.set_xlabel('Pass@1')
    ax1.set_ylabel('Eff@1')
    ax1.set_title('Area Optimization\nPass@1 vs Eff@1 Correlation', fontsize=14, fontweight='bold')
    ax1.grid(True, alpha=0.3)
    
    # Add quadrant lines
    ax1.axhline(y=0.5, color='black', linestyle='--', alpha=0.5, linewidth=2)
    ax1.axvline(x=0.5, color='black', linestyle='--', alpha=0.5, linewidth=2)
    
    # Add correlation coefficient
    corr_coef = np.corrcoef(pass1_area, eff1_area)[0, 1]
    ax1.text(0.05, 0.95, f'Correlation: {corr_coef:.3f}', transform=ax1.transAxes,
             bbox=dict(boxstyle="round,pad=0.3", facecolor="white", alpha=0.8), fontweight='bold')
    
    # Count points in each quadrant
    fc_ie = sum(1 for p1, e1 in zip(pass1_area, eff1_area) if p1 >= 0.5 and e1 < 0.5)
    fc_ie_count = sum(1 for p1, e1 in zip(pass1_area, eff1_area) if p1 >= 0.5 and e1 >= 0.5)
    lf_he = sum(1 for p1, e1 in zip(pass1_area, eff1_area) if p1 < 0.5 and e1 >= 0.5)
    bp = sum(1 for p1, e1 in zip(pass1_area, eff1_area) if p1 < 0.5 and e1 < 0.5)
    
    ax1.text(0.75, 0.25, f'FC+IE: {fc_ie}', transform=ax1.transAxes, fontweight='bold',
             bbox=dict(boxstyle="round,pad=0.3", facecolor="red", alpha=0.3))
    ax1.text(0.75, 0.75, f'FC+IE: {fc_ie_count}', transform=ax1.transAxes, fontweight='bold',
             bbox=dict(boxstyle="round,pad=0.3", facecolor="green", alpha=0.3))
    
    # 2. Delay Optimization Correlation Plot
    ax2 = plt.subplot(2, 3, 2)
    delay_data = metric_data['delay']
    pass1_delay = [d[0] for d in delay_data]
    eff1_delay = [d[1] for d in delay_data]
    
    # Color points by quadrant
    colors_delay = []
    for i, (p1, e1) in enumerate(zip(pass1_delay, eff1_delay)):
        if p1 >= 0.5 and e1 < 0.5:
            colors_delay.append('red')      # Functionally correct but inefficient
        elif p1 >= 0.5 and e1 >= 0.5:
            colors_delay.append('green')    # Both good
        elif p1 < 0.5 and e1 >= 0.5:
            colors_delay.append('blue')     # Low func, high eff
        else:
            colors_delay.append('gray')     # Both poor
    
    scatter = ax2.scatter(pass1_delay, eff1_delay, c=colors_delay, alpha=0.7, s=60)
    ax2.set_xlabel('Pass@1')
    ax2.set_ylabel('Eff@1')
    ax2.set_title('Delay Optimization\nPass@1 vs Eff@1 Correlation', fontsize=14, fontweight='bold')
    ax2.grid(True, alpha=0.3)
    
    # Add quadrant lines
    ax2.axhline(y=0.5, color='black', linestyle='--', alpha=0.5, linewidth=2)
    ax2.axvline(x=0.5, color='black', linestyle='--', alpha=0.5, linewidth=2)
    
    # Add correlation coefficient
    corr_coef = np.corrcoef(pass1_delay, eff1_delay)[0, 1]
    ax2.text(0.05, 0.95, f'Correlation: {corr_coef:.3f}', transform=ax2.transAxes,
             bbox=dict(boxstyle="round,pad=0.3", facecolor="white", alpha=0.8), fontweight='bold')
    
    # Count points in each quadrant
    fc_ie_delay = sum(1 for p1, e1 in zip(pass1_delay, eff1_delay) if p1 >= 0.5 and e1 < 0.5)
    fc_ie_count_delay = sum(1 for p1, e1 in zip(pass1_delay, eff1_delay) if p1 >= 0.5 and e1 >= 0.5)
    
    ax2.text(0.75, 0.25, f'FC+IE: {fc_ie_delay}', transform=ax2.transAxes, fontweight='bold',
             bbox=dict(boxstyle="round,pad=0.3", facecolor="red", alpha=0.3))
    ax2.text(0.75, 0.75, f'FC+IE: {fc_ie_count_delay}', transform=ax2.transAxes, fontweight='bold',
             bbox=dict(boxstyle="round,pad=0.3", facecolor="green", alpha=0.3))
    
    # 3. Power Optimization Correlation Plot
    ax3 = plt.subplot(2, 3, 3)
    power_data = metric_data['power']
    pass1_power = [d[0] for d in power_data]
    eff1_power = [d[1] for d in power_data]
    
    # Color points by quadrant
    colors_power = []
    for i, (p1, e1) in enumerate(zip(pass1_power, eff1_power)):
        if p1 >= 0.5 and e1 < 0.5:
            colors_power.append('red')      # Functionally correct but inefficient
        elif p1 >= 0.5 and e1 >= 0.5:
            colors_power.append('green')    # Both good
        elif p1 < 0.5 and e1 >= 0.5:
            colors_power.append('blue')     # Low func, high eff
        else:
            colors_power.append('gray')     # Both poor
    
    scatter = ax3.scatter(pass1_power, eff1_power, c=colors_power, alpha=0.7, s=60)
    ax3.set_xlabel('Pass@1')
    ax3.set_ylabel('Eff@1')
    ax3.set_title('Power Optimization\nPass@1 vs Eff@1 Correlation', fontsize=14, fontweight='bold')
    ax3.grid(True, alpha=0.3)
    
    # Add quadrant lines
    ax3.axhline(y=0.5, color='black', linestyle='--', alpha=0.5, linewidth=2)
    ax3.axvline(x=0.5, color='black', linestyle='--', alpha=0.5, linewidth=2)
    
    # Add correlation coefficient
    corr_coef = np.corrcoef(pass1_power, eff1_power)[0, 1]
    ax3.text(0.05, 0.95, f'Correlation: {corr_coef:.3f}', transform=ax3.transAxes,
             bbox=dict(boxstyle="round,pad=0.3", facecolor="white", alpha=0.8), fontweight='bold')
    
    # Count points in each quadrant
    fc_ie_power = sum(1 for p1, e1 in zip(pass1_power, eff1_power) if p1 >= 0.5 and e1 < 0.5)
    fc_ie_count_power = sum(1 for p1, e1 in zip(pass1_power, eff1_power) if p1 >= 0.5 and e1 >= 0.5)
    
    ax3.text(0.75, 0.25, f'FC+IE: {fc_ie_power}', transform=ax3.transAxes, fontweight='bold',
             bbox=dict(boxstyle="round,pad=0.3", facecolor="red", alpha=0.3))
    ax3.text(0.75, 0.75, f'FC+IE: {fc_ie_count_power}', transform=ax3.transAxes, fontweight='bold',
             bbox=dict(boxstyle="round,pad=0.3", facecolor="green", alpha=0.3))
    
    # 4. Combined Correlation Plot
    ax4 = plt.subplot(2, 3, 4)
    ax4.scatter(pass1_area, eff1_area, alpha=0.6, s=50, c=colors['area'], label='Area', marker='o')
    ax4.scatter(pass1_delay, eff1_delay, alpha=0.6, s=50, c=colors['delay'], label='Delay', marker='s')
    ax4.scatter(pass1_power, eff1_power, alpha=0.6, s=50, c=colors['power'], label='Power', marker='^')
    ax4.set_xlabel('Pass@1')
    ax4.set_ylabel('Eff@1')
    ax4.set_title('Combined Correlation Plot\nAll Optimization Types', fontsize=14, fontweight='bold')
    ax4.legend()
    ax4.grid(True, alpha=0.3)
    
    # Add quadrant lines
    ax4.axhline(y=0.5, color='black', linestyle='--', alpha=0.5, linewidth=2)
    ax4.axvline(x=0.5, color='black', linestyle='--', alpha=0.5, linewidth=2)
    
    # 5. Functionally Correct but Inefficient Analysis
    ax5 = plt.subplot(2, 3, 5)
    
    # Find functionally correct but inefficient problems for each metric
    fc_ie_problems = {}
    for metric_type in ['area', 'delay', 'power']:
        fc_ie_list = []
        for problem, metrics_data in metrics[metric_type].items():
            if problem != 'overall' and isinstance(metrics_data, dict):
                p1 = metrics_data['pass@1']
                e1 = metrics_data['eff@1']
                if p1 >= 0.5 and e1 < 0.5:  # Functionally correct but inefficient
                    fc_ie_list.append((problem, p1, e1))
        fc_ie_problems[metric_type] = fc_ie_list
    
    # Create bar chart showing count of FC+IE problems
    metrics_list = ['Area', 'Delay', 'Power']
    fc_ie_counts = [len(fc_ie_problems['area']), len(fc_ie_problems['delay']), len(fc_ie_problems['power'])]
    
    bars = ax5.bar(metrics_list, fc_ie_counts, alpha=0.8, color=['#1f77b4', '#ff7f0e', '#2ca02c'])
    ax5.set_xlabel('Optimization Type')
    ax5.set_ylabel('Number of FC+IE Problems')
    ax5.set_title('Functionally Correct but Inefficient\n(Pass@1 ≥ 0.5, Eff@1 < 0.5)', fontsize=14, fontweight='bold')
    ax5.grid(True, alpha=0.3)
    
    # Add value labels on bars
    for bar, count in zip(bars, fc_ie_counts):
        height = bar.get_height()
        ax5.text(bar.get_x() + bar.get_width()/2., height + 0.1,
                f'{count}', ha='center', va='bottom', fontweight='bold')
    
    # 6. Detailed FC+IE Problems List
    ax6 = plt.subplot(2, 3, 6)
    ax6.axis('off')
    
    # Create detailed list of FC+IE problems
    detail_text = "FUNCTIONALLY CORRECT BUT INEFFICIENT PROBLEMS\n"
    detail_text += "=" * 50 + "\n\n"
    
    for metric_type in ['area', 'delay', 'power']:
        detail_text += f"{metric_type.upper()} OPTIMIZATION:\n"
        detail_text += "-" * 25 + "\n"
        
        if fc_ie_problems[metric_type]:
            for problem, p1, e1 in fc_ie_problems[metric_type]:
                detail_text += f"• {problem}: pass@1={p1:.2f}, eff@1={e1:.2f}\n"
        else:
            detail_text += "• No problems in this category\n"
        detail_text += "\n"
    
    # Add summary statistics
    total_fc_ie = sum(fc_ie_counts)
    detail_text += f"TOTAL FC+IE PROBLEMS: {total_fc_ie}\n"
    detail_text += f"Area: {fc_ie_counts[0]}, Delay: {fc_ie_counts[1]}, Power: {fc_ie_counts[2]}\n"
    
    ax6.text(0.05, 0.95, detail_text, transform=ax6.transAxes, fontsize=10,
             verticalalignment='top', fontfamily='monospace')
    
    plt.tight_layout()
    plt.savefig(f'enhanced_correlation_analysis_{MODEL}.png', 
                dpi=300, bbox_inches='tight')
    plt.show()
    
    return fc_ie_problems

def print_fc_ie_analysis(fc_ie_problems):
    """Print detailed analysis of functionally correct but inefficient problems"""
    
    print("=" * 80)
    print("FUNCTIONALLY CORRECT BUT INEFFICIENT PROBLEMS ANALYSIS")
    print("Threshold: Pass@1 ≥ 0.5 AND Eff@1 < 0.5")
    print("=" * 80)
    
    for metric_type in ['area', 'delay', 'power']:
        print(f"\n{metric_type.upper()} OPTIMIZATION:")
        print("-" * 30)
        
        if fc_ie_problems[metric_type]:
            print(f"Found {len(fc_ie_problems[metric_type])} problems:")
            for problem, p1, e1 in fc_ie_problems[metric_type]:
                print(f"  • {problem}: pass@1={p1:.3f}, eff@1={e1:.3f}")
        else:
            print("No problems in this category")
    
    # Summary
    total_fc_ie = sum(len(fc_ie_problems[m]) for m in ['area', 'delay', 'power'])
    print(f"\nTOTAL FUNCTIONALLY CORRECT BUT INEFFICIENT PROBLEMS: {total_fc_ie}")
    print(f"Area: {len(fc_ie_problems['area'])}, Delay: {len(fc_ie_problems['delay'])}, Power: {len(fc_ie_problems['power'])}")

if __name__ == "__main__":
    fc_ie_problems = create_enhanced_correlation_plots()
    print_fc_ie_analysis(fc_ie_problems)
