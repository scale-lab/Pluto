# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
"""Efficiency Score ablation: 
    Run synthesis with Different tools and different liberty files. 
    Empircally prove that it is synthesis tool agnostic and technology agnostic ?
"""
import os 
import tqdm
import argparse 
import json
import numpy as np

from core.eval.metrics import compute_efficiency_score, compute_efficiency_score_normalized
import matplotlib.pyplot as plt
import matplotlib.ticker as mticker


def plot_tool_tech_efficiency(yosys_sky130_path="core/eval/evaluation_set/problems_yosys_sky130.json",
                            yosys_tsmc65_path="core/eval/evaluation_set/problems_yosys_tsmc65.json",
                            genus_sky130_path="core/eval/evaluation_set/problems_genus_sky130.json",
                            genus_tsmc65_path="core/eval/evaluation_set/problems_genus_tsmc65.json",
                            output_path="ablation_tool_tech_agnostic_6_plots.png"):
    """
    Generates 6 bar plots (area, delay, power for Genus and Yosys),
    averaged by difficulty (easy, medium, hard), using augmented JSON files.
    """

    # Helper to load and aggregate
    def load_data(file_path, tool_name, tech_name):
        with open(file_path, "r") as f:
            problems = json.load(f)

        difficulties = {"easy": [], "medium": [], "hard": []}
        metrics = ["area", "delay", "power"]

        # Collect normalized efficiency = unopt / opt (higher is better)
        for problem, pdata in problems.items():
            diff = pdata["level"]
            if diff not in difficulties:
                continue

            unopt = pdata["synth_metrics"]["unopt"]
            for metric in metrics:
                # Use the optimization targeted for that metric
                opt = pdata["synth_metrics"][f"opt_{metric}"]

                # Skip invalid or zero values
                if unopt[metric] <= 0 or opt[metric] <= 0 or unopt[metric] < opt[metric]:
                    continue

                eff = unopt[metric] / opt[metric]
                difficulties[diff].append((metric, eff))

        # Average per metric × difficulty
        results = {metric: {d: 0 for d in difficulties} for metric in metrics}
        for metric in metrics:
            for diff in difficulties:
                vals = [eff for m, eff in difficulties[diff] if m == metric]
                if vals:
                    results[metric][diff] = sum(vals) / len(vals)
        return {f"{tool_name} + {tech_name}": results}

    # Load all four files
    genus_sky130 = load_data(genus_sky130_path, "genus", "sky130")
    genus_tsmc65 = load_data(genus_tsmc65_path, "genus", "tsmc65")
    yosys_sky130 = load_data(yosys_sky130_path, "yosys", "sky130")
    yosys_tsmc65 = load_data(yosys_tsmc65_path, "yosys", "tsmc65")

    avg_scores_by_config_and_difficulty = {
        **genus_sky130, **genus_tsmc65, **yosys_sky130, **yosys_tsmc65
    }

    # Configurations for plotting
    configurations_to_plot = [
        "genus + sky130",
        "genus + tsmc65",
        "yosys + sky130",
        "yosys + tsmc65"
    ]

    # Color scheme
    config_colors = {
        "genus + sky130": '#4D85EA',
        "genus + tsmc65": '#92B4F2',
        "yosys + sky130": '#8DBA73',
        "yosys + tsmc65": '#C9E1C7'
    }

    difficulty_levels = ['easy', 'medium', 'hard']
    metrics = ['area', 'delay', 'power']
    tools_to_plot = ['genus', 'yosys']

    # Plotting vertically
    # plt.figure(figsize=(16, 18))
    # plot_num = 0

    # for i, metric in enumerate(metrics):
    #     for k, tool_name in enumerate(tools_to_plot):
    #         plot_num += 1
    #         plt.subplot(3, 2, plot_num)

    #         current_tool_configs = [
    #             cfg for cfg in configurations_to_plot if cfg.startswith(tool_name)
    #         ]
    #         num_configs = len(current_tool_configs)
    #         bar_width = 0.8 / num_configs
    #         ind = np.arange(len(difficulty_levels))

    #         for j, config_name in enumerate(current_tool_configs):
    #             y = [
    #                 avg_scores_by_config_and_difficulty[config_name][metric][d]
    #                 for d in difficulty_levels
    #             ]
    #             x_positions = ind + j * bar_width - (num_configs / 2 - 0.5) * bar_width
    #             plt.bar(x_positions, y, bar_width,
    #                     color=config_colors[config_name],
    #                     label=config_name)

    #         plt.xlabel('Difficulty Level', fontsize=22)
    #         plt.ylabel('Average Efficiency', fontsize=22)
    #         plt.title(f'{metric.capitalize()} Efficiency ({tool_name.capitalize()})', fontsize=24)
    #         plt.xticks(ind, difficulty_levels, fontsize=20)
    #         plt.yticks(fontsize=20)

    #         formatter = mticker.FormatStrFormatter('%.2f')
    #         plt.gca().yaxis.set_major_formatter(formatter)
    #         plt.grid(axis='y', linestyle='--', alpha=0.7)
    #         plt.legend(fontsize=22, loc='lower right')
    
    # Plotting horizontally 
    plt.figure(figsize=(24, 12))  # wider than tall now
    plot_num = 0

    
    for k, tool_name in enumerate(tools_to_plot):
        for i, metric in enumerate(metrics):
            plot_num += 1
            # Now 2 rows × 3 cols
            plt.subplot(2, 3, plot_num)

            current_tool_configs = [
                cfg for cfg in configurations_to_plot if cfg.startswith(tool_name)
            ]
            num_configs = len(current_tool_configs)
            bar_width = 0.8 / num_configs
            ind = np.arange(len(difficulty_levels))

            for j, config_name in enumerate(current_tool_configs):
                y = [
                    avg_scores_by_config_and_difficulty[config_name][metric][d]
                    for d in difficulty_levels
                ]
                x_positions = ind + j * bar_width - (num_configs / 2 - 0.5) * bar_width
                plt.bar(x_positions, y, bar_width,
                        color=config_colors[config_name],
                        label=config_name)

            plt.xlabel('Difficulty Level', fontsize=20)
            plt.ylabel('Average Efficiency', fontsize=20)
            # plt.title(f'{metric.capitalize()} Efficiency ({tool_name.capitalize()})', fontsize=22)
            plt.xticks(ind, difficulty_levels, fontsize=18)
            plt.yticks(fontsize=18)

            formatter = mticker.FormatStrFormatter('%.2f')
            plt.gca().yaxis.set_major_formatter(formatter)
            plt.grid(axis='y', linestyle='--', alpha=0.7)
            plt.legend(fontsize=18, loc='lower right')

    plt.tight_layout(pad=2.0)
    plt.savefig(output_path)
    print(f"Saved plots to {output_path}")


