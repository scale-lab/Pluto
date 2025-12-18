# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
## Problem Formulation 1: Input (Unoptimized Code) -------> Output (Optimized Code)
SYS_PROMPT_P1 = lambda metric: f"""
Your objective is to optimize the given Verilog Code to obtain better {metric} synthesis results.
"""

USER_INSTRUCTION_P1 = lambda metric, problem, unopt: f"""

Rewrite given verilog code to be more efficient in terms of {metric} following [Instructions]: 

[Problem Description]
{problem}

[Unoptimized Verilog]
```verilog
{unopt}
```

[Instructions]
- You must name your top module "opt_model"

Give me complete {metric} optimized code. 
"""




## Problem Formulation 1 (with optimization strategies): Input (Unoptimized Code) -------> Output (Optimized Code)

# Define optimization strategies for each metric
OPTIMIZATION_STRATEGIES = {
    "area": [
        "logic simplification",
        "fsm optimization",
        "arithmetic optimization",
        "register optimization",
        "sequential optimization",
        "resource sharing",
        "memory optimization"
    ],
    "delay": [
        "logic simplification",
        "fsm optimization",
        "arithmetic optimization",
        "register optimization",
        "parallel processing",
        "sequential optimization",
        "resource sharing",
        "memory optimization",
        "register pipelining"
    ],
    "power": [
        "logic simplification",
        "fsm optimization",
        "arithmetic optimization",
        "register optimization",
        "resource sharing",
        "memory optimization",
        "clock gating",
        "operand isolation"
    ]
}

SYS_PROMPT_P3 = lambda metric: f"""
Your objective is to optimize the given Verilog Code to obtain better {metric} synthesis results.
"""

USER_INSTRUCTION_P3 = lambda metric, problem, unopt: f"""

Rewrite given verilog code to be more {metric} efficient following [Instructions]: 

[Problem Description]
{problem}

[Unoptimized Verilog]
```verilog
{unopt}
```

[Instructions]
- You must name your top module "opt_model"
- Apply these {metric} optimization techniques:
{chr(10).join(f"  * {strategy}" for strategy in OPTIMIZATION_STRATEGIES.get(metric, []))}

Give me complete {metric} optimized code. 
"""





## Problem Formulation 2: Input (Natural Language Prompt) -------> Output (Optimized Code)
SYS_PROMPT_P2 = lambda metric: f"""
Your objective is to generate the most {metric} optimized Verilog Code given the natural language description.
"""

USER_INSTRUCTION_P2 = lambda metric, problem, header: f"""
[Instructions]
- You must name your top module "opt_model"

Generate most efficient Verilog code in terms of {metric} for the given problem following [Instructions]: 

[Problem Description]
{problem}

Give me complete code. 
{header}

"""
