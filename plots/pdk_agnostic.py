#!/usr/bin/env python3
"""
IEEE one-column friendly 3-panel CDF plot (Area/Delay/Power) of ratio=opt/unopt.

Updates (less crowded):
- X-axis label only on the first (Area) panel.
- Only the left panel keeps the Y-axis label ("CDF").
- Legend placed ABOVE the entire figure (single shared legend).
- Shorter legend labels.
- Slightly taller figure + a bit more spacing.
- Prints "% <= 1.0" to console.

Outputs:
  - dac_cdf_opt_over_unopt_1col_clean.pdf
  - dac_cdf_opt_over_unopt_1col_clean.png
"""

import numpy as np
import matplotlib.pyplot as plt
from datasets import load_dataset



FLOWS = {
    # shorter labels (less crowd)
    "Yosys+Sky130": "yosys-sky130",
    "Yosys+TSMC65": "yosys-tsmc65",
    "Genus+Sky130": "genus-sky130",
    "Genus+TSMC65": "genus-tsmc65",
}

OPT_VARIANT = {"area": "opt_area", "delay": "opt_delay", "power": "opt_power"}

XLIMS = {
    "area":  (0.4, 1.35),
    "delay": (0.4, 2.0),
    "power": (0.4, 2.5),
}


def leq_one_line(metric):
    """
    Returns a compact string like:
      '≤1.0: 97.9/81.7/82.8/88.2%'
    in FLOWS iteration order.
    """
    parts = []
    for _, config_name in FLOWS.items():
        ratios = load_ratios(config_name, metric)
        p = frac_leq_one(ratios)  # fraction <= 1.0
        if np.isfinite(p):
            parts.append(f"{100*p:.1f}")
        else:
            parts.append("NA")
    return "≤1.0: " + "/".join(parts) + "%"


def add_small_box(ax, text, *, loc="upper left"):
    """
    Small unobtrusive annotation box inside an axes.
    """
    anchors = {
        "upper left":  (0.03, 0.97, "left",  "top"),
        "upper right": (0.97, 0.97, "right", "top"),
        "lower left":  (0.03, 0.05, "left",  "bottom"),
        "lower right": (0.97, 0.05, "right", "bottom"),
    }
    x, y, ha, va = anchors[loc]
    ax.text(
        x, y, text,
        transform=ax.transAxes,
        ha=ha, va=va,
        fontsize=5,
        bbox=dict(boxstyle="round,pad=0.18", facecolor="white", edgecolor="none", alpha=0.85),
    )

def _safe_ratio(opt, unopt):
    if opt is None or unopt is None:
        return np.nan
    opt = float(opt)
    unopt = float(unopt)
    if unopt <= 0:
        return np.nan
    return opt / unopt


def is_rtllm_problem(ex):
    return "rtllm" in str(ex.get("problem_id", "")).lower()


def load_ratios(config_name, metric):
    opt_key = OPT_VARIANT[metric]
    ds = load_dataset("scale-lab/Pluto", name=config_name, split="eval")

    ratios = []
    for ex in ds:
        if is_rtllm_problem(ex):
            continue

        sm = ex.get("synth_metrics", None)
        if not isinstance(sm, dict):
            continue
        if "unopt" not in sm or opt_key not in sm:
            continue

        u = sm["unopt"].get(metric, None)
        o = sm[opt_key].get(metric, None)

        r = _safe_ratio(o, u)
        if np.isfinite(r):
            ratios.append(r)

    return np.asarray(ratios, dtype=float)


def cdf_xy(values):
    v = np.asarray(values, dtype=float)
    v = v[np.isfinite(v)]
    if v.size == 0:
        return np.array([]), np.array([])
    x = np.sort(v)
    y = np.arange(1, x.size + 1) / x.size
    return x, y