def plot_tool_tech_efficiency_separate(yosys_sky130_path="core/eval/evaluation_set/problems_yosys_sky130.json",
                                       yosys_tsmc65_path="core/eval/evaluation_set/problems_yosys_tsmc65.json",
                                       genus_sky130_path="core/eval/evaluation_set/problems_genus_sky130.json",
                                       genus_tsmc65_path="core/eval/evaluation_set/problems_genus_tsmc65.json",
                                       output_dir="plots"):
    """
    Generates 6 separate bar plots (area, delay, power × genus, yosys),
    averaged by difficulty (easy, medium, hard), using augmented JSON files.
    Each plot is saved separately with filename <metric>_<tool>.png
    """

    os.makedirs(output_dir, exist_ok=True)

    # Helper to load and aggregate
    def load_data(file_path, tool_name, tech_name):
        with open(file_path, "r") as f:
            problems = json.load(f)

        difficulties = {"easy": [], "medium": [], "hard": []}
        metrics = ["area", "delay", "power"]

        # Collect normalized efficiency = unopt / opt (higher is better)
        for _, pdata in problems.items():
            diff = pdata["level"]
            if diff not in difficulties:
                continue

            unopt = pdata["synth_metrics"]["unopt"]
            for metric in metrics:
                opt = pdata["synth_metrics"][f"opt_{metric}"]
                if None in (unopt.get(metric), opt.get(metric)):
                    continue
                if unopt[metric] <= 0 or opt[metric] <= 0:
                    continue
                eff = unopt[metric] / opt[metric]
                difficulties[diff].append((metric, eff))

        results = {metric: {d: 0 for d in difficulties} for metric in metrics}
        for metric in metrics:
            for diff in difficulties:
                vals = [eff for m, eff in difficulties[diff] if m == metric]
                if vals:
                    results[metric][diff] = sum(vals) / len(vals)
        return {f"{tool_name} + {tech_name}": results}

    # Load all four files
    genus_sky130 = load_data(genus_sky130_path, "genus", "sky130")
    genus_tsmc65 = load_data(genus_tsmc65_path, "genus", "tsmc65")
    yosys_sky130 = load_data(yosys_sky130_path, "yosys", "sky130")
    yosys_tsmc65 = load_data(yosys_tsmc65_path, "yosys", "tsmc65")

    avg_scores_by_config_and_difficulty = {
        **genus_sky130, **genus_tsmc65, **yosys_sky130, **yosys_tsmc65
    }

    # Configurations for plotting
    configurations_to_plot = [
        "genus + sky130",
        "genus + tsmc65",
        "yosys + sky130",
        "yosys + tsmc65"
    ]

    # Color scheme
    config_colors = {
        "genus + sky130": '#4D85EA',
        "genus + tsmc65": '#92B4F2',
        "yosys + sky130": '#8DBA73',
        "yosys + tsmc65": '#C9E1C7'
    }

    difficulty_levels = ['easy', 'medium', 'hard']
    metrics = ['area', 'delay', 'power']
    tools_to_plot = ['genus', 'yosys']

    # Generate and save each plot individually
    for tool_name in tools_to_plot:
        for metric in metrics:
            plt.figure(figsize=(7, 4))

            current_tool_configs = [
                cfg for cfg in configurations_to_plot if cfg.startswith(tool_name)
            ]
            num_configs = len(current_tool_configs)
            bar_width = 0.8 / num_configs
            ind = np.arange(len(difficulty_levels))

            for j, config_name in enumerate(current_tool_configs):
                y = [
                    avg_scores_by_config_and_difficulty[config_name][metric][d]
                    for d in difficulty_levels
                ]
                x_positions = ind + j * bar_width - (num_configs / 2 - 0.5) * bar_width
                plt.bar(x_positions, y, bar_width,
                        color=config_colors[config_name],
                        label=config_name)

            plt.xlabel('Difficulty Level', fontsize=22)
            plt.ylabel('Average Efficiency', fontsize=22)
            # plt.title(f'{metric.capitalize()} Efficiency ({tool_name.capitalize()})', fontsize=18)
            plt.xticks(ind, difficulty_levels, fontsize=20)
            plt.yticks(fontsize=20)

            formatter = mticker.FormatStrFormatter('%.2f')
            plt.gca().yaxis.set_major_formatter(formatter)
            plt.grid(axis='y', linestyle='--', alpha=0.7)
            plt.legend(fontsize=22, loc='lower right')

            filename = os.path.join(output_dir, f"{metric}_{tool_name}.png")
            plt.tight_layout()
            plt.savefig(filename)
            plt.close()
            print(f"Saved {filename}")



