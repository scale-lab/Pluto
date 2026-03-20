import matplotlib.pyplot as plt
from matplotlib.lines import Line2D

# ------------------------------------------------------------
# Data (eff@10 only) - updated from latest table
# ------------------------------------------------------------
data_p1 = {
    "GPT-3.5":            {"AD": 0.3840, "AP": 0.4287, "DP": 0.4114, "ADP": 0.4081},
    "GPT-4o-mini":        {"AD": 0.4819, "AP": 0.5079, "DP": 0.5383, "ADP": 0.4545},
    "Llama3.3-70B":       {"AD": 0.5186, "AP": 0.5770, "DP": 0.5376, "ADP": 0.5115},
    "Qwen2.5-Coder-7B":   {"AD": 0.4720, "AP": 0.4939, "DP": 0.4778, "ADP": 0.5175},
    "StarCoder2":         {"AD": 0.5717, "AP": 0.5036, "DP": 0.5010, "ADP": 0.5779},
    "DeepSeek-Coder-33B": {"AD": 0.6003, "AP": 0.5836, "DP": 0.5512, "ADP": 0.6078},
    "VeriThoughts-7B":    {"AD": 0.3944, "AP": 0.4075, "DP": 0.3626, "ADP": 0.3615},

    "DeepSeek-V3": {"AD": 0.6759, "AP": 0.7048, "DP": 0.7395, "ADP": 0.6884},
    "Mixtral":            {"AD": 0.3430, "AP": 0.4206, "DP": 0.2960, "ADP": 0.3550},
    "CodeLlama-70B":      {"AD": 0.5602, "AP": 0.5551, "DP": 0.5857, "ADP": 0.5338},
    "RTLCoder-DS-V1":     {"AD": 0.5475, "AP": 0.4770, "DP": 0.5004, "ADP": 0.4962},
}

data_p2 = {
    "GPT-3.5":            {"AD": 0.2526, "AP": 0.3063, "DP": 0.2997, "ADP": 0.2445},
    "GPT-4o-mini":        {"AD": 0.3410, "AP": 0.3521, "DP": 0.3344, "ADP": 0.3389},
    "DeepSeek-V3":        {"AD": 0.6225, "AP": 0.6775, "DP": 0.6844, "ADP": 0.6272},
    "Llama3.3-70B":       {"AD": 0.3899, "AP": 0.3946, "DP": 0.4527, "ADP": 0.4091},
    "Qwen2.5-Coder-7B":   {"AD": 0.2796, "AP": 0.2886, "DP": 0.2695, "ADP": 0.2796},
    "StarCoder2":         {"AD": 0.3476, "AP": 0.3486, "DP": 0.3919, "ADP": 0.3814},
    "DeepSeek-Coder-33B": {"AD": 0.2933, "AP": 0.3638, "DP": 0.3216, "ADP": 0.3104},
    "VeriThoughts-7B":    {"AD": 0.2858, "AP": 0.2807, "DP": 0.3332, "ADP": 0.2142},

    # --- NEW ---
    "Mixtral":            {"AD": 0.1146, "AP": 0.0965, "DP": 0.1276, "ADP": 0.1048},
    "CodeLlama-70B":      {"AD": 0.3686, "AP": 0.4265, "DP": 0.4509, "ADP": 0.4002},
    "RTLCoder-DS-V1":     {"AD": 0.2186, "AP": 0.2894, "DP": 0.3198, "ADP": 0.2977},
}

# ------------------------------------------------------------
# Model order: small -> large
# ------------------------------------------------------------
order_p1 = [
    "Mixtral",
    "Qwen2.5-Coder-7B",
    "VeriThoughts-7B",
    "GPT-3.5",
    "GPT-4o-mini",
    "RTLCoder-DS-V1",
    "StarCoder2",
    "DeepSeek-Coder-33B",
    "Llama3.3-70B",
    "CodeLlama-70B",
]

order_p2 = [
    "Mixtral",
    "Qwen2.5-Coder-7B",
    "VeriThoughts-7B",
    "GPT-3.5",
    "RTLCoder-DS-V1",
    "GPT-4o-mini",
    "StarCoder2",
    "DeepSeek-Coder-33B",
    "Llama3.3-70B",
    "CodeLlama-70B",
    "DeepSeek-V3",
]

# ------------------------------------------------------------
# Shorter labels for IEEE readability
# ------------------------------------------------------------
label_map = {
    "Qwen2.5-Coder-7B": "Qwen-7B",
    "VeriThoughts-7B": "VeriT-7B",
    "GPT-3.5": "GPT-3.5",
    "GPT-4o-mini": "GPT4o-mini",
    "StarCoder2": "StarCoder2",
    "DeepSeek-Coder-33B": "DeepSeek-Coder-33B",
    "Llama3.3-70B": "Llama3.3-70B",
    "DeepSeek-V3": "DeepSeek-V3",
}
label_map.update({
    "Mixtral": "Mixtral",
    "CodeLlama-70B": "CodeLlama-70B",
    "RTLCoder-DS-V1": "RTLCoder-DS-V1",
})

# ------------------------------------------------------------
# Metrics and styles
# ------------------------------------------------------------
metrics = ["AD", "AP", "DP", "ADP"]

metric_labels = {
    "AD": "Area-Delay",
    "AP": "Area-Power",
    "DP": "Delay-Power",
    "ADP": "Area-Delay-Power",
}

