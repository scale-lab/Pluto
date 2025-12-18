# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
import os 
import re
import math
import json
import numpy as np 
import matplotlib.pyplot as plt

from pyverilog.vparser.parser import parse
from pyverilog.ast_code_generator.codegen import ASTCodeGenerator
from pyverilog.vparser.ast import ModuleDef


os.environ['PYVERILOG_IVERILOG'] = './core/eval/iverilog-wrapper.sh'

def rename_top_module_to_op_model(input_file, output_file=None):
    pattern = re.compile(r'^\s*module\s+(\w+)', flags=re.MULTILINE)

    with open(input_file, 'r') as f:
        data = f.read()
    
    match = pattern.search(data)
    if match:
        module_name = match.group(1)
        if module_name != 'opt_model':
            start, end = match.span(1)  
                     
            def replace_first_module(m):
                prefix = m.group(0)[:-len(m.group(1))]  
                return prefix + 'opt_model'
            
            updated_data = pattern.sub(replace_first_module, data, count=1)
        else:
            updated_data = data
    else:
        updated_data = data
    
    target_file = output_file if output_file else input_file
    with open(target_file, 'w') as f:
        f.write(updated_data)
    


def plot_eff_pass_each_k(pass_at_k_by_problem, eff_at_k_by_problem, metric,
                         k_list, save_dir, prefix="eff_pass",
                         clip_to_unit=False, autoscale_ylim=True):

    os.makedirs(save_dir, exist_ok=True)

    pass_dict = {d['problem']: d.get('pass@k') for d in pass_at_k_by_problem}
    eff_dict  = {d['problem']: d.get('eff@k')  for d in eff_at_k_by_problem}

    saved_paths = []

    for k_idx, k_val in enumerate(k_list):
        # Collect valid rows for this k
        rows = []
        for p in (set(pass_dict) & set(eff_dict)):
            pv = pass_dict[p]; ev = eff_dict[p]
            if not (isinstance(pv, list) and len(pv) > k_idx):
                continue
            if not (isinstance(ev, list) and len(ev) > k_idx and isinstance(ev[k_idx], dict)):
                continue

            p_k = pv[k_idx]
            e_k = ev[k_idx].get(metric)

            if p_k is None or e_k is None:
                continue
            if (isinstance(p_k, float) and math.isnan(p_k)) or (isinstance(e_k, float) and math.isnan(e_k)):
                continue

            rows.append((p, float(p_k), float(e_k)))

        # If nothing to plot for this k, still emit a small placeholder image
        out_path = os.path.join(save_dir, f"{prefix}_k{k_val}.png")
        if not rows:
            fig, ax = plt.subplots(figsize=(8, 3))
            ax.text(0.5, 0.5, f"No valid data for k={k_val}", ha='center', va='center')
            ax.axis('off')
            plt.savefig(out_path, bbox_inches='tight'); plt.close()
            saved_paths.append(out_path)
            continue

        # Sort by eff desc
        rows.sort(key=lambda t: t[2], reverse=True)
        problems  = [r[0] for r in rows]
        pass_vals = np.array([r[1] for r in rows], dtype=float)
        eff_vals  = np.array([r[2] for r in rows], dtype=float)

        if clip_to_unit:
            pass_vals = np.clip(pass_vals, 0.0, 1.0)
            eff_vals  = np.clip(eff_vals,  0.0, 1.0)

        # Stacked: eff + (pass - eff, clipped at 0)
        extra_pass = np.maximum(0.0, pass_vals - eff_vals)

        x = np.arange(len(problems))
        fig, ax = plt.subplots(figsize=(12, 5))
        ax.bar(x, eff_vals, 0.8, label=f'eff@{k_val}',
               color='skyblue', zorder=2)
        ax.bar(x, extra_pass, 0.8, bottom=eff_vals,
               label=f'pass@{k_val}',
               color='indianred', zorder=3)

        ax.set_xticks([])  # hide problem names if many
        if autoscale_ylim:
            ymax = float(np.nanmax(eff_vals + extra_pass))
            ax.set_ylim(0, ymax * 1.05 if ymax > 0 else 1.0)
        else:
            ax.set_ylim(0, 1.05)

        ax.set_xlim([-1, len(x)])
        ax.set_ylabel("Metric Value")
        ax.set_xlabel(f"Problems (sorted by eff@{k_val})")
        ax.set_title(f"@{k_val}")
        ax.legend(loc='upper right')
        ax.grid(True, axis='y', linestyle='--', alpha=0.5, zorder=1)

        plt.tight_layout()
        plt.savefig(out_path, bbox_inches='tight')
        plt.close()
        saved_paths.append(out_path)

    return saved_paths



def write_json(n, k_list, pass_at_k_by_problem, eff_at_k_by_problem, metric, save_path):
    combined = {}
    K = len(k_list)

    pass_sum = [0.0] * K
    eff_sum  = [0.0] * K
    counts   = [0]   * K  # per-k denominators

    for problem_pass, problem_eff in zip(pass_at_k_by_problem, eff_at_k_by_problem):
        prob_name = problem_pass.get("problem") or problem_eff.get("problem")

        pass_val = problem_pass.get("pass@k")
        eff_val  = problem_eff.get("eff@k")

        entry = {}

        for i, k in enumerate(k_list):
            p_i = pass_val[i] if (isinstance(pass_val, list) and len(pass_val) > i) else None
            e_i = (
                eff_val[i].get(metric)
                if (isinstance(eff_val, list) and len(eff_val) > i and isinstance(eff_val[i], dict) and metric in eff_val[i])
                else None
            )

            entry[f"pass@{k}"] = p_i
            entry[f"eff@{k}"]  = e_i

            if p_i is not None:
                pass_sum[i] += p_i
                counts[i]   += 1
            if e_i is not None:
                eff_sum[i]  += e_i

        combined[prob_name] = entry

    # Compute overall using per-k counts
    overall = {}
    for i, k in enumerate(k_list):
        overall[f"pass@{k}"] = round(pass_sum[i] / counts[i], 4) if counts[i] else None
        overall[f"eff@{k}"]  = round(eff_sum[i]  / counts[i], 4) if counts[i] else None
    overall["n"] = n

    combined["overall"] = overall

    os.makedirs(os.path.dirname(save_path), exist_ok=True)
    with open(save_path, "w") as f:
        json.dump(combined, f, indent=4)
