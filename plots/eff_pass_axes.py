import numpy as np
import matplotlib.pyplot as plt

def plot_pass_eff_onepanel(
    model_names,
    pass_k,
    eff_k,
    save_path,
    *,
    k_value=1,
    figsize=(8, 3.2),
    point_size=90,
    xlim=(0.05, 0.75),
    ylim=(0.05, 0.75),
):
    x = np.asarray(pass_k, dtype=float)
    y = np.asarray(eff_k, dtype=float)

    fig, ax = plt.subplots(figsize=figsize)

    # Shade region above diagonal
    xx = np.linspace(xlim[0], xlim[1], 300)
    ax.fill_between(xx, xx, ylim[1], color="#F3E7C8", alpha=0.35)
    ax.plot(xx, xx, color="#E6C36A", linewidth=2.0)

    # Scatter
    ax.scatter(
        x, y, s=point_size, color="#5B8CCB",
        edgecolors="black", linewidth=1.0, zorder=3
    )

    # Simple labels
    for name, xi, yi in zip(model_names, x, y):
        if xi > 0.55:
            dx, dy = 0.012, 0.004
        elif 0.45 < xi <= 0.55:
            dx, dy = 0.012, -0.008
        else:
            dx, dy = -0.015, 0.006

        ax.text(
            xi + dx,
            yi + dy,
            name,
            fontsize=7,
            weight="bold"
        )

    ax.set_xlim(*xlim)
    ax.set_ylim(*ylim)
    ax.set_xlabel(f"Functional Correctness (Pass@{k_value})", fontsize=15)
    ax.set_ylabel(f"Code Efficiency (Eff@{k_value})", fontsize=15)
    ax.tick_params(labelsize=13)
    ax.grid(True, alpha=0.4)

    plt.tight_layout()
    plt.savefig(save_path, dpi=300)
    plt.close()


def plot_pass_eff_gap(
    model_names,
    pass_k,
    eff_k,
    save_path,
    *,
    k_value=1,
    figsize=(7, 3.2),
):
    pass_k = np.asarray(pass_k, dtype=float)
    eff_k = np.asarray(eff_k, dtype=float)

    assert len(model_names) == len(pass_k) == len(eff_k), \
        "Length mismatch between model names and scores."

    sort_idx = np.argsort(pass_k)

    model_names = [model_names[i] for i in sort_idx]
    pass_k = pass_k[sort_idx]
    eff_k = eff_k[sort_idx]

    x = np.arange(len(model_names))

    fig, ax = plt.subplots(figsize=figsize)

    ax.plot(
        x, pass_k,
        marker="o",
        linewidth=2.0,
        label=f"Functional Correctness (Pass@{k_value})"
    )
    ax.plot(
        x, eff_k,
        marker="o",
        linewidth=2.0,
        label=f"Efficiency (Eff@{k_value})"
    )

    ax.fill_between(x, pass_k, eff_k, where=(pass_k >= eff_k), alpha=0.25)

    ax.set_xticks(x)
    ax.set_xticklabels(model_names, rotation=45, ha="right")
    ax.set_ylabel("Score", fontsize=13)
    ax.tick_params(labelsize=11)
    ax.grid(True, alpha=0.3)
    ax.legend(frameon=False)

    plt.tight_layout()
    plt.savefig(save_path, dpi=300)
    plt.close()