metric_colors = {
    "AD":  "#1f77b4",
    "AP":  "#ff7f0e",
    "DP":  "#2ca02c",
    "ADP": "#d62728",
}

metric_styles = {
    "AD":  {"marker": "o", "linewidth": 1.5, "markersize": 2.8},
    "AP":  {"marker": "s", "linewidth": 1.5, "markersize": 2.8},
    "DP":  {"marker": "^", "linewidth": 1.5, "markersize": 3.0},
    "ADP": {"marker": "D", "linewidth": 1.5, "markersize": 2.6},
}
# ------------------------------------------------------------
# IEEE-ish matplotlib setup
# ------------------------------------------------------------
plt.rcParams.update({
    "font.family": "serif",
    "font.size": 8,
    "axes.labelsize": 8,
    "axes.titlesize": 8,
    "legend.fontsize": 8,
    "xtick.labelsize": 8,
    "ytick.labelsize": 8,
    "axes.linewidth": 0.8,
    "pdf.fonttype": 42,
    "ps.fonttype": 42,
})

def plot_panel(ax, data, order, panel_title):
    x = list(range(len(order)))

    # Light vertical spread bars: min/max eff across objectives per model
    for i, model in enumerate(order):
        vals = [data.get(model, {}).get(m) for m in metrics if data.get(model, {}).get(m) is not None]
        if len(vals) >= 2:
            ax.vlines(
                i,
                min(vals),
                max(vals),
                color="gray",
                linewidth=1.0,
                alpha=0.30,
                zorder=1
            )

    # Plot metric lines
    for metric in metrics:
        y = [data.get(model, {}).get(metric, None) for model in order]

        # Emphasize DP in P2
        if panel_title == "P2: Spec-to-Opt-Verilog" and metric == "DP":
            lw = 2.8
            alpha = 1.0
            zorder = 4
        elif metric == "ADP":
            lw = metric_styles[metric]["linewidth"]
            alpha = 0.60
            zorder = 2
        else:
            lw = metric_styles[metric]["linewidth"]
            alpha = 0.85
            zorder = 3

        ax.plot(
            x, y,
            color=metric_colors[metric],
            marker=metric_styles[metric]["marker"],
            linewidth=lw,
            markersize=metric_styles[metric]["markersize"],
            markeredgewidth=0.8,
            alpha=alpha,
            zorder=zorder,
        )

    # Larger outlined circle for best objective per model
    for i, model in enumerate(order):
        available = {m: data.get(model, {}).get(m) for m in metrics if data.get(model, {}).get(m) is not None}
        if not available:
            continue

        best_metric = max(available, key=available.get)
        best_val = available[best_metric]

        ax.scatter(
            i, best_val,
            s=35 ,  # was 70
            facecolors="white",
            edgecolors=metric_colors[best_metric],
            linewidths=2.0,
            zorder=6
        )

    ax.set_xticks(x)
    ax.set_xticklabels([label_map[m] for m in order],
                   rotation=35,
                   ha="right",
                   rotation_mode="anchor")
    ax.set_ylabel(r"$\mathrm{eff}@10$")
    ax.set_title(panel_title, pad=2)
    ax.grid(True, axis="y", linestyle=":", linewidth=0.6, alpha=0.8)
    ax.set_axisbelow(True)

    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)

    if panel_title == "P1: Unopt-Verilog-to-Opt-Verilog":
        pass 
    elif panel_title == "P2: Spec-to-Opt-Verilog":
        pass 

def make_ieee_figure(
    save_path_pdf="eff10_by_metric_ieee_full.pdf",
    save_path_png="eff10_by_metric_ieee_full.png"
):
    fig, axes = plt.subplots(
        1, 2,
        figsize=(5, 2.4),   # <-- key change
        sharey=True
    )

    plot_panel(axes[0], data_p1, order_p1, "P1: Unopt-Verilog-to-Opt-Verilog")
    plot_panel(axes[1], data_p2, order_p2, "P2: Spec-to-Opt-Verilog")

    axes[1].set_ylabel("")
    axes[0].set_ylim(0.05, 0.78)

    legend_handles = [
        Line2D(
            [0], [0],
            color=metric_colors[m],
            marker=metric_styles[m]["marker"],
            linewidth=2.8 if (m == "DP") else metric_styles[m]["linewidth"],
            markersize=metric_styles[m]["markersize"],
            markeredgewidth=0.8,
            alpha=0.60 if m == "ADP" else 1.0,
            label=metric_labels[m]
        )
        for m in metrics
    ]

    legend_handles.append(
        Line2D(
            [0], [0],
            marker="o",
            color="black",
            markerfacecolor="white",
            markersize=5.8,
            linestyle="None",
            markeredgewidth=1.5,
            label="Best objective per model"
        )
    )

    fig.legend(
        handles=legend_handles,
        loc="upper center",
        ncol=3,                     # was 5 → too wide
        frameon=False,
        bbox_to_anchor=(0.5, 1.02),
        columnspacing=0.8,
        handletextpad=0.3,
    )

    fig.subplots_adjust(
        top=0.78,
        bottom=0.32,
        left=0.08,
        right=0.995,
        wspace=0.09
    )

    fig.savefig(save_path_pdf, bbox_inches="tight")
    fig.savefig(save_path_png, dpi=400, bbox_inches="tight")
    plt.show()

make_ieee_figure()