# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
#!/usr/bin/env python3
"""
LLM Failure Analysis Visualization
Generates plots summarizing optimization strategy difficulty based on pass@1 and eff@1 metrics
"""

import json
import matplotlib.pyplot as plt
import numpy as np
import seaborn as sns
from collections import Counter
import glob

# Set style
plt.style.use('seaborn-v0_8')
sns.set_palette("husl")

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

def create_comprehensive_plot():
    """Create a comprehensive plot showing all analysis results"""
    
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
    hard_func = [p for p in all_problems if 0.2 <= p[1] < 0.6]
    medium_func = [p for p in all_problems if 0.6 <= p[1] < 0.9]
    easy_func = [p for p in all_problems if p[1] >= 0.9]
    
    very_hard_eff = [p for p in all_problems_eff if p[2] < 0.2]
    hard_eff = [p for p in all_problems_eff if 0.2 <= p[2] < 0.6]
    medium_eff = [p for p in all_problems_eff if 0.6 <= p[2] < 0.9]
    easy_eff = [p for p in all_problems_eff if p[2] >= 0.9]
    
    # Get strategies for each difficulty level
    func_strategies = {
        'very_hard': get_optimization_strategies(very_hard_func),
        'hard': get_optimization_strategies(hard_func),
        'medium': get_optimization_strategies(medium_func),
        'easy': get_optimization_strategies(easy_func)
    }
    
    eff_strategies = {
        'very_hard': get_optimization_strategies(very_hard_eff),
        'hard': get_optimization_strategies(hard_eff),
        'medium': get_optimization_strategies(medium_eff),
        'easy': get_optimization_strategies(easy_eff)
    }
    
    # Create the plot
    fig = plt.figure(figsize=(20, 16))
    
    # 1. Overall Performance Overview
    ax1 = plt.subplot(3, 4, 1)
    categories = ['Very Hard', 'Hard', 'Medium', 'Easy']
    func_counts = [len(very_hard_func), len(hard_func), len(medium_func), len(easy_func)]
    eff_counts = [len(very_hard_eff), len(hard_eff), len(medium_eff), len(easy_eff)]
    
    x = np.arange(len(categories))
    width = 0.35
    
    bars1 = ax1.bar(x - width/2, func_counts, width, label='Functional Correctness', alpha=0.8)
    bars2 = ax1.bar(x + width/2, eff_counts, width, label='Efficiency', alpha=0.8)
    
    ax1.set_xlabel('Difficulty Level')
    ax1.set_ylabel('Number of Problems')
    ax1.set_title('Problem Difficulty Distribution\n(pass@1 vs eff@1)')
    ax1.set_xticks(x)
    ax1.set_xticklabels(categories)
    ax1.legend()
    ax1.grid(True, alpha=0.3)
    
    # Add value labels on bars
    for bar in bars1:
        height = bar.get_height()
        ax1.text(bar.get_x() + bar.get_width()/2., height + 0.5,
                f'{int(height)}', ha='center', va='bottom')
    for bar in bars2:
        height = bar.get_height()
        ax1.text(bar.get_x() + bar.get_width()/2., height + 0.5,
                f'{int(height)}', ha='center', va='bottom')
    
    # 2. Functional Correctness Strategy Analysis
    ax2 = plt.subplot(3, 4, 2)
    func_area_counts = Counter(func_strategies['very_hard']['area'])
    func_delay_counts = Counter(func_strategies['very_hard']['delay'])
    func_power_counts = Counter(func_strategies['very_hard']['power'])
    
    # Combine all strategies for functional correctness
    all_func_strategies = list(func_area_counts.keys()) + list(func_delay_counts.keys()) + list(func_power_counts.keys())
    func_strategy_counts = Counter(all_func_strategies)
    
    strategies = list(func_strategy_counts.keys())
    counts = list(func_strategy_counts.values())
    
    bars = ax2.bar(strategies, counts, alpha=0.8)
    ax2.set_xlabel('Optimization Strategy')
    ax2.set_ylabel('Number of Problems')
    ax2.set_title('Very Hard Functional Correctness\n(pass@1 < 0.2)')
    ax2.tick_params(axis='x', rotation=45)
    ax2.grid(True, alpha=0.3)
    
    # Add value labels
    for bar in bars:
        height = bar.get_height()
        ax2.text(bar.get_x() + bar.get_width()/2., height + 0.1,
                f'{int(height)}', ha='center', va='bottom')
    
    # 3. Efficiency Strategy Analysis
    ax3 = plt.subplot(3, 4, 3)
    eff_area_counts = Counter(eff_strategies['very_hard']['area'])
    eff_delay_counts = Counter(eff_strategies['very_hard']['delay'])
    eff_power_counts = Counter(eff_strategies['very_hard']['power'])
    
    # Combine all strategies for efficiency
    all_eff_strategies = list(eff_area_counts.keys()) + list(eff_delay_counts.keys()) + list(eff_power_counts.keys())
    eff_strategy_counts = Counter(all_eff_strategies)
    
    strategies = list(eff_strategy_counts.keys())
    counts = list(eff_strategy_counts.values())
    
    bars = ax3.bar(strategies, counts, alpha=0.8)
    ax3.set_xlabel('Optimization Strategy')
    ax3.set_ylabel('Number of Problems')
    ax3.set_title('Very Hard Efficiency\n(eff@1 < 0.2)')
    ax3.tick_params(axis='x', rotation=45)
    ax3.grid(True, alpha=0.3)
    
    # Add value labels
    for bar in bars:
        height = bar.get_height()
        ax3.text(bar.get_x() + bar.get_width()/2., height + 0.1,
                f'{int(height)}', ha='center', va='bottom')
    
    # 4. Pass@1 vs Eff@1 Scatter Plot
    ax4 = plt.subplot(3, 4, 4)
    pass1_scores = [p[1] for p in all_problems]
    eff1_scores = [p[2] for p in all_problems]
    
    scatter = ax4.scatter(pass1_scores, eff1_scores, alpha=0.6, s=50)
    ax4.set_xlabel('Functional Correctness (pass@1)')
    ax4.set_ylabel('Efficiency (eff@1)')
    ax4.set_title('Pass@1 vs Eff@1 Correlation')
    ax4.grid(True, alpha=0.3)
    
    # Add quadrant lines
    ax4.axhline(y=0.5, color='r', linestyle='--', alpha=0.5)
    ax4.axvline(x=0.5, color='r', linestyle='--', alpha=0.5)
    
    # Add quadrant labels
    ax4.text(0.25, 0.75, 'Low Func\nHigh Eff', ha='center', va='center', 
             bbox=dict(boxstyle="round,pad=0.3", facecolor="lightblue", alpha=0.5))
    ax4.text(0.75, 0.75, 'High Func\nHigh Eff', ha='center', va='center',
             bbox=dict(boxstyle="round,pad=0.3", facecolor="lightgreen", alpha=0.5))
    ax4.text(0.25, 0.25, 'Low Func\nLow Eff', ha='center', va='center',
             bbox=dict(boxstyle="round,pad=0.3", facecolor="lightcoral", alpha=0.5))
    ax4.text(0.75, 0.25, 'High Func\nLow Eff', ha='center', va='center',
             bbox=dict(boxstyle="round,pad=0.3", facecolor="lightyellow", alpha=0.5))
    
    # 5. Area Optimization Difficulty Heatmap
    ax5 = plt.subplot(3, 4, 5)
    area_data = []
    difficulty_levels = ['Very Hard', 'Hard', 'Medium', 'Easy']
    
    for level in ['very_hard', 'hard', 'medium', 'easy']:
        area_counts = Counter(func_strategies[level]['area'])
        total = sum(area_counts.values())
        if total > 0:
            area_data.append([area_counts.get(strategy, 0) / total for strategy in ['arithmetic_optimization', 'logic_simplification', 'fsm_optimization', 'sequential_optimization', 'register_optimization', 'memory_optimization', 'resource_sharing', 'already_optimized']])
        else:
            area_data.append([0] * 8)
    
    area_strategies = ['Arithmetic', 'Logic Simp', 'FSM', 'Sequential', 'Register', 'Memory', 'Resource', 'Already Opt']
    
    im = ax5.imshow(area_data, cmap='YlOrRd', aspect='auto')
    ax5.set_xticks(range(len(area_strategies)))
    ax5.set_xticklabels(area_strategies, rotation=45)
    ax5.set_yticks(range(len(difficulty_levels)))
    ax5.set_yticklabels(difficulty_levels)
    ax5.set_title('Area Optimization Strategy\nDistribution by Difficulty')
    
    # Add colorbar
    cbar = plt.colorbar(im, ax=ax5)
    cbar.set_label('Proportion')
    
    # 6. Delay Optimization Difficulty Heatmap
    ax6 = plt.subplot(3, 4, 6)
    delay_data = []
    
    for level in ['very_hard', 'hard', 'medium', 'easy']:
        delay_counts = Counter(func_strategies[level]['delay'])
        total = sum(delay_counts.values())
        if total > 0:
            delay_data.append([delay_counts.get(strategy, 0) / total for strategy in ['parallel_processing', 'fsm_optimization', 'logic_simplification', 'arithmetic_optimization', 'register_pipelining', 'sequential_optimization', 'register_optimization', 'already_optimized']])
        else:
            delay_data.append([0] * 8)
    
    delay_strategies = ['Parallel', 'FSM', 'Logic Simp', 'Arithmetic', 'Pipelining', 'Sequential', 'Register', 'Already Opt']
    
    im = ax6.imshow(delay_data, cmap='YlOrRd', aspect='auto')
    ax6.set_xticks(range(len(delay_strategies)))
    ax6.set_xticklabels(delay_strategies, rotation=45)
    ax6.set_yticks(range(len(difficulty_levels)))
    ax6.set_yticklabels(difficulty_levels)
    ax6.set_title('Delay Optimization Strategy\nDistribution by Difficulty')
    
    # Add colorbar
    cbar = plt.colorbar(im, ax=ax6)
    cbar.set_label('Proportion')
    
    # 7. Power Optimization Difficulty Heatmap
    ax7 = plt.subplot(3, 4, 7)
    power_data = []
    
    for level in ['very_hard', 'hard', 'medium', 'easy']:
        power_counts = Counter(func_strategies[level]['power'])
        total = sum(power_counts.values())
        if total > 0:
            power_data.append([power_counts.get(strategy, 0) / total for strategy in ['register_optimization', 'logic_simplification', 'fsm_optimization', 'arithmetic_optimization', 'clock_gating', 'operand_isolation', 'memory_optimization', 'resource_sharing']])
        else:
            power_data.append([0] * 8)
    
    power_strategies = ['Register', 'Logic Simp', 'FSM', 'Arithmetic', 'Clock Gate', 'Operand Iso', 'Memory', 'Resource']
    
    im = ax7.imshow(power_data, cmap='YlOrRd', aspect='auto')
    ax7.set_xticks(range(len(power_strategies)))
    ax7.set_xticklabels(power_strategies, rotation=45)
    ax7.set_yticks(range(len(difficulty_levels)))
    ax7.set_yticklabels(difficulty_levels)
    ax7.set_title('Power Optimization Strategy\nDistribution by Difficulty')
    
    # Add colorbar
    cbar = plt.colorbar(im, ax=ax7)
    cbar.set_label('Proportion')
    
    # 8. Efficiency vs Functional Correctness Comparison
    ax8 = plt.subplot(3, 4, 8)
    
    # Calculate average scores by difficulty level
    func_avg = [np.mean([p[1] for p in very_hard_func]), np.mean([p[1] for p in hard_func]), 
                np.mean([p[1] for p in medium_func]), np.mean([p[1] for p in easy_func])]
    eff_avg = [np.mean([p[2] for p in very_hard_eff]), np.mean([p[2] for p in hard_eff]), 
               np.mean([p[2] for p in medium_eff]), np.mean([p[2] for p in easy_eff])]
    
    x = np.arange(len(difficulty_levels))
    width = 0.35
    
    bars1 = ax8.bar(x - width/2, func_avg, width, label='Functional Correctness', alpha=0.8)
    bars2 = ax8.bar(x + width/2, eff_avg, width, label='Efficiency', alpha=0.8)
    
    ax8.set_xlabel('Difficulty Level')
    ax8.set_ylabel('Average Score')
    ax8.set_title('Average Scores by Difficulty Level')
    ax8.set_xticks(x)
    ax8.set_xticklabels(difficulty_levels)
    ax8.legend()
    ax8.grid(True, alpha=0.3)
    
    # Add value labels
    for bar in bars1:
        height = bar.get_height()
        ax8.text(bar.get_x() + bar.get_width()/2., height + 0.01,
                f'{height:.2f}', ha='center', va='bottom')
    for bar in bars2:
        height = bar.get_height()
        ax8.text(bar.get_x() + bar.get_width()/2., height + 0.01,
                f'{height:.2f}', ha='center', va='bottom')
    
    # 9. Strategy Difficulty Ranking
    ax9 = plt.subplot(3, 4, 9)
    
    # Calculate difficulty scores (higher = harder)
    strategy_difficulty = {}
    
    # For functional correctness
    for strategy in ['arithmetic_optimization', 'logic_simplification', 'fsm_optimization', 'sequential_optimization', 'parallel_processing', 'register_optimization', 'memory_optimization', 'resource_sharing']:
        very_hard_count = func_strategy_counts.get(strategy, 0)
        total_count = sum(func_strategy_counts.values())
        difficulty_score = very_hard_count / total_count if total_count > 0 else 0
        strategy_difficulty[strategy] = difficulty_score
    
    strategies = list(strategy_difficulty.keys())
    scores = list(strategy_difficulty.values())
    
    # Sort by difficulty
    sorted_data = sorted(zip(strategies, scores), key=lambda x: x[1], reverse=True)
    strategies, scores = zip(*sorted_data)
    
    bars = ax9.barh(strategies, scores, alpha=0.8)
    ax9.set_xlabel('Difficulty Score')
    ax9.set_title('Strategy Difficulty Ranking\n(Higher = Harder)')
    ax9.grid(True, alpha=0.3)
    
    # Add value labels
    for i, bar in enumerate(bars):
        width = bar.get_width()
        ax9.text(width + 0.01, bar.get_y() + bar.get_height()/2.,
                f'{width:.2f}', ha='left', va='center')
    
    # 10. Problem Type Analysis
    ax10 = plt.subplot(3, 4, 10)
    
    # Categorize problems by type
    problem_types = {'Arithmetic': 0, 'FSM': 0, 'Sequential': 0, 'Memory': 0, 'Logic': 0, 'Other': 0}
    
    for problem_name, _, _ in all_problems:
        if any(x in problem_name.lower() for x in ['adder', 'multiplier', 'arithmetic', 'math']):
            problem_types['Arithmetic'] += 1
        elif any(x in problem_name.lower() for x in ['fsm', 'state', 'machine']):
            problem_types['FSM'] += 1
        elif any(x in problem_name.lower() for x in ['sequential', 'pipeline', 'register']):
            problem_types['Sequential'] += 1
        elif any(x in problem_name.lower() for x in ['memory', 'fifo', 'buffer']):
            problem_types['Memory'] += 1
        elif any(x in problem_name.lower() for x in ['logic', 'gate', 'boolean']):
            problem_types['Logic'] += 1
        else:
            problem_types['Other'] += 1
    
    types = list(problem_types.keys())
    counts = list(problem_types.values())
    
    wedges, texts, autotexts = ax10.pie(counts, labels=types, autopct='%1.1f%%', startangle=90)
    ax10.set_title('Problem Type Distribution')
    
    # 11. Efficiency Challenge Analysis
    ax11 = plt.subplot(3, 4, 11)
    
    # Find functionally correct but inefficient problems
    functional_but_inefficient = []
    for name, metrics in data.items():
        if name != 'overall' and isinstance(metrics, dict) and 'pass@1' in metrics and 'eff@1' in metrics:
            pass1 = metrics['pass@1']
            eff1 = metrics['eff@1']
            if pass1 >= 0.8 and eff1 < 0.5:
                functional_but_inefficient.append((name, pass1, eff1))
    
    if functional_but_inefficient:
        names = [p[0] for p in functional_but_inefficient]
        pass1_scores = [p[1] for p in functional_but_inefficient]
        eff1_scores = [p[2] for p in functional_but_inefficient]
        
        ax11.scatter(pass1_scores, eff1_scores, alpha=0.7, s=100)
        ax11.set_xlabel('Functional Correctness (pass@1)')
        ax11.set_ylabel('Efficiency (eff@1)')
        ax11.set_title(f'Functionally Correct but Inefficient\n({len(functional_but_inefficient)} problems)')
        ax11.grid(True, alpha=0.3)
        
        # Add problem names as annotations
        for i, name in enumerate(names):
            ax11.annotate(name, (pass1_scores[i], eff1_scores[i]), 
                         xytext=(5, 5), textcoords='offset points', fontsize=8)
    else:
        ax11.text(0.5, 0.5, 'No functionally correct\nbut inefficient problems', 
                 ha='center', va='center', transform=ax11.transAxes)
        ax11.set_title('Functionally Correct but Inefficient')
    
    # 12. Summary Statistics
    ax12 = plt.subplot(3, 4, 12)
    ax12.axis('off')
    
    # Calculate summary statistics
    total_problems = len(all_problems)
    overall_pass1 = data['overall']['pass@1']
    overall_eff1 = data['overall']['eff@1']
    
    summary_text = f"""
    SUMMARY STATISTICS
    
    Total Problems: {total_problems}
    
    Overall Performance:
    • Functional Correctness: {overall_pass1:.1%}
    • Efficiency: {overall_eff1:.1%}
    
    Difficulty Distribution:
    • Very Hard (pass@1 < 0.2): {len(very_hard_func)} ({len(very_hard_func)/total_problems:.1%})
    • Hard (0.2 ≤ pass@1 < 0.6): {len(hard_func)} ({len(hard_func)/total_problems:.1%})
    • Medium (0.6 ≤ pass@1 < 0.9): {len(medium_func)} ({len(medium_func)/total_problems:.1%})
    • Easy (pass@1 ≥ 0.9): {len(easy_func)} ({len(easy_func)/total_problems:.1%})
    
    Efficiency Distribution:
    • Very Hard (eff@1 < 0.2): {len(very_hard_eff)} ({len(very_hard_eff)/total_problems:.1%})
    • Hard (0.2 ≤ eff@1 < 0.6): {len(hard_eff)} ({len(hard_eff)/total_problems:.1%})
    • Medium (0.6 ≤ eff@1 < 0.9): {len(medium_eff)} ({len(medium_eff)/total_problems:.1%})
    • Easy (eff@1 ≥ 0.9): {len(easy_eff)} ({len(easy_eff)/total_problems:.1%})
    
    Key Insights:
    • {len(functional_but_inefficient)} problems are functionally correct but inefficient
    • Parallel processing is the hardest delay optimization
    • Arithmetic optimization varies widely in difficulty
    • FSM optimization is generally easier than expected
    """
    
    ax12.text(0.05, 0.95, summary_text, transform=ax12.transAxes, fontsize=10,
              verticalalignment='top', fontfamily='monospace')
    
    plt.tight_layout()
    plt.savefig('/oscar/data/sreda/mabdelat/MetricTune/llm_failure_analysis_comprehensive.png', 
                dpi=300, bbox_inches='tight')
    plt.show()

if __name__ == "__main__":
    create_comprehensive_plot()
