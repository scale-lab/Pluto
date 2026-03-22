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


python core/baseline/main.py --model  gpt-3.5-turbo --num_samples 10 --max_iters 5 --p 2 --batch_size 1 --alpha 0.5 --output_dir ./output-tools  --metrics area delay power
