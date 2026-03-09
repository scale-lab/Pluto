import numpy as np
import matplotlib.pyplot as plt

def plot_pass_eff_onepanel(
    model_names,
    pass_k,
    eff_k,
    save_path,
    *,
    k_value=1,
    figsize=(7, 3.2),  # wider
    point_size=90,
    xlim=(0.05, 0.75),
    ylim=(0.05, 0.75),
):
    import numpy as np
    import matplotlib.pyplot as plt

    x = np.asarray(pass_k, dtype=float)
    y = np.asarray(eff_k, dtype=float)

    fig, ax = plt.subplots(figsize=figsize)

    # --- shaded region above diagonal
    xx = np.linspace(xlim[0], xlim[1], 300)
    ax.fill_between(xx, xx, ylim[1], color="#F3E7C8", alpha=0.35)
    ax.plot(xx, xx, color="#E6C36A", linewidth=2.0)

    # --- scatter
    ax.scatter(x, y, s=point_size, color="#5B8CCB", edgecolors="black", linewidth=1.0, zorder=3)

    # --- smarter label placement
    for name, xi, yi in zip(model_names, x, y):

        # Push right cluster slightly right
        if xi > 0.55:
            dx, dy = 0.012, 0.004

        # Middle cluster
        elif 0.45 < xi <= 0.55:
            dx, dy = 0.012, -0.008

        # Small models (bottom left)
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

    ax.set_xlabel(f"Functional Correctness (pass@{k_value})", fontsize=15)
    ax.set_ylabel(f"Code Efficiency (eff@{k_value})", fontsize=15)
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
    figsize=(7, 3.2),
):

    pass_k = np.asarray(pass_k, dtype=float)
    eff_k = np.asarray(eff_k, dtype=float)

    assert len(model_names) == len(pass_k) == len(eff_k), \
        "Length mismatch between model names and scores."

    # ------------------------------------------------
    # Sort by pass@1 (ascending)
    # ------------------------------------------------
    sort_idx = np.argsort(pass_k)

    model_names = [model_names[i] for i in sort_idx]
    pass_k = pass_k[sort_idx]
    eff_k = eff_k[sort_idx]

    x = np.arange(len(model_names))

    fig, ax = plt.subplots(figsize=figsize)

    # Lines
    ax.plot(x, pass_k,
            marker="o",
            linewidth=2.0,
            label="Functional Correctness (Pass@1)")

    ax.plot(x, eff_k,
            marker="o",
            linewidth=2.0,
            label="Efficiency (Eff@1)")

    # Shaded gap
    ax.fill_between(x, pass_k, eff_k,
                    where=(pass_k >= eff_k),
                    alpha=0.25)

    # Formatting
    ax.set_xticks(x)
    ax.set_xticklabels(model_names, rotation=45, ha="right")

    ax.set_ylabel("Score", fontsize=13)
    ax.tick_params(labelsize=11)
    ax.grid(True, alpha=0.3)

    ax.legend(frameon=False)

    plt.tight_layout()
    plt.savefig(save_path, dpi=300)
    plt.close()


if __name__ == "__main__":
    models = [
        "llama3.3:70b",
        "llama3.1:8b",
        "Mistral 7B",
        "Mixtral",
        "CodeLlama 70B",
        "DeepSeek-Coder-33B",
        # "RTLCoder-DeepSeek-V1",
        "VeriThoughts-I-7B",
        "Qwen2.5-Coder-7B-I",
    ]

    pass_scores = [
        0.4649333333,
        0.1666666667,
        0.094,
        0.2072,
        0.5841666667,
        0.6959666667,
        # 0.5445333333,
        0.6221333333,
        0.4890666667,
    ]

    # average eff@1 = (Area + Delay + Power) / 3
    eff_scores = [
        0.3100,  # llama3.3:70b
        0.0963,  # llama3.1:8b
        0.0567,  # Mistral 7B
        0.1324,  # Mixtral
        0.3178,  # Code Llama 70B
        0.4038,  # DeepSeek-Coder-33B
        # 0.2914,  # RTLCoder-DeepSeek-V1
        0.3333,  # VeriThoughts-Instruct-7B
        0.2593,  # Qwen2.5-Coder-7B-Instruct
    ]

    plot_pass_eff_onepanel(
        models,
        pass_scores,
        eff_scores,
        save_path="pass_eff_scatter_k1.png",
        k_value=1,
        xlim=(0.05, 0.75),
        ylim=(0.05, 0.75),
    )

    plot_pass_eff_gap(
        models,
        pass_scores,
        eff_scores,
        save_path="pass_eff_gap_k1.png",
    )