def plot_passk_effk_tradeoff(
    model_names,
    pass_k,
    eff_k,
    save_path,
    *,
    k_value=1,
    figsize=(7.8, 4.2),
    point_size=220,
    xlim=(0.05, 0.75),
    ylim=(0.05, 0.55),
    cluster_x_threshold=0.45,
    cluster_label_y_start=0.22,
    cluster_label_y_end=0.42,
    noncluster_dx=0.015,
    noncluster_dy=0.006,
):
    """
    Plot Pass@k vs Eff@k with:
      - white lower-right region
      - shaded upper-left region above y=x
      - dashed reference line
      - vertical dashed connectors for crowded right-side cluster
      - labels for all models
    """
    x = np.asarray(pass_k, dtype=float)
    y = np.asarray(eff_k, dtype=float)

    assert len(model_names) == len(x) == len(y), \
        "Length mismatch between model names and scores."

    fig, ax = plt.subplots(figsize=figsize)
    ax.set_facecolor("white")

    # Main diagonal + shaded upper-left region only
    xx = np.linspace(xlim[0], xlim[1], 400)
    ax.fill_between(
        xx, xx, ylim[1],
        color="#F3E7C8",
        alpha=0.45,
        zorder=0
    )
    ax.plot(xx, xx, color="#E6C36A", linewidth=2.2, zorder=1)

    # Secondary dashed reference line
    ref = 0.7 * xx + 0.07
    ax.plot(
        xx, ref,
        linestyle=(0, (3, 3)),
        color="gray",
        linewidth=1.5,
        zorder=1,
    )

    # Scatter points
    ax.scatter(
        x, y,
        s=point_size,
        facecolor="#c7d9f1",
        edgecolor="#4f79bd",
        linewidth=2.0,
        zorder=3,
    )

    # Split into clustered and non-clustered points
    cluster_idx = [i for i, xi in enumerate(x) if xi > cluster_x_threshold]
    noncluster_idx = [i for i, xi in enumerate(x) if xi <= cluster_x_threshold]

    noncluster_extra_x = {
        "Mixtral": -0.03,
        "yang-z/CodeV-QC-7B": 0.0,
        # "GPT-3.5": 0.0,
    }

    noncluster_extra_y = {
        "Mixtral": 0.03,
        "yang-z/CodeV-QC-7B": -0.005,
        # "GPT-3.5": 0.0,
    }

    for i in noncluster_idx:
        xi, yi = x[i], y[i]
        name = model_names[i]

        dx = noncluster_dx + noncluster_extra_x.get(name, 0.0)
        dy = noncluster_dy + noncluster_extra_y.get(name, 0.0)

        ax.text(
            xi + dx,
            yi + dy,
            name,
            fontsize=10,
            ha="left",
            va="center",
            zorder=4,
        )
        

    # Cluster labels: vertically fanned out with dashed connectors
    # Cluster labels: manually adjusted heights for crowded right-side points
    if cluster_idx:
        cluster_idx = sorted(cluster_idx, key=lambda i: x[i])

        # base label y positions
        if len(cluster_idx) == 1:
            label_ys = np.array([(cluster_label_y_start + cluster_label_y_end) / 2.0])
        else:
            label_ys = np.linspace(cluster_label_y_start, cluster_label_y_end, len(cluster_idx))

        # extra per-model vertical adjustments
        extra_y = {
            "GPT-3.5": -0.12,
            "GPT-4o-mini": -0.16,
            "llama3.3:70b": -0.11,
            "DeepSeek-V3": 0.016,
            "Sonnet-haiku": -0.04,
            "Qwen2.5-Coder-7B-Instruct": -0.11,
            "RTLCoder-DeepSeek-V1": 0.16,
            "VeriThoughts-Instruct-7B": 0.18,
            "Code Llama 70B": -0.04,
            "StarCoder2": -0.16,
            "DeepSeek-Coder-33B": 0.02,
            "yang-z/CodeV-QC-7B": 0.0,
            "Mixtral": 0.1,

        }
        
        extra_x = {
            "GPT-3.5": 0.0,
            "GPT-4o-mini": 0.0,
            "llama3.3:70b": 0.0,
            "DeepSeek-V3": 0.0,
            "Sonnet-haiku": 0.0,
            "Qwen2.5-Coder-7B-Instruct": 0.0,
            "RTLCoder-DeepSeek-V1": -0.04,
            "VeriThoughts-Instruct-7B": 0.02,
            "Code Llama 70B": -0.07,
            "StarCoder2": 0.1,
            "DeepSeek-Coder-33B": 0.0,
            "yang-z/CodeV-QC-7B": 0.0,
            "Mixtral": 0.0,
        }

        for j, i in enumerate(cluster_idx):
            xi, yi = x[i], y[i]
            name = model_names[i]
            tx = xi + extra_x.get(name, 0.03)

            ty = label_ys[j] + extra_y.get(name, 0.0)

            # keep inside axes
            ty = min(ty, ylim[1] - 0.015)
            ty = max(ty, ylim[0] + 0.015)

            ax.plot(
                [xi, tx],
                [yi, ty],
                linestyle=(0, (3, 3)),
                color="black",
                linewidth=1.2,
                alpha=0.9,
                zorder=2,
            )

            if ty >= yi:
                va = "bottom"
                ty_text = ty + 0.006
            else:
                va = "top"
                ty_text = ty - 0.006

            ax.text(
                tx,
                ty_text,
                name,
                fontsize=10,
                ha="center",
                va=va,
                zorder=4,
            )

    ax.set_xlim(*xlim)
    ax.set_ylim(*ylim)
    ax.set_xlabel(f"Functional Correctness (Pass@{k_value})", fontsize=14)
    ax.set_ylabel(f"Code Efficiency (Eff@{k_value})", fontsize=14)
    ax.tick_params(labelsize=10, width=1.2, length=6)
    ax.grid(True, alpha=0.35, linewidth=1.2)
    ax.set_axisbelow(True)

    for spine in ax.spines.values():
        spine.set_linewidth(1.2)

    plt.tight_layout()
    plt.savefig(save_path, dpi=300, bbox_inches="tight")
    plt.close()


