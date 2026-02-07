# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
#!/usr/bin/env python3
"""
LLM Failure Analysis - Key Insights Plot
Focuses on the most important findings from the analysis
"""

import json
import matplotlib.pyplot as plt
import numpy as np
import seaborn as sns
from collections import Counter
import glob

# Set style
plt.style.use('seaborn-v0_8')
sns.set_palette("Set2")

def load_data():
    """Load the evaluation metrics"""
    with open('/oscar/data/sreda/mabdelat/MetricTune/output-eval/verithoughts-i:7b/verithoughts-i:7b/problem_1_20250921_195145/results/metrics_area_problem_1.json', 'r') as f:
        return json.load(f)

def get_optimization_strategies(problems):
    """Extract optimization strategies for given problems"""
    strategies = {'area': [], 'delay': [], 'power': []}
    
    for problem_data in problems:
        problem_name = problem_data[0]  # First element is the problem name
        files = glob.glob(f'core/benchmarks/*/{problem_name}/category.yaml')
        if files:
            try:
                with open(files[0], 'r') as f:
                    content = f.read()
                    lines = content.strip().split('\n')
                    for line in lines:
                        if line.startswith('area:'):
                            strategies['area'].append(line.split(':')[1].strip().strip('"'))
                        elif line.startswith('delay:'):
                            strategies['delay'].append(line.split(':')[1].strip().strip('"'))
                        elif line.startswith('power:'):
                            strategies['power'].append(line.split(':')[1].strip().strip('"'))
            except:
                pass
    
    return strategies

