# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
#!/usr/bin/env python3
import os
import json
import argparse
import numpy as np
import matplotlib.pyplot as plt

from core.eval.metrics import compute_efficiency_score, compute_efficiency_score_normalized

def is_valid_metric(value):
    return isinstance(value, (int, float)) and value > 0

def read_file(path):
    with open(path, 'r') as f:
        return f.read()

def plot_area_eff_sampling_diversity():
    k_values = [1, 10, 20]
    eff_values = [0.9243534483, 0.9625, 1.0]

    plt.figure(figsize=(6, 4))
    plt.plot(k_values, eff_values, marker='o', color='#8bbfdb', linewidth=2, markersize=8, label='Normalized Area eff@k')

    for k, eff in zip(k_values, eff_values):
        plt.text(k, eff + 0.01, f"{eff:.3f}", ha='center', va='bottom', fontsize=10)

    plt.xlabel("$k$ (Number of Samples)", fontsize=12)
    plt.ylabel("Normalized Area Efficiency", fontsize=12)
    plt.title("Effect of Sampling on Area Optimization", fontsize=13)
    plt.ylim(0.9, 1.02)
    plt.grid(True, linestyle='--', alpha=0.6)
    plt.xticks(k_values)
    plt.legend()
    plt.tight_layout()

    plt.savefig("area_efficiency_plot.png", dpi=300)
    plt.show()


def collect_and_augment_json(input_json_path, benchmark_root, liberty, tool, output_dir):
    with open(input_json_path, 'r') as f:
        full_data = json.load(f)

    augmented_data = {}
    os.makedirs(output_dir, exist_ok=True)

    for problem_name, entry in full_data.items():
        level = entry.get("level")
        if not level:
            print(f"Missing difficulty level in {problem_name}, skipping.")
            continue

        problem_dir = os.path.join(benchmark_root, level, problem_name)
        unopt_path = os.path.join(problem_dir, "unopt.v")
        opt_area_path = os.path.join(problem_dir, "opt_area.v")
        opt_delay_path = os.path.join(problem_dir, "opt_delay.v")
        opt_power_path = os.path.join(problem_dir, "opt_power.v")
        testbench_path = os.path.join(problem_dir, "testbench.v") 

        if not (os.path.exists(unopt_path) and os.path.exists(opt_area_path) and os.path.exists(opt_delay_path) and os.path.exists(opt_power_path)):
            print(f"Missing Verilog files for {problem_name}, skipping.")
            continue

        print(f"Processing problem: {problem_name}")
        
        problem_synth_metrics = {}

        # 1. Get metrics for unoptimized design first
        # Now call compute_efficiency_score_normalized for each optimized design
        design_types = {
            "opt_area": opt_area_path,
            "opt_delay": opt_delay_path,
            "opt_power": opt_power_path
        }

        for design_type, gold_path in design_types.items():
            try:
                # The 'pred' for compute_efficiency_score_normalized is always the unoptimized design
                # The 'gold' is the specific optimized design (opt_area, opt_delay, or opt_power)
                gold_metrics, unopt_metrics_only, _ = compute_efficiency_score_normalized(
                    pred=unopt_path, # This is the 'pred' in compute_efficiency_score_normalized
                    gold=gold_path, # This is the 'gold' in compute_efficiency_score_normalized
                    testbench=testbench_path, 
                    unopt=unopt_path, # This is the 'unopt' in compute_efficiency_score_normalized (for functional gold)
                    liberty=liberty,
                    tool=tool
                )
                # print("------------------------------------gold_metrics------------------------------------")
                # print(gold_metrics)
                # Store the metrics from the 'gold' design in the augmented data
                problem_synth_metrics[design_type] = {
                    "area": gold_metrics.get('area'),
                    "delay": gold_metrics.get('delay'),
                    "power": gold_metrics.get('power') # Store as 'power'
                }

            except Exception as e:
                print(f"Error synthesizing {design_type} for {problem_name}: {e}")
                # If synthesis fails for one optimized type, we might still proceed with others
                # but for robustness, you might want to skip the entire problem or mark as invalid
                problem_synth_metrics[design_type] = {"area": -1, "delay": -1, "power": -1} # Mark as invalid

        problem_synth_metrics["unopt"] = {
            "area": unopt_metrics_only.get('area'),
            "delay": unopt_metrics_only.get('delay'),
            "power": unopt_metrics_only.get('power') # Store as 'power'
        }
        print("------------------------------------metrics------------------------------------")
        print(problem_synth_metrics)
        # Validate collected metrics before adding to augmented_data
        all_metrics_valid = True
        for design_key, metrics_dict in problem_synth_metrics.items():
            # print("------------------------------------unopt metrics------------------------------------")
            # print(problem_synth_metrics["unopt"])
            # print("-------------------------------------opt metrics-------------------------------------")
            # print(metrics_dict)
            if not (is_valid_metric(metrics_dict.get("area")) and
                    is_valid_metric(metrics_dict.get("delay")) and
                    is_valid_metric(metrics_dict.get("power"))):
                print(f"Skipping {problem_name} due to invalid metrics in {design_key}.")
                all_metrics_valid = False
                break
        
        if all_metrics_valid:
            entry["synth_metrics"] = problem_synth_metrics
            augmented_data[problem_name] = entry
        
        # break #to test 1 problem

    out_json_path = os.path.join(output_dir, "problems_augmented_benchmark.json")
    with open(out_json_path, "w") as f:
        json.dump(augmented_data, f, indent=4)
    print(f"Saved augmented JSON to {out_json_path}")
    return augmented_data