if __name__ == "__main__":
    models = [
        "GPT-3.5",
        "GPT-4o-mini",
        "llama3.3:70b",
        "llama3.1:8b",
        "Mistral 7B",
        "Mixtral",
        "StarCoder2",
        "Code Llama 70B",
        "DeepSeek-Coder-33B",
        "yang-z/CodeV-QC-7B",
        "RTLCoder-DeepSeek-V1",
        "VeriThoughts-Instruct-7B",
        "Qwen2.5-Coder-7B-Instruct",
    ]

    pass_scores = [
        0.3419666667,
        0.4865,
        0.4649333333,
        0.1666666667,
        0.094,
        0.2072,
        0.6735666667,
        0.5841666667,
        0.6959666667,
        0.2526,
        0.5445333333,
        0.6221333333,
        0.4890666667,
    ]

    # eff@1 = average of area / delay / power
    eff_scores = [
        0.1880,  # GPT-3.5
        0.3152,  # GPT-4o-mini
        0.3100,  # llama3.3:70b
        0.0963,  # llama3.1:8b
        0.0567,  # Mistral 7B
        0.1324,  # Mixtral
        0.3650,  # StarCoder2
        0.3178,  # Code Llama 70B
        0.4038,  # DeepSeek-Coder-33B
        0.1384,  # yang-z/CodeV-QC-7B
        0.2914,  # RTLCoder-DeepSeek-V1
        0.3331,  # VeriThoughts-Instruct-7B
        0.2593,  # Qwen2.5-Coder-7B-Instruct
    ]


    models = [
        "GPT-3.5",
        "GPT-4o-mini",
        "llama3.3:70b",
        "DeepSeek-V3", 
        "Sonnet-haiku",
        "llama3.1:8b",
        # "Mistral 7B",
        "Mixtral",
        "StarCoder2",
        "Code Llama 70B",
        "DeepSeek-Coder-33B",
        # "yang-z/CodeV-QC-7B",
        # "RTLCoder-DeepSeek-V1",
        # "VeriThoughts-Instruct-7B",
        "Qwen2.5-Coder-7B-Instruct",
    ]

    # pass@1 (from table)
    pass_scores = [
        0.2250,
        0.3824666667,
        0.3727,
        0.5867666667,  # DeepSeek-V3
        0.5925666667,  # Sonnet-haiku

        0.08853333333,
        
        # 0.02243333333, # mistral skip 

        0.0704,
        0.2293333333,
        0.2112,
        0.2643666667,
        # 0.2592,
        # 0.2094666667,
        # 0.2149666667,
        0.1965333333,
    ]

    # eff@1 = average(Area, Delay, Power)
    eff_scores = [
        0.1323,  # GPT-3.5  (0.1334+0.1179+0.1456)/3
        0.21597, # GPT-4o-mini
        0.23207, # llama3.3:70b
        0.4023,  # DeepSeek-V3
        0.3844,  # Sonnet-haiku
        0.04827, # llama3.1:8b
        # 0.01777, # Mistral 7B
        0.04340, # Mixtral
        0.13537, # StarCoder2
        0.12800, # Code Llama 70B
        0.16327, # DeepSeek-Coder-33B
        # 0.15310, # yang-z/CodeV-QC-7B
        # 0.12257, # RTLCoder-DeepSeek-V1
        # 0.13233, # VeriThoughts-Instruct-7B
        0.11620, # Qwen2.5-Coder-7B-Instruct
    ]

    plot_pass_eff_onepanel(
        models,
        pass_scores,
        eff_scores,
        save_path="pass_eff_scatter_k1.png",
        k_value=1,
        xlim=(0.05, 0.75),
        ylim=(0.05, 0.55),
    )

    plot_pass_eff_gap(
        models,
        pass_scores,
        eff_scores,
        save_path="pass_eff_gap_k1.png",
        k_value=1,
    )

    plot_passk_effk_tradeoff(
        models,
        pass_scores,
        eff_scores,
        save_path="pass_eff_tradeoff_k1.png",
        k_value=1,
        figsize=(6.8, 6.2),
        point_size=70,
        xlim=(0.05, 0.65),
        ylim=(0.0, 0.6),
        cluster_x_threshold=0.15,
        cluster_label_y_start=0.22,
        cluster_label_y_end=0.42,
    )