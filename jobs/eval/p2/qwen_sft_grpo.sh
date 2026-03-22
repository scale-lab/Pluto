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
source /oscar/data/sreda/mabdelat/MetricTune/pluto/bin/activate

export HF_CACHE_DIR="/oscar/data/sreda/mnouh/cache"


# python core/eval/evaluator.py --output_dir ./qwen-grpo-area-p2   --alpha 0.5  --metrics area --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --lora /oscar/data/sreda/mabdelat/MetricTune/output/sft/qwen2.5-coder_area_grpo_p2_20260308_231849/checkpoint-1500

# python core/eval/evaluator.py  --output_dir ./qwen-grpo-delay-p2 --alpha 0.5  --metrics delay --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --lora /oscar/data/sreda/mabdelat/MetricTune/output/sft/qwen2.5-coder_delay_grpo_p2_unsloth_20260309_004042/checkpoint-1800

# python core/eval/evaluator.py --output_dir ./qwen-grpo-power-p2   --alpha 0.5  --metrics power --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --lora /oscar/data/sreda/mabdelat/MetricTune/output/sft/qwen2.5-coder_power_grpo_p2_unsloth_20260308_225512/checkpoint-1000



python core/eval/evaluator.py --output_dir ./output-eval-final/alpha_5/qwen-grpo-area-alpha-5-p2   --alpha 5 --metrics area --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --lora /oscar/data/sreda/mabdelat/MetricTune/output/sft/qwen2.5-coder_area_grpo_p2_20260308_231849/checkpoint-1500

python core/eval/evaluator.py  --output_dir ./output-eval-final/alpha_5/qwen-grpo-delay-alpha-5-p2 --alpha 5  --metrics delay --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --lora /oscar/data/sreda/mabdelat/MetricTune/output/sft/qwen2.5-coder_delay_grpo_p2_unsloth_20260309_004042/checkpoint-1800

python core/eval/evaluator.py --output_dir ./output-eval-final/alpha_5/qwen-grpo-power-alpha-5-p2   --alpha 5  --metrics power --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --lora /oscar/data/sreda/mabdelat/MetricTune/output/sft/qwen2.5-coder_power_grpo_p2_unsloth_20260308_225512/checkpoint-1000