def frac_leq_one(values):
    v = np.asarray(values, dtype=float)
    v = v[np.isfinite(v)]
    if v.size == 0:
        return np.nan
    return float(np.mean(v <= 1.0))


def style_for_ieee_onecol():
    plt.rcParams.update({
        "font.size": 6,
        "axes.titlesize": 6,
        "axes.labelsize": 6,
        "xtick.labelsize": 5,
        "ytick.labelsize": 5,
        "legend.fontsize": 6,
        "lines.linewidth": 1.8,   # slightly thinner
        "axes.linewidth": 0.8,
    })


def plot_panel(
    ax, metric, title, xlabel, subfig_label,
    *,
    show_xlabel: bool,
    show_ylabel: bool,
):
    for flow_name, config_name in FLOWS.items():
        ratios = load_ratios(config_name, metric)
        x, y = cdf_xy(ratios)
        if x.size == 0:
            continue
        ax.plot(x, y, label=flow_name)

    ax.axvline(1.0, linestyle="--", linewidth=1.1)
    ax.set_title(f"{subfig_label} {title}", pad=2)

    if show_xlabel:
        ax.set_xlabel(xlabel)
    else:
        ax.set_xlabel("")  # remove label
    if show_ylabel:
        ax.set_ylabel("Cumulative Distribution Function")
    else:
        ax.set_ylabel("")
        ax.tick_params(labelleft=False)  # hide y tick labels on middle/right

    ax.grid(True, alpha=0.20)

    if metric in XLIMS:
        ax.set_xlim(*XLIMS[metric])
    ax.set_ylim(0.0, 1.0)

    # small '1.0' marker on the reference line
    ax.text(
        1.0, 0.03, "1.0",
        rotation=90,
        va="bottom", ha="right",
        transform=ax.get_xaxis_transform(),
        fontsize=8,
        alpha=0.85
    )

    add_small_box(ax, leq_one_line(metric), loc="upper left")

def main():
    style_for_ieee_onecol()

    # Slightly taller + more horizontal breathing room
    fig, axes = plt.subplots(1, 3, figsize=(4, 2.2))

    plot_panel(
        axes[0], "area", "", "opt_area / unopt", "",
        show_xlabel=True, show_ylabel=True
    )
    plot_panel(
        axes[1], "delay", "", "opt_delay / unopt", "",
        show_xlabel=True, show_ylabel=False
    )
    plot_panel(
        axes[2], "power", "", "opt_power / unopt", "",
        show_xlabel=True, show_ylabel=False
    )

    # Shared legend ABOVE figure
    handles, labels = axes[1].get_legend_handles_labels()
    fig.legend(
        handles, labels,
        loc="upper center",
        ncol=4,                 # 2 columns keeps it compact at 1-col width
        frameon=False,
        handlelength=1.6,
        columnspacing=1.2,
        bbox_to_anchor=(0.5, 0.92)
    )

    # Reserve top margin for legend
    fig.subplots_adjust(
        top=0.82,
        left=0.10,
        right=0.995,
        bottom=0.18,
        wspace=0.08
    )

    plt.savefig("dac_cdf_opt_over_unopt_1col_clean.pdf", bbox_inches="tight", pad_inches=0.01)
    plt.savefig("dac_cdf_opt_over_unopt_1col_clean.png", dpi=300, bbox_inches="tight", pad_inches=0.01)
    plt.close()

    print("Saved:")
    print("  - dac_cdf_opt_over_unopt_1col_clean.pdf")
    print("  - dac_cdf_opt_over_unopt_1col_clean.png")
    print()

    for metric in ["area", "delay", "power"]:
        print(f"[{metric}] % (opt/unopt) <= 1.0")
        for flow_name, config_name in FLOWS.items():
            ratios = load_ratios(config_name, metric)
            p = frac_leq_one(ratios)
            if np.isfinite(p):
                print(f"  {flow_name:12s}: {100*p:5.1f}%")
        print()


if __name__ == "__main__":
    main()