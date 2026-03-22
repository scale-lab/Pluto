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

# # Check if a model name was provided as an argument
# if [ $# -eq 0 ]; then
#     echo "Error: Please provide a model name as an argument."
#     echo "Usage: sbatch script.sh <model_name>"
#     exit 1
# fi

# python core/eval/evaluator.py --model "$1" --p 1

# python core/eval/evaluator.py  --model codellama:70b --num_samples 20 --batch_size 1 --p 1

# accelerate launch --multi_gpu --main_process_port 29600 core/eval/evaluator.py  --model codellama:70b --num_samples 20 --batch_size 1  --p 1

# python core/eval/evaluator.py  --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --alpha 0.5 --upper_bound opt --output_dir ./output-eval-alpha0.5

# python core/eval/evaluator.py  --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --alpha 1 --upper_bound opt --output_dir ./output-eval-alpha1

# python core/eval/evaluator.py  --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --alpha 0.5 --upper_bound unopt --output_dir ./output-eval-ub-unopt-alpha0.5

# python core/eval/evaluator.py  --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --alpha 0.5 --upper_bound opt --output_dir ./output-eval-final/alpha_0.5

python core/eval/evaluator.py  --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --alpha 5 --upper_bound opt --output_dir ./output-eval-final/alpha_5

# python core/eval/evaluator.py  --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --alpha 2 --upper_bound opt --output_dir ./output-eval-qwen/alpha_2 --metrics area delay power

# python core/eval/evaluator.py  --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --alpha 3 --upper_bound opt --output_dir ./output-eval-qwen/alpha_3 --metrics area delay power

# python core/eval/evaluator.py  --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --alpha 4 --upper_bound opt --output_dir ./output-eval-qwen/alpha_4 --metrics area delay power

# python core/eval/evaluator.py  --model qwen2.5-coder --num_samples 10 --batch_size 2  --p 2 --alpha 5 --upper_bound opt --output_dir ./output-eval-qwen/alpha_5 --metrics area delay power