# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
"""Runs different synthesis strategies on the optimized problems
"""
import os 
import sys
import shutil
import json
import tqdm
import argparse
import tempfile
import numpy as np
import matplotlib.pyplot as plt
from scipy.interpolate import make_interp_spline

from core.utils import get_logger
from core.synth.strategy import run_synth
from core.eval.dataset import read_json_file


def plot_area_delay(
    data_series,
    labels,
    save_path,
    area_unit="",
    delay_unit="",
    plot_title="Area vs. Delay",
    x_label="Delay",
    y_label="Area"
):
    
    plt.figure()

    for (areas, delays), label in zip(data_series, labels):
        points = sorted(zip(delays, areas), key=lambda x: x[0])
        sorted_delays, sorted_areas = zip(*points)
        
        plt.plot(sorted_delays, sorted_areas, marker='o', label=label)

    if delay_unit:
        plt.xlabel(f"{x_label} ({delay_unit})")
    else:
        plt.xlabel(x_label)

    if area_unit:
        plt.ylabel(f"{y_label} ({area_unit})")
    else:
        plt.ylabel(y_label)

    plt.title(plot_title)
    plt.grid(True)
    plt.legend()
    plt.tight_layout()
    plt.savefig(save_path)
    plt.close()


def remove_duplicates(x_vals, y_vals):
    from collections import defaultdict
    x_to_y = defaultdict(list)
    for x, y in zip(x_vals, y_vals):
        x_to_y[x].append(y)
    x_unique = []
    y_unique = []
    for x in sorted(x_to_y.keys()):
        x_unique.append(x)
        y_unique.append(sum(x_to_y[x]) / len(x_to_y[x]))
    return np.array(x_unique), np.array(y_unique)


def fit_and_plot_curve(x, y, label, color):
    import numpy as np

    x = np.array(x)
    y = np.array(y)

    mask = np.isfinite(x) & np.isfinite(y)
    x = x[mask]
    y = y[mask]

    if len(np.unique(x)) < 3:
        print(f"Skipping {label} curve: not enough unique x values to fit a parabola.")
        plt.scatter(x, y, color=color, label=f'{label} (points only)')
        return

    try:
        coeffs = np.polyfit(x, y, deg=2)
        poly = np.poly1d(coeffs)
        x_smooth = np.linspace(min(x), max(x), 200)
        y_smooth = poly(x_smooth)
        plt.plot(x_smooth, y_smooth, label=label, color=color)
        plt.scatter(x, y, color=color)
    except np.linalg.LinAlgError as e:
        print(f"Could not fit curve for {label}: {e}")
        plt.scatter(x, y, color=color, label=f'{label} (points only)')


def plot_area_delay_smooth(
    data_series,
    labels,
    colors,
    save_path,
    fit_and_plot_func,
    area_unit="",
    delay_unit="",
    plot_title="Area vs. Delay (Smooth Pareto-like Curve)",
    x_label="Delay",
    y_label="Area",
    *,
    transparent=False,
    background_color="FFFFFF",
    label_font_size=16,
    tick_font_size=14,
    legend_font_size=14,
):
    # Pick figure / axes background
    if transparent:
        fig_face = ax_face = "none"
    else:
        color = (
            background_color if background_color.startswith("#")
            else f"#{background_color}"
        )
        fig_face = ax_face = color

    # --- fixed canvas size (width, height) in inches ---
    fig_width, fig_height = 6, 4   # ↓ shorter than default
    fig, ax = plt.subplots(figsize=(fig_width, fig_height), facecolor=fig_face)
    ax.set_facecolor(ax_face)
    # ---------------------------------------------------

    # Plot each series
    for (areas, delays), label, color in zip(data_series, labels, colors):
        pts = sorted(zip(delays, areas), key=lambda x: x[0])
        sorted_delays, sorted_areas = zip(*pts)
        fit_and_plot_func(sorted_delays, sorted_areas, label=label, color=color)

    # Labels, title, ticks
    ax.set_xlabel(
        f"{x_label} ({delay_unit})" if delay_unit else x_label,
        fontsize=label_font_size,
    )
    ax.set_ylabel(
        f"{y_label} ({area_unit})" if area_unit else y_label,
        fontsize=label_font_size,
    )
    ax.set_title(plot_title, fontsize=label_font_size + 2)
    ax.tick_params(axis="both", labelsize=tick_font_size)

    # Legend
    legend = ax.legend(fontsize=legend_font_size)
    if legend:
        legend.get_frame().set_facecolor(ax_face)

    ax.grid(True)
    fig.tight_layout()

    fig.savefig(save_path, transparent=transparent)
    plt.close(fig)