def plot_bar_by_difficulty(data, output_dir):
    os.makedirs(output_dir, exist_ok=True)

    for metric in ["area", "delay", "power"]:
        # Group values by difficulty
        grouped = {"easy": [], "medium": [], "hard": []}
        labels = {"easy": [], "medium": [], "hard": []}

        for problem, entry in data.items():
            level = entry.get("level")
            synth = entry.get("synth_metrics", {})
            if not synth or level not in grouped:
                continue

            try:
                unopt_val = synth["unopt"][metric]
                opt_val = synth[f"opt_{metric}"][metric]
                if unopt_val > 0 and opt_val > 0:
                    grouped[level].append((unopt_val, opt_val))
                    labels[level].append(problem.replace("RTLRewriter_", ""))
            except KeyError:
                continue

        for level, values in grouped.items():
            if not values:
                continue

            unopt_vals, opt_vals = zip(*values)
            x = np.arange(len(unopt_vals))

            bar_width = 0.35
            fig, ax = plt.subplots(figsize=(max(10, len(x) * 0.4), 5))

            ax.bar(x - bar_width / 2, unopt_vals, width=bar_width, label="Unoptimized", color="#c6dbef")
            ax.bar(x + bar_width / 2, opt_vals, width=bar_width, label="Optimized", color="#9ecae1")

            ax.set_title(f"{metric.capitalize()} Comparison - {level.capitalize()} Problems")
            ax.set_ylabel({
                "area": "Area (µm²)",
                "delay": "Delay (ns)",
                "power": "Power (W)"
            }[metric])
            ax.set_xticks(x)
            ax.set_xticklabels(labels[level], rotation=90)
            ax.legend()
            ax.grid(axis="y", linestyle="--", alpha=0.5)
            plt.tight_layout()

            plot_path = os.path.join(output_dir, f"{metric}_bar_{level}.png")
            plt.savefig(plot_path)
            plt.close()
            print(f"[PLOT] Saved {plot_path}")

def plot_bar_all(data, output_dir):
    os.makedirs(output_dir, exist_ok=True)

    unit_labels = {
        "area": "Area (µm²)",
        "delay": "Delay (ns)",
        "power": "Power (W)"
    }

    for metric in ["area", "delay", "power"]:
        values = []
        labels = []

        for problem, entry in data.items():
            synth = entry.get("synth_metrics", {})
            if not synth:
                continue

            try:
                unopt_val = synth["unopt"][metric]
                opt_val = synth[f"opt_{metric}"][metric]
                if unopt_val > 0 and opt_val > 0:
                    values.append((unopt_val, opt_val))
                    labels.append(problem.replace("RTLRewriter_", ""))
            except KeyError:
                continue

        if not values:
            continue

        unopt_vals, opt_vals = zip(*values)
        x = np.arange(len(unopt_vals))
        bar_width = 0.35

        fig, ax = plt.subplots(figsize=(max(10, len(x) * 0.4), 5))
        ax.bar(x - bar_width / 2, unopt_vals, width=bar_width, label="Unoptimized", color="#c6dbef")
        ax.bar(x + bar_width / 2, opt_vals, width=bar_width, label="Optimized", color="#9ecae1")

        ax.set_title(f"{metric.capitalize()} Comparison (All Problems)", fontsize=16)
        ax.set_ylabel(unit_labels[metric], fontsize=14)
        ax.set_xticks(x)
        ax.set_xticklabels(labels, rotation=90, fontsize=10)
        ax.legend()
        ax.grid(axis="y", linestyle="--", alpha=0.5)
        plt.xticks(fontsize=10)
        plt.yticks(fontsize=12)
        plt.tight_layout()

        plot_path = os.path.join(output_dir, f"{metric}_bar_all.png")
        plt.savefig(plot_path)
        plt.close()
        print(f"[PLOT] Saved {plot_path}")

def filter_non_outliers(values):
    q1 = np.percentile(values, 25)
    q3 = np.percentile(values, 75)
    iqr = q3 - q1
    lower = q1 - 1.5 * iqr
    upper = q3 + 1.5 * iqr
    return [v for v in values if lower <= v <= upper]

