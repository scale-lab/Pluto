#!/bin/bash

# Request half an hour of runtime:
#SBATCH -t 72:00:00

# Ask for the GPU partition and 1 GPU
#SBATCH -p gpu-he --gres=gpu:1 -C h100

#Default resources are 1 core with 2.8GB of memory, SBATCH -p gpu-he --gres=gpu:1 -C ampere.

# Use more memory (4GB) (CPU RAM):
#SBATCH --mem=50g

#SBATCH -n 4

# Set up the environment by loading modules
source ~/.bashrc
source /oscar/data/sreda/mabdelat/MetricTune/pluto/bin/activate

export HF_CACHE_DIR="/oscar/data/sreda/mnouh/cache"


python core/eval/evaluator.py  --output_dir ./qwen-sft-area-p2 --alpha 0.5  --metrics area --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --lora /oscar/data/sreda/mabdelat/MetricTune/output/sft/qwen2.5-coder_area_p2_20260307_112029/Qwen/Qwen2.5-Coder-7B-Instruct_finetuned

python core/eval/evaluator.py --output_dir ./qwen-sft-delay-p2   --alpha 0.5  --metrics delay --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --lora /oscar/data/sreda/mabdelat/MetricTune/output/sft/qwen2.5-coder_delay_p2_20260307_112041/Qwen/Qwen2.5-Coder-7B-Instruct_finetuned

python core/eval/evaluator.py --output_dir ./qwen-sft-power-p2   --alpha 0.5  --metrics power --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --lora /oscar/data/sreda/mabdelat/MetricTune/output/sft/qwen2.5-coder_power_p2_20260307_112047/Qwen/Qwen2.5-Coder-7B-Instruct_finetuned



