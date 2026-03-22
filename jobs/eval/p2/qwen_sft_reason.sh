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


# python core/eval/evaluator.py  --output_dir ./output-eval-final/alpha_5/qwen-reason-area-p2 --alpha 5  --metrics area --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --lora /oscar/data/sreda/mabdelat/MetricTune/output/sft/qwen2.5-coder_area_reason_p2_20260307_092250/Qwen/Qwen2.5-Coder-7B-Instruct_finetuned

# python core/eval/evaluator.py --output_dir ./output-eval-final/alpha_5/qwen-reason-delay-p2   --alpha 5  --metrics delay --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --lora /oscar/data/sreda/mabdelat/MetricTune/output/sft/qwen2.5-coder_delay_reason_20260307_095505/Qwen/Qwen2.5-Coder-7B-Instruct_finetuned

# python core/eval/evaluator.py --output_dir ./output-eval-final/alpha_5/qwen-reason-power-p2   --alpha 5  --metrics power --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --lora /oscar/data/sreda/mabdelat/MetricTune/output/sft/qwen2.5-coder_power_reason_20260307_095510/Qwen/Qwen2.5-Coder-7B-Instruct_finetuned


python core/eval/evaluator.py  --output_dir ./output-eval-final/alpha_5/qwen-reason-area-checkpoint-670-p2 --alpha 5  --metrics area --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --lora /oscar/data/sreda/mabdelat/MetricTune/output/sft/qwen2.5-coder_area_reason_p2_20260307_092250/checkpoint-670
# /oscar/data/sreda/mabdelat/MetricTune/output/sft/qwen2.5-coder_area_reason_p2_20260307_092250/Qwen/Qwen2.5-Coder-7B-Instruct_finetuned

# python core/eval/evaluator.py --output_dir ./output-eval-final/alpha_0.5/qwen-reason-delay-p2   --alpha 0.5  --metrics delay --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --lora /oscar/data/sreda/mabdelat/MetricTune/output/sft/qwen2.5-coder_delay_reason_20260307_095505/Qwen/Qwen2.5-Coder-7B-Instruct_finetuned

# python core/eval/evaluator.py --output_dir ./output-eval-final/alpha_0.5/qwen-reason-power-p2   --alpha 0.5  --metrics power --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --lora /oscar/data/sreda/mabdelat/MetricTune/output/sft/qwen2.5-coder_power_reason_20260307_095510/Qwen/Qwen2.5-Coder-7B-Instruct_finetuned