def generate_boxplots(data, output_dir):
    unopt = {"area": [], "delay": [], "power": []}
    opt = {"area": [], "delay": [], "power": []}

    unit_labels = {
        "area": "Area (µm²)",
        "delay": "Delay (ns)",
        "power": "Power (W)"
    }

    for entry in data.values():
        metrics = entry.get("synth_metrics", {})
        if not metrics:
            continue

        try:
            u = metrics["unopt"]
            oa = metrics["opt_area"]
            od = metrics["opt_delay"]
            op = metrics["opt_power"]

            if is_valid_metric(u["area"]) and is_valid_metric(oa["area"]):
                unopt["area"].append(u["area"])
                opt["area"].append(oa["area"])

            if is_valid_metric(u["delay"]) and is_valid_metric(od["delay"]):
                unopt["delay"].append(u["delay"])
                opt["delay"].append(od["delay"])

            if is_valid_metric(u["power"]) and is_valid_metric(op["power"]):
                unopt["power"].append(u["power"])
                opt["power"].append(op["power"])
        except KeyError:
            continue

    box_colors = [(0.573, 0.706, 0.949, 0.4),  # Light blue for unopt
                    (0.604, 0.804, 0.573, 0.4)]  # Light green for opt

    for metric in ["area", "delay", "power"]:
        plt.figure(figsize=(5, 2)) # for horizontal
        # plt.figure(figsize=(3, 5))
        # plt.boxplot([unopt[metric], opt[metric]], tick_labels=["Unoptimized", "Optimized"], showfliers=False, vert=False)
        box = plt.boxplot([unopt[metric], opt[metric]],
                  tick_labels=["Unopt", "Opt"],
                  showfliers=False,
                  vert=False,
                  widths=0.65,
                  patch_artist=True)
        
        for patch, color in zip(box['boxes'], box_colors):
            patch.set_facecolor(color)
        # box['boxes'].set_edgecolor('k') # or try 'black'
        # box['boxes'].set_facecolor('blue')

        # Overlay individual data points (jittered for clarity)
        for i, dataset in enumerate([unopt[metric], opt[metric]], start=1):
            # y = np.random.normal(i, 0.08, size=len(dataset))  # jitter around y=i
            # plt.scatter(dataset, y, alpha=0.6, s=20, color='black', edgecolors='white')
            filtered = filter_non_outliers(dataset)
            y = np.random.normal(i, 0.05, size=len(filtered))  # jitter
            plt.scatter(filtered, y, alpha=0.6, s=20, color='black', edgecolor='black')
            # x = np.random.normal(i, 0.05, size=len(filtered))  # jitter along x
            # plt.scatter(x, filtered, alpha=0.6, s=20, color='black', edgecolor='black')
            

        # plt.title(f"{metric.capitalize()} Comparison", fontsize=16)
        plt.xlabel(unit_labels[metric], fontsize=14)
        plt.grid(True, linestyle="--", alpha=0.5)
        plt.xticks(fontsize=12)
        plt.yticks(fontsize=12)
        plt.tight_layout(pad=0.05)
        plot_path = os.path.join(output_dir, f"{metric}_boxplot.png")
        plt.savefig(plot_path)
        plt.close()
        print(f"[PLOT] Saved {metric}_boxplot.png")

def calculate_average_improvements(data):
    """
    Computes the average percent improvement from unoptimized to optimized for each metric.
    Returns a dictionary: {metric: avg_improvement_percent}
    """
    metrics = ["area", "delay", "power"]
    improvements = {metric: [] for metric in metrics}

    for key, entry in data.items():
        synth = entry.get("synth_metrics", {})
        if not synth:
            continue

        for metric in metrics:
            try:
                unopt_val = synth["unopt"][metric]
                opt_val = synth[f"opt_{metric}"][metric]

                if unopt_val > 0 and opt_val > 0:
                    if unopt_val >= opt_val:
                        improvement = (unopt_val - opt_val) / unopt_val * 100
                        improvements[metric].append(improvement)
                    else:
                        # print("PROBLEM IN OPTIMIZATION")
                        print(key + ": problem in the " + metric + " optimization", ",opt is: ", opt_val, "unopt is: ", unopt_val)
            except (KeyError, TypeError):
                continue

    avg_improvements = {
        metric: round(sum(vals) / len(vals), 2) if vals else None
        for metric, vals in improvements.items()
    }
    
    for metric, improvement in avg_improvements.items():
        if improvement is not None:
            print(f"{metric.capitalize()}: {improvement:.2f}% improvement on average")
        else:
            print(f"{metric.capitalize()}: Not enough valid data")

    return avg_improvements


if __name__ == "__main__":
    parser = argparse.ArgumentParser() 
    parser.add_argument('--json', type=str, default="./core/data/problems_yosys_sky130.json", help="Path to original benchmark JSON file")
    parser.add_argument('--liberty', type=str, default="/oscar/data/sreda/mabdelat/.volare/volare/sky130/versions/bdc9412b3e468c102d01b7cf6337be06ec6e9c9a/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib" , help="Path to liberty file")
    parser.add_argument('--outdir', type=str, default="./plots", help="Directory to store plots and results")

    args = parser.parse_args()
    os.makedirs(args.outdir, exist_ok=True)

    augmented_json_path = args.json
    with open(augmented_json_path, 'r') as f:
        data = json.load(f)

    calculate_average_improvements(data)
    generate_boxplots(data, args.outdir)
    # plot_bar_all(data, args.outdir)

