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


# python core/eval/evaluator.py --output_dir ./qwen_grpo_hf/qwen-grpo-area-alpha-2-p2   --alpha 2 --metrics area --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --lora /oscar/data/sreda/mabdelat/MetricTune/output/sft/qwen2.5-coder_area_grpo_p2_20260308_231849/checkpoint-1500

# python core/eval/evaluator.py  --output_dir ./qwen_grpo_hf/qwen-grpo-delay-alpha-2=hf-p2 --alpha 2  --metrics delay --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --lora /oscar/data/sreda/mabdelat/MetricTune/output/sft/qwen2.5-coder_delay_grpo_p2_20260308_234515/checkpoint-1500

# python core/eval/evaluator.py --output_dir ./qwen_grpo_hf/qwen-grpo-power-alpha-2-hf-p2   --alpha 2  --metrics power --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --lora /oscar/data/sreda/mabdelat/MetricTune/output/sft/qwen2.5-coder_power_grpo_p2_20260308_220950/checkpoint-300



python core/eval/evaluator.py --output_dir ./qwen_grpo_hf/qwen-grpo-area-alpha-3-p2   --alpha 3 --metrics area --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --lora /oscar/data/sreda/mabdelat/MetricTune/output/sft/qwen2.5-coder_area_grpo_p2_20260308_231849/checkpoint-1500

python core/eval/evaluator.py  --output_dir ./qwen_grpo_hf/qwen-grpo-delay-alpha-3=hf-p2 --alpha 3  --metrics delay --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --lora /oscar/data/sreda/mabdelat/MetricTune/output/sft/qwen2.5-coder_delay_grpo_p2_20260308_234515/checkpoint-1500

python core/eval/evaluator.py --output_dir ./qwen_grpo_hf/qwen-grpo-power-alpha-3-hf-p2   --alpha 3  --metrics power --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --lora /oscar/data/sreda/mabdelat/MetricTune/output/sft/qwen2.5-coder_power_grpo_p2_20260308_220950/checkpoint-300

python core/eval/evaluator.py --output_dir ./qwen_grpo_hf/qwen-grpo-area-alpha-4-p2   --alpha 4 --metrics area --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --lora /oscar/data/sreda/mabdelat/MetricTune/output/sft/qwen2.5-coder_area_grpo_p2_20260308_231849/checkpoint-1500

python core/eval/evaluator.py  --output_dir ./qwen_grpo_hf/qwen-grpo-delay-alpha-4-hf-p2 --alpha 4  --metrics delay --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --lora /oscar/data/sreda/mabdelat/MetricTune/output/sft/qwen2.5-coder_delay_grpo_p2_20260308_234515/checkpoint-1500

python core/eval/evaluator.py --output_dir ./qwen_grpo_hf/qwen-grpo-power-alpha-4-hf-p2   --alpha 4  --metrics power --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --lora /oscar/data/sreda/mabdelat/MetricTune/output/sft/qwen2.5-coder_power_grpo_p2_20260308_220950/checkpoint-300




# python core/eval/evaluator.py --output_dir ./qwen_grpo_hf/qwen-grpo-area-alpha-5-p2   --alpha 5 --metrics area --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --lora /oscar/data/sreda/mabdelat/MetricTune/output/sft/qwen2.5-coder_area_grpo_p2_20260308_231849/checkpoint-1500

# python core/eval/evaluator.py  --output_dir ./qwen_grpo_hf/qwen-grpo-delay-alpha-5=hf-p2 --alpha 5  --metrics delay --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --lora /oscar/data/sreda/mabdelat/MetricTune/output/sft/qwen2.5-coder_delay_grpo_p2_20260308_234515/checkpoint-1500

# python core/eval/evaluator.py --output_dir ./qwen_grpo_hf/qwen-grpo-power-alpha-5-hf-p2   --alpha 5  --metrics power --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --lora /oscar/data/sreda/mabdelat/MetricTune/output/sft/qwen2.5-coder_power_grpo_p2_20260308_220950/checkpoint-300