def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--liberty', type=str, help="Liberty Files", required=False)
    args = parser.parse_args()  

    benchmarks_easy = "core/benchmarks/easy"
    benchmarks_medium = "core/benchmarks/medium"
    benchmarks_hard = "core/benchmarks/hard"

    sky130_liberty = "/home/manar/.volare/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib"
    tsmc65_liberty = "core/tsmc65.lib"

    benchmark_folders = {
        "easy": benchmarks_easy,
        "medium": benchmarks_medium,
        "hard": benchmarks_hard
    }

    files = {key: [] for key in benchmark_folders.keys()}

    for difficulty, benchmark_folder in benchmark_folders.items():
        print(f"Processing folder: {benchmark_folder}")
        
        for subfolder in os.listdir(benchmark_folder):
            subfolder_path = os.path.join(benchmark_folder, subfolder)
            opt_file_path = os.path.join(subfolder_path, "opt.v")
            unopt_file_path = os.path.join(subfolder_path, "unopt.v")
            
            if os.path.exists(opt_file_path):
                files[difficulty].append((opt_file_path, unopt_file_path))

    # Dictionary to store scores by configuration and difficulty
    configurations = [
        # ("yosys + sky130", sky130_liberty, 'yosys'),
        # ("yosys + tsmc65", tsmc65_liberty, 'yosys'),
        ("genus + sky130", sky130_liberty, 'genus'),
        ("genus + tsmc65", tsmc65_liberty, 'genus')
    ]

    scores_by_config_and_difficulty = {
        config[0]: {difficulty: [] for difficulty in benchmark_folders.keys()}
        for config in configurations
    }

    for difficulty, file_pairs in tqdm.tqdm(files.items()):
        for opt, unopt in tqdm.tqdm(file_pairs):
            for config_name, liberty, tool in tqdm.tqdm(configurations):
                scores = compute_efficiency_score_normalized(
                    pred=unopt,
                    gold=opt,
                    testbench=None,
                    liberty=liberty,
                    tool=tool
                )
                
                print("Scores: ", scores)

                # if 0 in scores.values():
                #     continue 
                
                print("Scores: ", scores)

                scores_by_config_and_difficulty[config_name][difficulty].append(scores)


    # Calculate average scores for each configuration and difficulty level
    avg_scores_by_config_and_difficulty = {
        config: {difficulty: {} for difficulty in benchmark_folders.keys()}
        for config in scores_by_config_and_difficulty.keys()
    }

    for config, scores_by_difficulty in scores_by_config_and_difficulty.items():
        for difficulty, scores in scores_by_difficulty.items():
            for metric in ['area', 'delay', 'power', 'adp', 'pdp', 'adpp']:
                if len(scores) == 0:
                    continue

                avg_scores_by_config_and_difficulty[config][difficulty][metric] = (
                    sum(score[metric] for score in scores) / len(scores)
                )

    # Plotting the average scores
    metrics = ['area', 'delay', 'power', 'adp', 'pdp', 'adpp']
    colors = ['blue', 'green', 'red', 'purple', 'orange', 'brown']
    markers = ['o', 's', '^', 'd', 'x', '+']


    plt.figure(figsize=(18, 12))
    for i, metric in enumerate(metrics):
        plt.subplot(2, 3, i + 1)  # 2 rows, 3 columns of subplots
        x = list(benchmark_folders.keys())  # Difficulty levels: easy, medium, hard

        for j, config in enumerate(configurations):
            config_name = config[0]
            y = [avg_scores_by_config_and_difficulty[config_name][difficulty][metric] for difficulty in x]
            plt.plot(x, y, marker=markers[j % len(markers)], color=colors[j % len(colors)], label=config_name)
        
        plt.xlabel('Difficulty Level', fontsize=16)
        plt.ylabel(f'Average {metric.capitalize()}', fontsize=16)
        plt.title(f'Average {metric.capitalize()} Scores by Difficulty Level', fontsize=18)
        plt.xticks(fontsize=14)
        plt.yticks(fontsize=14)
        plt.grid(True)
        plt.legend(fontsize=14)

    plt.tight_layout()
    plt.savefig('ablation_average_by_config_genus_normalized.png')



if __name__ == '__main__':
    # main()
    plot_tool_tech_efficiency_separate()