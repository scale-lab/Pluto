# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
#!/usr/bin/env python3
import matplotlib.pyplot as plt
import numpy as np

# Data from our analysis
categories = ['Arithmetic\nOptimization', 'Logic\nSimplification', 'FSM\nOptimization', 
              'Sequential\nOptimization', 'Already\nOptimized', 'Memory\nOptimization', 
              'Resource\nSharing', 'Counter\nOptimization', 'operator_\ninference', 
              'Control Logic\nOptimization', 'Reduction\nOperator', 'Register\nOptimization', 
              'Empty', 'Boolean Logic\nOptimization', 'Multiplexer\nOptimization']
counts = [27, 22, 19, 12, 9, 5, 5, 3, 3, 2, 2, 2, 2, 1, 1]

# Create the plot
fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(16, 8))

# Bar chart
bars = ax1.bar(range(len(categories)), counts, color=plt.cm.viridis(np.linspace(0, 1, len(categories))))
ax1.set_xlabel('Area Optimization Categories', fontsize=12)
ax1.set_ylabel('Number of Benchmarks', fontsize=12)
ax1.set_title('Area Optimization Strategies Distribution', fontsize=14, fontweight='bold')
ax1.set_xticks(range(len(categories)))
ax1.set_xticklabels(categories, rotation=45, ha='right', fontsize=10)
ax1.grid(axis='y', alpha=0.3)

# Add value labels on bars
for i, bar in enumerate(bars):
    height = bar.get_height()
    ax1.text(bar.get_x() + bar.get_width()/2., height + 0.1,
             f'{int(height)}', ha='center', va='bottom', fontweight='bold')

# Pie chart for top 8 categories
top_categories = categories[:8]
top_counts = counts[:8]
other_count = sum(counts[8:])
if other_count > 0:
    top_categories.append('Others')
    top_counts.append(other_count)

colors = plt.cm.Set3(np.linspace(0, 1, len(top_categories)))
wedges, texts, autotexts = ax2.pie(top_counts, labels=top_categories, autopct='%1.1f%%', 
                                  colors=colors, startangle=90)
ax2.set_title('Top Area Optimization Categories\n(Percentage Distribution)', fontsize=14, fontweight='bold')

# Improve text readability
for autotext in autotexts:
    autotext.set_color('white')
    autotext.set_fontweight('bold')
    autotext.set_fontsize(10)

plt.tight_layout()
plt.savefig('area_optimization_summary.png', dpi=300, bbox_inches='tight')
print("Plot saved as 'area_optimization_summary.png'")
plt.show()