def run_strategies(design, strategies, output_dir, liberty, target_clock_period):
    area_values = []
    delay_values = []
    power_values = []
    
    for strategy in strategies: 
        strategy_out_dir = os.path.join(output_dir, strategy.replace(" ", "_"))
        os.makedirs(strategy_out_dir, exist_ok=True)

        if "DELAY" in strategy:
            target_clock_period = 1
        else:
            target_clock_period = 20 

        metrics = run_synth(
            design=design, 
            liberty=liberty, 
            target_clock_period=target_clock_period, 
            output_dir=strategy_out_dir,
            strategy=strategy
        )

        area = metrics.get("area", None)
        delay = metrics.get("delay", None)
        power = metrics.get("total_power", None)

        if power is None:
            power = metrics.get("static_power", None)

        if area is not None and delay is not None:
            area_values.append(area)
            delay_values.append(delay)
        
        if power is not None: 
            power_values.append(power)

    return area_values, delay_values, power_values




def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--liberty', type=str, help="Liberty file to use for synthesis", default="sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib")
    parser.add_argument('--target_clock_period', type=int, help="Target clock period in ns", default=20)
    parser.add_argument('--output_dir', type=str, help="Path to output data dir", default="./output")
    parser.add_argument('--json', type=str, required=False, help="Path to problems JSON file", default="./core/eval/evaluation_set/problemstb0.2.json")
    parser.add_argument('--problem', type=str, required=False, help="Path to problem directory", default="./core/benchmarks/easy/basic_alu")

    args = parser.parse_args()

    json_file = args.json
    problem = args.problem
    liberty = args.liberty
    output_dir = args.output_dir 
    target_clock_period = args.target_clock_period

    pdk_root = os.getenv("PDK_ROOT")
    liberty = os.path.join(pdk_root, liberty)

    logger = get_logger('yosys.log')

    if os.path.exists(output_dir):
        shutil.rmtree(output_dir)

    os.makedirs(output_dir, exist_ok=True)

    output_path = os.path.join(output_dir, "strategies.jsonl")

    data = read_json_file(json_file)
    strategies = ["AREA 0", "AREA 1", "AREA 2", "AREA 3",
    "DELAY 0", "DELAY 1", "DELAY 2", "DELAY 3"]

    tmp_dir = tempfile.mkdtemp()

    for problem in tqdm.tqdm(data.keys()): 
        instance = data[problem]

        opt_area_file_path = os.path.join(tmp_dir, f"{problem}_opt_area.v")
        with open(opt_area_file_path, "w") as file:
            file.write(instance["opt_area"])

        opt_delay_file_path = os.path.join(tmp_dir, f"{problem}_opt_delay.v")
        with open(opt_delay_file_path, "w") as file:
            file.write(instance["opt_delay"])

        opt_power_file_path = os.path.join(tmp_dir, f"{problem}_opt_power.v")
        with open(opt_power_file_path, "w") as file:
            file.write(instance["opt_power"])


        unopt_file_path = os.path.join(tmp_dir, f"{problem}_unopt.v")
        with open(unopt_file_path, "w") as file:
            file.write(instance["unopt"])

        # opt_area_values, opt_delay_values, opt_power_values = run_strategies(
        #     design=opt_file_path,
        #     strategies=strategies,
        #     output_dir=output_dir,
        #     liberty=liberty,
        #     target_clock_period=target_clock_period
        # )

        opt_4area_area_values, opt_4area_delay_values, opt_4area_power_values = run_strategies(
            design=opt_area_file_path,
            strategies=strategies,
            output_dir=output_dir,
            liberty=liberty,
            target_clock_period=target_clock_period
        )

        opt_4delay_area_values, opt_4delay_delay_values, opt_4delay_power_values = run_strategies(
            design=opt_delay_file_path,
            strategies=strategies,
            output_dir=output_dir,
            liberty=liberty,
            target_clock_period=target_clock_period
        )
        
        opt_4power_area_values, opt_4power_delay_values, opt_4power_power_values = run_strategies(
            design=opt_power_file_path,
            strategies=strategies,
            output_dir=output_dir,
            liberty=liberty,
            target_clock_period=target_clock_period
        )

        data_series = [
            (opt_4area_area_values, opt_4area_delay_values),
            (opt_4delay_area_values, opt_4delay_delay_values),
        ]

        plot_path = os.path.join(output_dir, f"{problem}_opt4area_opt4delay_area_vs_delay.png")
        plot_area_delay_smooth(
            data_series,
            labels=["Opt-Area", "Opt-Delay"],
            colors=['blue', 'orange'],
            fit_and_plot_func=fit_and_plot_curve,  
            save_path=plot_path,
            area_unit="µm^2",     
            delay_unit="ns",      
            plot_title="",
            x_label="Delay",
            y_label="Area"
        )

        entry = instance  
        entry["opt_area_pareto_front"] = {
            "area": opt_4area_area_values,
            "delay": opt_4area_delay_values,
            "power": opt_4area_power_values,
        }

        entry["opt_delay_pareto_front"] = {
            "area": opt_4delay_area_values,
            "delay": opt_4delay_delay_values,
            "power": opt_4delay_power_values,
        }

        entry["opt_power_pareto_front"] = {
            "area": opt_4power_area_values,
            "delay": opt_4power_delay_values,
            "power": opt_4power_power_values,
        }

        with open(output_path, "a") as outfile:
            outfile.write(json.dumps({problem: entry}) + "\n")



if __name__ == '__main__':
    main()