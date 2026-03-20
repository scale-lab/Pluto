import pandas as pd
import numpy as np
import matplotlib.pyplot as plt

import pandas as pd
import numpy as np
import matplotlib.pyplot as plt

plt.rcParams.update({
    "font.size": 14,
    "axes.titlesize": 16,
    "axes.labelsize": 14,
    "xtick.labelsize": 12,
    "ytick.labelsize": 12,
    "legend.fontsize": 10
})

data = [
["GPT-3.5",0.1482,0.2497,0.3159,0.1806,0.2841,0.3321],
["llama3.3:70b",0.2625,0.4221,0.5,0.3188,0.4981,0.5794],
["llama3.1:8b",0.046,0.1197,0.1679,0.0685,0.1626,0.2255],
["Mistral 7B",0.0147,0.053,0.0775,0.0151,0.059,0.0876],
["StarCoder2",0.1494,0.312,0.3734,0.1795,0.3364,0.3842],
["Code Llama 70B",0.1337,0.3362,0.4385,0.1742,0.3808,0.459],
["RTLCoder-DeepSeek-V1",0.1384,0.2777,0.3303,0.1644,0.3048,0.3627],
["VeriThoughts-Instruct-7B",0.1492,0.2544,0.2912,0.1903,0.2968,0.3379],
["Qwen2.5-Coder-7B-Instruct",0.1332,0.2661,0.331,0.1556,0.2953,0.3468],
]

df = pd.DataFrame(data, columns=[
"Model",
"opt1","opt5","opt10",
"unopt1","unopt5","unopt10"
])

# sort models from lowest to highest eff@1
df = df.sort_values("opt1").reset_index(drop=True)

x = np.arange(len(df))

fig, axes = plt.subplots(3,1,figsize=(8,7),sharex=True)

metrics = [
("opt1","unopt1","eff@1"),
("opt5","unopt5","eff@5"),
("opt10","unopt10","eff@10"),
]

for ax,(opt,unopt,label) in zip(axes,metrics):

    ax.plot(x, df[opt], marker='o', label="upper bound = opt")
    ax.plot(x, df[unopt], marker='o', linestyle='--', label="upper bound = unopt")

    ax.set_ylabel(label)
    ax.grid(alpha=0.3)

axes[0].legend()
axes[-1].set_xticks(x)
axes[-1].set_xticklabels(df["Model"], rotation=40, ha="right")

plt.tight_layout()
plt.savefig("upper_bound_effk_comparison.pdf", dpi=300, bbox_inches="tight")
plt.savefig("upper_bound_effk_comparison.png", dpi=300, bbox_inches="tight")
plt.show()