def create_key_insights_plot():
    """Create a focused plot showing key insights"""
    
    # Load data
    data = load_data()
    
    # Analyze all problems
    all_problems = []
    for name, metrics in data.items():
        if name != 'overall' and isinstance(metrics, dict) and 'pass@1' in metrics and 'eff@1' in metrics:
            all_problems.append((name, metrics['pass@1'], metrics['eff@1']))
    
    # Sort by functional correctness and efficiency
    all_problems.sort(key=lambda x: x[1])  # Sort by pass@1
    all_problems_eff = sorted(all_problems, key=lambda x: x[2])  # Sort by eff@1
    
    # Categorize by difficulty
    very_hard_func = [p for p in all_problems if p[1] < 0.2]
    easy_func = [p for p in all_problems if p[1] >= 0.9]
    
    very_hard_eff = [p for p in all_problems_eff if p[2] < 0.2]
    easy_eff = [p for p in all_problems_eff if p[2] >= 0.9]
    
    # Get strategies for hardest and easiest problems
    func_strategies = {
        'very_hard': get_optimization_strategies(very_hard_func),
        'easy': get_optimization_strategies(easy_func)
    }
    
    eff_strategies = {
        'very_hard': get_optimization_strategies(very_hard_eff),
        'easy': get_optimization_strategies(easy_eff)
    }
    
    # Create the plot
    fig, ((ax1, ax2), (ax3, ax4)) = plt.subplots(2, 2, figsize=(16, 12))
    
    # 1. Difficulty Distribution Comparison
    categories = ['Very Hard', 'Hard', 'Medium', 'Easy']
    func_counts = [
        len([p for p in all_problems if p[1] < 0.2]),
        len([p for p in all_problems if 0.2 <= p[1] < 0.6]),
        len([p for p in all_problems if 0.6 <= p[1] < 0.9]),
        len([p for p in all_problems if p[1] >= 0.9])
    ]
    eff_counts = [
        len([p for p in all_problems if p[2] < 0.2]),
        len([p for p in all_problems if 0.2 <= p[2] < 0.6]),
        len([p for p in all_problems if 0.6 <= p[2] < 0.9]),
        len([p for p in all_problems if p[2] >= 0.9])
    ]
    
    x = np.arange(len(categories))
    width = 0.35
    
    bars1 = ax1.bar(x - width/2, func_counts, width, label='Functional Correctness', alpha=0.8, color='skyblue')
    bars2 = ax1.bar(x + width/2, eff_counts, width, label='Efficiency', alpha=0.8, color='lightcoral')
    
    ax1.set_xlabel('Difficulty Level')
    ax1.set_ylabel('Number of Problems')
    ax1.set_title('Problem Difficulty Distribution\n(pass@1 vs eff@1)', fontsize=14, fontweight='bold')
    ax1.set_xticks(x)
    ax1.set_xticklabels(categories)
    ax1.legend()
    ax1.grid(True, alpha=0.3)
    
    # Add value labels on bars
    for bar in bars1:
        height = bar.get_height()
        ax1.text(bar.get_x() + bar.get_width()/2., height + 0.5,
                f'{int(height)}', ha='center', va='bottom', fontweight='bold')
    for bar in bars2:
        height = bar.get_height()
        ax1.text(bar.get_x() + bar.get_width()/2., height + 0.5,
                f'{int(height)}', ha='center', va='bottom', fontweight='bold')
    
    # 2. Hardest Functional Correctness Strategies
    func_area_counts = Counter(func_strategies['very_hard']['area'])
    func_delay_counts = Counter(func_strategies['very_hard']['delay'])
    func_power_counts = Counter(func_strategies['very_hard']['power'])
    
    # Combine all strategies for functional correctness
    all_func_strategies = list(func_area_counts.keys()) + list(func_delay_counts.keys()) + list(func_power_counts.keys())
    func_strategy_counts = Counter(all_func_strategies)
    
    strategies = list(func_strategy_counts.keys())
    counts = list(func_strategy_counts.values())
    
    # Sort by count
    sorted_data = sorted(zip(strategies, counts), key=lambda x: x[1], reverse=True)
    strategies, counts = zip(*sorted_data)
    
    bars = ax2.bar(strategies, counts, alpha=0.8, color='darkred')
    ax2.set_xlabel('Optimization Strategy')
    ax2.set_ylabel('Number of Problems')
    ax2.set_title('Hardest Functional Correctness Strategies\n(pass@1 < 0.2)', fontsize=14, fontweight='bold')
    ax2.tick_params(axis='x', rotation=45)
    ax2.grid(True, alpha=0.3)
    
    # Add value labels
    for bar in bars:
        height = bar.get_height()
        ax2.text(bar.get_x() + bar.get_width()/2., height + 0.1,
                f'{int(height)}', ha='center', va='bottom', fontweight='bold')
    
    # 3. Hardest Efficiency Strategies
    eff_area_counts = Counter(eff_strategies['very_hard']['area'])
    eff_delay_counts = Counter(eff_strategies['very_hard']['delay'])
    eff_power_counts = Counter(eff_strategies['very_hard']['power'])
    
    # Combine all strategies for efficiency
    all_eff_strategies = list(eff_area_counts.keys()) + list(eff_delay_counts.keys()) + list(eff_power_counts.keys())
    eff_strategy_counts = Counter(all_eff_strategies)
    
    strategies = list(eff_strategy_counts.keys())
    counts = list(eff_strategy_counts.values())
    
    # Sort by count
    sorted_data = sorted(zip(strategies, counts), key=lambda x: x[1], reverse=True)
    strategies, counts = zip(*sorted_data)
    
    bars = ax3.bar(strategies, counts, alpha=0.8, color='darkorange')
    ax3.set_xlabel('Optimization Strategy')
    ax3.set_ylabel('Number of Problems')
    ax3.set_title('Hardest Efficiency Strategies\n(eff@1 < 0.2)', fontsize=14, fontweight='bold')
    ax3.tick_params(axis='x', rotation=45)
    ax3.grid(True, alpha=0.3)
    
    # Add value labels
    for bar in bars:
        height = bar.get_height()
        ax3.text(bar.get_x() + bar.get_width()/2., height + 0.1,
                f'{int(height)}', ha='center', va='bottom', fontweight='bold')
    
    # 4. Pass@1 vs Eff@1 Scatter Plot with Key Insights
    pass1_scores = [p[1] for p in all_problems]
    eff1_scores = [p[2] for p in all_problems]
    
    # Color points by difficulty
    colors = []
    for p in all_problems:
        if p[1] < 0.2 and p[2] < 0.2:
            colors.append('red')  # Both hard
        elif p[1] >= 0.8 and p[2] < 0.5:
            colors.append('orange')  # Functional but inefficient
        elif p[1] >= 0.8 and p[2] >= 0.8:
            colors.append('green')  # Both easy
        else:
            colors.append('gray')  # Mixed
    
    scatter = ax4.scatter(pass1_scores, eff1_scores, c=colors, alpha=0.7, s=60)
    ax4.set_xlabel('Functional Correctness (pass@1)')
    ax4.set_ylabel('Efficiency (eff@1)')
    ax4.set_title('Pass@1 vs Eff@1 Correlation\nwith Difficulty Classification', fontsize=14, fontweight='bold')
    ax4.grid(True, alpha=0.3)
    
    # Add quadrant lines
    ax4.axhline(y=0.5, color='black', linestyle='--', alpha=0.5, linewidth=2)
    ax4.axvline(x=0.5, color='black', linestyle='--', alpha=0.5, linewidth=2)
    
    # Add quadrant labels
    ax4.text(0.25, 0.75, 'Low Func\nHigh Eff', ha='center', va='center', 
             bbox=dict(boxstyle="round,pad=0.3", facecolor="lightblue", alpha=0.7),
             fontweight='bold')
    ax4.text(0.75, 0.75, 'High Func\nHigh Eff', ha='center', va='center',
             bbox=dict(boxstyle="round,pad=0.3", facecolor="lightgreen", alpha=0.7),
             fontweight='bold')
    ax4.text(0.25, 0.25, 'Low Func\nLow Eff', ha='center', va='center',
             bbox=dict(boxstyle="round,pad=0.3", facecolor="lightcoral", alpha=0.7),
             fontweight='bold')
    ax4.text(0.75, 0.25, 'High Func\nLow Eff', ha='center', va='center',
             bbox=dict(boxstyle="round,pad=0.3", facecolor="lightyellow", alpha=0.7),
             fontweight='bold')
    
    # Add legend for colors
    legend_elements = [
        plt.scatter([], [], c='red', s=60, label='Both Hard'),
        plt.scatter([], [], c='orange', s=60, label='Functional but Inefficient'),
        plt.scatter([], [], c='green', s=60, label='Both Easy'),
        plt.scatter([], [], c='gray', s=60, label='Mixed')
    ]
    ax4.legend(handles=legend_elements, loc='lower right')
    
    # Add overall statistics
    overall_pass1 = data['overall']['pass@1']
    overall_eff1 = data['overall']['eff@1']
    ax4.text(0.02, 0.98, f'Overall: pass@1={overall_pass1:.1%}, eff@1={overall_eff1:.1%}', 
             transform=ax4.transAxes, fontsize=10, fontweight='bold',
             bbox=dict(boxstyle="round,pad=0.3", facecolor="white", alpha=0.8))
    
    plt.tight_layout()
    plt.savefig('/oscar/data/sreda/mabdelat/MetricTune/llm_failure_analysis_key_insights.png', 
                dpi=300, bbox_inches='tight')
    plt.show()

if __name__ == "__main__":
    create_key_insights_plot()
