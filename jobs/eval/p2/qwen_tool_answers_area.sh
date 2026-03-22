#!/bin/bash
# Request half an hour of runtime:
#SBATCH -t 72:00:00

# Ask for the GPU partition and 1 GPU
#SBATCH -p gpu-he --gres=gpu:1 -C a6000

#Default resources are 1 core with 2.8GB of memory, SBATCH -p gpu-he --gres=gpu:1 -C ampere.

# Use more memory (4GB) (CPU RAM):
#SBATCH --mem=50g

#SBATCH -n 4

# Set up the environment by loading modules
source ~/.bashrc
source /oscar/data/sreda/mabdelat/LLM4TB/venv/bin/activate

export HF_CACHE_DIR="/oscar/data/sreda/mnouh/cache"

# python core/eval/evaluator.py  --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --alpha 5 --upper_bound opt --output_dir ./output-eval-final/alpha_5 --answers /oscar/data/sreda/mabdelat/Pluto/output-tools/qwen2.5-coder/qwen2.5-coder/problem_2_20260318_125402/results/metrics_power_problem_power.json  --metrics power

# python core/eval/evaluator.py  --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --alpha 5 --upper_bound opt --output_dir ./output-eval-final/alpha_5 --answers /oscar/data/sreda/mabdelat/Pluto/output-tools/qwen2.5-coder/qwen2.5-coder/problem_2_20260317_171744/results/metrics_delay_problem_delay.json  --metrics delay

python core/eval/evaluator.py  --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --alpha 5 --upper_bound opt --output_dir ./output-eval-final/alpha_5  --answers  /oscar/data/sreda/mabdelat/Pluto/output-tools/qwen2.5-coder/qwen2.5-coder/problem_2_20260316_152405/answers_area.jsonl --metrics area

