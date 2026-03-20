# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
#!/usr/bin/env python3
#!/usr/bin/env python3
"""
Comprehensive Analysis of Pass@1 and Eff@1 Metrics Across Area, Delay, and Power Optimizations
Generates correlation plots and categorizes optimization strategies by difficulty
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

def categorize_by_difficulty(eff_scores, thresholds=(0.3, 0.7)):
    """Categorize strategies by difficulty based on eff@1 scores"""
    hard_threshold, easy_threshold = thresholds
    
    categories = {
        'hard': [],      # eff@1 < 0.3
        'medium': [],    # 0.3 ≤ eff@1 < 0.7
        'easy': []       # eff@1 ≥ 0.7
    }
    
    for strategy, scores in eff_scores.items():
        avg_score = np.mean(scores) if scores else 0
        
        if avg_score < hard_threshold:
            categories['hard'].append((strategy, avg_score))
        elif avg_score < easy_threshold:
            categories['medium'].append((strategy, avg_score))
        else:
            categories['easy'].append((strategy, avg_score))
    
    # Sort by average score
    for category in categories:
        categories[category].sort(key=lambda x: x[1])
    
    return categories

def create_comprehensive_analysis():
    """Create comprehensive analysis plots and categorization"""
    
    # Load data
    metrics = load_metrics()
    strategies = get_optimization_strategies()
    
    # Create the main plot
    fig = plt.figure(figsize=(20, 16))
    
    # 1. Pass@1 vs Eff@1 Correlation for Area Optimization
    ax1 = plt.subplot(3, 4, 1)
    area_data = []
    for problem, data in metrics['area'].items():
        if problem != 'overall' and isinstance(data, dict):
            area_data.append((data['pass@1'], data['eff@1'], problem))
    
    pass1_area = [d[0] for d in area_data]
    eff1_area = [d[1] for d in area_data]
    
    scatter = ax1.scatter(pass1_area, eff1_area, alpha=0.7, s=60, c='skyblue')
    ax1.set_xlabel('Pass@1')
    ax1.set_ylabel('Eff@1')
    ax1.set_title('Area Optimization\nPass@1 vs Eff@1 Correlation')
    ax1.grid(True, alpha=0.3)
    
    # Add correlation coefficient
    corr_coef = np.corrcoef(pass1_area, eff1_area)[0, 1]
    ax1.text(0.05, 0.95, f'Correlation: {corr_coef:.3f}', transform=ax1.transAxes,
             bbox=dict(boxstyle="round,pad=0.3", facecolor="white", alpha=0.8))
    
    # 2. Pass@1 vs Eff@1 Correlation for Delay Optimization
    ax2 = plt.subplot(3, 4, 2)
    delay_data = []
    for problem, data in metrics['delay'].items():
        if problem != 'overall' and isinstance(data, dict):
            delay_data.append((data['pass@1'], data['eff@1'], problem))
    
    pass1_delay = [d[0] for d in delay_data]
    eff1_delay = [d[1] for d in delay_data]
    
    scatter = ax2.scatter(pass1_delay, eff1_delay, alpha=0.7, s=60, c='lightcoral')
    ax2.set_xlabel('Pass@1')
    ax2.set_ylabel('Eff@1')
    ax2.set_title('Delay Optimization\nPass@1 vs Eff@1 Correlation')
    ax2.grid(True, alpha=0.3)
    
    # Add correlation coefficient
    corr_coef = np.corrcoef(pass1_delay, eff1_delay)[0, 1]
    ax2.text(0.05, 0.95, f'Correlation: {corr_coef:.3f}', transform=ax2.transAxes,
             bbox=dict(boxstyle="round,pad=0.3", facecolor="white", alpha=0.8))
    
    # 3. Pass@1 vs Eff@1 Correlation for Power Optimization
    ax3 = plt.subplot(3, 4, 3)
    power_data = []
    for problem, data in metrics['power'].items():
        if problem != 'overall' and isinstance(data, dict):
            power_data.append((data['pass@1'], data['eff@1'], problem))
    
    pass1_power = [d[0] for d in power_data]
    eff1_power = [d[1] for d in power_data]
    
    scatter = ax3.scatter(pass1_power, eff1_power, alpha=0.7, s=60, c='lightgreen')
    ax3.set_xlabel('Pass@1')
    ax3.set_ylabel('Eff@1')
    ax3.set_title('Power Optimization\nPass@1 vs Eff@1 Correlation')
    ax3.grid(True, alpha=0.3)
    
    # Add correlation coefficient
    corr_coef = np.corrcoef(pass1_power, eff1_power)[0, 1]
    ax3.text(0.05, 0.95, f'Correlation: {corr_coef:.3f}', transform=ax3.transAxes,
             bbox=dict(boxstyle="round,pad=0.3", facecolor="white", alpha=0.8))
    
    # 4. Combined Correlation Plot
    ax4 = plt.subplot(3, 4, 4)
    ax4.scatter(pass1_area, eff1_area, alpha=0.6, s=50, c='skyblue', label='Area')
    ax4.scatter(pass1_delay, eff1_delay, alpha=0.6, s=50, c='lightcoral', label='Delay')
    ax4.scatter(pass1_power, eff1_power, alpha=0.6, s=50, c='lightgreen', label='Power')
    ax4.set_xlabel('Pass@1')
    ax4.set_ylabel('Eff@1')
    ax4.set_title('Combined Correlation Plot\nAll Optimization Types')
    ax4.legend()
    ax4.grid(True, alpha=0.3)
    
    # 5. Area Strategy Difficulty Analysis
    ax5 = plt.subplot(3, 4, 5)
    area_strategy_scores = defaultdict(list)
    
    for problem, data in metrics['area'].items():
        if problem != 'overall' and isinstance(data, dict) and problem in strategies:
            strategy = strategies[problem]['area']
            if strategy:
                area_strategy_scores[strategy].append(data['eff@1'])
    
    # Calculate average scores and categorize
    area_avg_scores = {strategy: np.mean(scores) for strategy, scores in area_strategy_scores.items()}
    area_categories = categorize_by_difficulty(area_strategy_scores)
    
    # Plot area strategy difficulty
    strategies_list = list(area_avg_scores.keys())
    scores_list = list(area_avg_scores.values())
    
    bars = ax5.bar(strategies_list, scores_list, alpha=0.8, color='skyblue')
    ax5.set_xlabel('Area Optimization Strategy')
    ax5.set_ylabel('Average Eff@1 Score')
    ax5.set_title('Area Strategy Difficulty\n(Based on Eff@1)')
    ax5.tick_params(axis='x', rotation=45)
    ax5.grid(True, alpha=0.3)
    
    # Add difficulty thresholds
    ax5.axhline(y=0.3, color='red', linestyle='--', alpha=0.7, label='Hard Threshold')
    ax5.axhline(y=0.7, color='green', linestyle='--', alpha=0.7, label='Easy Threshold')
    ax5.legend()
    
    # 6. Delay Strategy Difficulty Analysis
    ax6 = plt.subplot(3, 4, 6)
    delay_strategy_scores = defaultdict(list)
    
    for problem, data in metrics['delay'].items():
        if problem != 'overall' and isinstance(data, dict) and problem in strategies:
            strategy = strategies[problem]['delay']
            if strategy:
                delay_strategy_scores[strategy].append(data['eff@1'])
    
    # Calculate average scores and categorize
    delay_avg_scores = {strategy: np.mean(scores) for strategy, scores in delay_strategy_scores.items()}
    delay_categories = categorize_by_difficulty(delay_strategy_scores)
    
    # Plot delay strategy difficulty
    strategies_list = list(delay_avg_scores.keys())
    scores_list = list(delay_avg_scores.values())
    
    bars = ax6.bar(strategies_list, scores_list, alpha=0.8, color='lightcoral')
    ax6.set_xlabel('Delay Optimization Strategy')
    ax6.set_ylabel('Average Eff@1 Score')
    ax6.set_title('Delay Strategy Difficulty\n(Based on Eff@1)')
    ax6.tick_params(axis='x', rotation=45)
    ax6.grid(True, alpha=0.3)
    
    # Add difficulty thresholds
    ax6.axhline(y=0.3, color='red', linestyle='--', alpha=0.7, label='Hard Threshold')
    ax6.axhline(y=0.7, color='green', linestyle='--', alpha=0.7, label='Easy Threshold')
    ax6.legend()
    
    # 7. Power Strategy Difficulty Analysis
    ax7 = plt.subplot(3, 4, 7)
    power_strategy_scores = defaultdict(list)
    
    for problem, data in metrics['power'].items():
        if problem != 'overall' and isinstance(data, dict) and problem in strategies:
            strategy = strategies[problem]['power']
            if strategy:
                power_strategy_scores[strategy].append(data['eff@1'])
    
    # Calculate average scores and categorize
    power_avg_scores = {strategy: np.mean(scores) for strategy, scores in power_strategy_scores.items()}
    power_categories = categorize_by_difficulty(power_strategy_scores)
    
    # Plot power strategy difficulty
    strategies_list = list(power_avg_scores.keys())
    scores_list = list(power_avg_scores.values())
    
    bars = ax7.bar(strategies_list, scores_list, alpha=0.8, color='lightgreen')
    ax7.set_xlabel('Power Optimization Strategy')
    ax7.set_ylabel('Average Eff@1 Score')
    ax7.set_title('Power Strategy Difficulty\n(Based on Eff@1)')
    ax7.tick_params(axis='x', rotation=45)
    ax7.grid(True, alpha=0.3)
    
    # Add difficulty thresholds
    ax7.axhline(y=0.3, color='red', linestyle='--', alpha=0.7, label='Hard Threshold')
    ax7.axhline(y=0.7, color='green', linestyle='--', alpha=0.7, label='Easy Threshold')
    ax7.legend()
    
    # 8. Overall Performance Comparison
    ax8 = plt.subplot(3, 4, 8)
    
    # Calculate overall statistics
    overall_stats = {}
    for metric_type in ['area', 'delay', 'power']:
        overall_data = metrics[metric_type].get('overall', {})
        overall_stats[metric_type] = {
            'pass@1': overall_data.get('pass@1', 0),
            'eff@1': overall_data.get('eff@1', 0)
        }
    
    metrics_list = ['Area', 'Delay', 'Power']
    pass1_scores = [overall_stats[m]['pass@1'] for m in ['area', 'delay', 'power']]
    eff1_scores = [overall_stats[m]['eff@1'] for m in ['area', 'delay', 'power']]
    
    x = np.arange(len(metrics_list))
    width = 0.35
    
    bars1 = ax8.bar(x - width/2, pass1_scores, width, label='Pass@1', alpha=0.8)
    bars2 = ax8.bar(x + width/2, eff1_scores, width, label='Eff@1', alpha=0.8)
    
    ax8.set_xlabel('Optimization Type')
    ax8.set_ylabel('Score')
    ax8.set_title('Overall Performance Comparison')
    ax8.set_xticks(x)
    ax8.set_xticklabels(metrics_list)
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
    
    # 9. Strategy Count Analysis
    ax9 = plt.subplot(3, 4, 9)
    
    # Count strategies by difficulty
    area_counts = [len(area_categories['hard']), len(area_categories['medium']), len(area_categories['easy'])]
    delay_counts = [len(delay_categories['hard']), len(delay_categories['medium']), len(delay_categories['easy'])]
    power_counts = [len(power_categories['hard']), len(power_categories['medium']), len(power_categories['easy'])]
    
    categories = ['Hard', 'Medium', 'Easy']
    x = np.arange(len(categories))
    width = 0.25
    
    bars1 = ax9.bar(x - width, area_counts, width, label='Area', alpha=0.8)
    bars2 = ax9.bar(x, delay_counts, width, label='Delay', alpha=0.8)
    bars3 = ax9.bar(x + width, power_counts, width, label='Power', alpha=0.8)
    
    ax9.set_xlabel('Difficulty Level')
    ax9.set_ylabel('Number of Strategies')
    ax9.set_title('Strategy Count by Difficulty')
    ax9.set_xticks(x)
    ax9.set_xticklabels(categories)
    ax9.legend()
    ax9.grid(True, alpha=0.3)
    
    # 10. Eff@1 Distribution Histograms
    ax10 = plt.subplot(3, 4, 10)
    
    ax10.hist(eff1_area, bins=20, alpha=0.6, label='Area', color='skyblue')
    ax10.hist(eff1_delay, bins=20, alpha=0.6, label='Delay', color='lightcoral')
    ax10.hist(eff1_power, bins=20, alpha=0.6, label='Power', color='lightgreen')
    
    ax10.set_xlabel('Eff@1 Score')
    ax10.set_ylabel('Frequency')
    ax10.set_title('Eff@1 Score Distribution')
    ax10.legend()
    ax10.grid(True, alpha=0.3)
    
    # 11. Pass@1 Distribution Histograms
    ax11 = plt.subplot(3, 4, 11)
    
    ax11.hist(pass1_area, bins=20, alpha=0.6, label='Area', color='skyblue')
    ax11.hist(pass1_delay, bins=20, alpha=0.6, label='Delay', color='lightcoral')
    ax11.hist(pass1_power, bins=20, alpha=0.6, label='Power', color='lightgreen')
    
    ax11.set_xlabel('Pass@1 Score')
    ax11.set_ylabel('Frequency')
    ax11.set_title('Pass@1 Score Distribution')
    ax11.legend()
    ax11.grid(True, alpha=0.3)
    
    # 12. Summary Statistics
    ax12 = plt.subplot(3, 4, 12)
    ax12.axis('off')
    
    # Calculate summary statistics
    summary_text = f"""
    SUMMARY STATISTICS
    
    Overall Performance:
    • Area: pass@1={overall_stats['area']['pass@1']:.1%}, eff@1={overall_stats['area']['eff@1']:.1%}
    • Delay: pass@1={overall_stats['delay']['pass@1']:.1%}, eff@1={overall_stats['delay']['eff@1']:.1%}
    • Power: pass@1={overall_stats['power']['pass@1']:.1%}, eff@1={overall_stats['power']['eff@1']:.1%}
    
    Strategy Difficulty Distribution:
    
    AREA OPTIMIZATION:
    • Hard: {len(area_categories['hard'])} strategies
    • Medium: {len(area_categories['medium'])} strategies  
    • Easy: {len(area_categories['easy'])} strategies
    
    DELAY OPTIMIZATION:
    • Hard: {len(delay_categories['hard'])} strategies
    • Medium: {len(delay_categories['medium'])} strategies
    • Easy: {len(delay_categories['easy'])} strategies
    
    POWER OPTIMIZATION:
    • Hard: {len(power_categories['hard'])} strategies
    • Medium: {len(power_categories['medium'])} strategies
    • Easy: {len(power_categories['easy'])} strategies
    
    Correlation Coefficients:
    • Area: {np.corrcoef(pass1_area, eff1_area)[0, 1]:.3f}
    • Delay: {np.corrcoef(pass1_delay, eff1_delay)[0, 1]:.3f}
    • Power: {np.corrcoef(pass1_power, eff1_power)[0, 1]:.3f}
    """
    
    ax12.text(0.05, 0.95, summary_text, transform=ax12.transAxes, fontsize=10,
              verticalalignment='top', fontfamily='monospace')
    
    plt.tight_layout()
    plt.savefig(f'comprehensive_metrics_analysis_{MODEL}.png', 
                dpi=300, bbox_inches='tight')
    plt.show()
    
    return area_categories, delay_categories, power_categories, area_avg_scores, delay_avg_scores, power_avg_scores

def print_difficulty_categories(area_categories, delay_categories, power_categories, 
                               area_avg_scores, delay_avg_scores, power_avg_scores):
    """Print detailed difficulty categorization"""
    
    print("=" * 80)
    print("OPTIMIZATION STRATEGY DIFFICULTY CATEGORIZATION")
    print("Based on Eff@1 scores (Hard: <0.3, Medium: 0.3-0.7, Easy: ≥0.7)")
    print("=" * 80)
    
    for metric_type, categories, avg_scores in [
        ("AREA", area_categories, area_avg_scores),
        ("DELAY", delay_categories, delay_avg_scores),
        ("POWER", power_categories, power_avg_scores)
    ]:
        print(f"\n{metric_type} OPTIMIZATION STRATEGIES:")
        print("-" * 50)
        
        for difficulty in ['hard', 'medium', 'easy']:
            print(f"\n{difficulty.upper()} (Eff@1 {'<' if difficulty == 'hard' else '≥' if difficulty == 'easy' else '0.3-0.7'}{'0.3' if difficulty == 'hard' else '0.7' if difficulty == 'easy' else ''}):")
            if categories[difficulty]:
                for strategy, score in categories[difficulty]:
                    print(f"  • {strategy}: {score:.3f}")
            else:
                print("  • No strategies in this category")
    
    print("\n" + "=" * 80)
    print("DETAILED STRATEGY RANKINGS BY METRIC")
    print("=" * 80)
    
    for metric_type, avg_scores in [
        ("AREA", area_avg_scores),
        ("DELAY", delay_avg_scores),
        ("POWER", power_avg_scores)
    ]:
        print(f"\n{metric_type} OPTIMIZATION STRATEGIES (Ranked by Eff@1):")
        print("-" * 50)
        
        sorted_strategies = sorted(avg_scores.items(), key=lambda x: x[1], reverse=True)
        for i, (strategy, score) in enumerate(sorted_strategies, 1):
            difficulty = "EASY" if score >= 0.7 else "MEDIUM" if score >= 0.3 else "HARD"
            print(f"  {i:2d}. {strategy:25s}: {score:.3f} ({difficulty})")

if __name__ == "__main__":
    area_categories, delay_categories, power_categories, area_avg_scores, delay_avg_scores, power_avg_scores = create_comprehensive_analysis()
    print_difficulty_categories(area_categories, delay_categories, power_categories, 
                               area_avg_scores, delay_avg_scores, power_avg_scores)
