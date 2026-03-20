import numpy as np
import matplotlib.pyplot as plt

alpha = np.array([0.5, 1, 1.5, 2, 2.5, 3, 3.5, 4, 4.5, 5, 5.5, 6])

eff1 = np.array([0.1111, 0.1353, 0.1465, 0.1538, 0.1589, 0.1632, 0.1665, 0.1692, 0.1714, 0.1731, 0.1745, 0.1757])
eff5 = np.array([0.2155, 0.2464, 0.2625, 0.2733, 0.2811, 0.2884, 0.2940, 0.2992, 0.3032, 0.3064, 0.3090, 0.3112])
eff10 = np.array([0.2590, 0.2922, 0.3107, 0.3235, 0.3326, 0.3414, 0.3481, 0.3541, 0.3588, 0.3626, 0.3657, 0.3683])

pass1 = 0.1894
pass5 = 0.3395
pass10 = 0.4052

fig, ax = plt.subplots(figsize=(6.2, 4.2))

c1 = "tab:blue"
c5 = "tab:orange"
c10 = "tab:green"

# eff curves
ax.plot(alpha, eff1, marker="o", markersize=6.5, linewidth=2.8, color=c1, label="eff@1")
ax.plot(alpha, eff5, marker="o", markersize=6.5, linewidth=2.8, color=c5, label="eff@5")
ax.plot(alpha, eff10, marker="o", markersize=6.5, linewidth=2.8, color=c10, label="eff@10")

# pass lines: same color, lighter and dashed
ax.axhline(pass1, linestyle="--", linewidth=2.0, color=c1, alpha=0.65, label="pass@1")
ax.axhline(pass5, linestyle="--", linewidth=2.0, color=c5, alpha=0.65, label="pass@5")
ax.axhline(pass10, linestyle="--", linewidth=2.0, color=c10, alpha=0.65, label="pass@10")

# direct labels for pass lines near the right edge
x_text = alpha[-1] - 0.15
ax.text(x_text, pass1 + 0.002, "pass@1", color=c1, alpha=0.85, ha="right", va="bottom", fontsize=10)
ax.text(x_text, pass5 + 0.002, "pass@5", color=c5, alpha=0.85, ha="right", va="bottom", fontsize=10)
ax.text(x_text, pass10 + 0.002, "pass@10", color=c10, alpha=0.85, ha="right", va="bottom", fontsize=10)

ax.set_xlabel(r"$\alpha$", fontsize=13)
ax.set_ylabel("Score", fontsize=13)
ax.set_title("eff@k vs. $\\alpha$", fontsize=15, pad=10)

ax.set_xlim(0.4, 6.3)
ax.set_ylim(0.10, 0.43)
ax.set_xticks(alpha)

ax.grid(True, alpha=0.25, linewidth=1)
ax.tick_params(axis="both", labelsize=11)

# keep only eff legend entries to reduce clutter
handles, labels = ax.get_legend_handles_labels()
handles = handles[:3]
labels = labels[:3]
ax.legend(handles, labels, loc="lower right", frameon=True, fontsize=11)

for spine in ax.spines.values():
    spine.set_linewidth(1.2)

plt.tight_layout()
plt.savefig("eff_vs_alpha.pdf", bbox_inches="tight")
plt.savefig("eff_vs_alpha.png", dpi=300, bbox_inches="tight")
plt.show()