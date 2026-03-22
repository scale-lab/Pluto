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


# # Check if a model name was provided as an argument
# if [ $# -eq 0 ]; then
#     echo "Error: Please provide a model name as an argument."
#     echo "Usage: sbatch script.sh <model_name>"
#     exit 1
# fi

# python core/eval/evaluator.py --model "$1" --p 1
# 
# python core/eval/evaluator.py --model verithoughts-i:7b --num_samples 20 --batch_size 10 --p 1

# accelerate launch --multi_gpu --main_process_port 29601 core/eval/evaluator.py  --model  verithoughts-i:7b   --num_samples 20 --batch_size 2  --p 1

# python core/eval/evaluator.py  --model qwen2.5-coder  --p 2 --alpha 1 --upper_bound opt --output_dir ./output-alpha-1 --answers /oscar/data/sreda/mabdelat/Pluto/output-eval/answers.jsonl

# python core/eval/evaluator.py  --model qwen2.5-coder  --p 2 --alpha 1.5 --upper_bound opt --output_dir ./output-alpha-1.5 --answers /oscar/data/sreda/mabdelat/Pluto/output-eval/answers.jsonl

# python core/eval/evaluator.py  --model qwen2.5-coder  --p 2 --alpha 2 --upper_bound opt --output_dir ./output-alpha-2 --answers /oscar/data/sreda/mabdelat/Pluto/output-eval/answers.jsonl

# python core/eval/evaluator.py  --model qwen2.5-coder  --p 2 --alpha 2.5 --upper_bound opt --output_dir ./output-alpha-2.5 --answers  /oscar/data/sreda/mabdelat/Pluto/output-eval/answers.jsonl

# python core/eval/evaluator.py  --model qwen2.5-coder  --p 2 --alpha 3 --upper_bound opt --output_dir ./output-alpha-3 --answers  /oscar/data/sreda/mabdelat/Pluto/output-eval/answers.jsonl

# python core/eval/evaluator.py  --model qwen2.5-coder  --p 2 --alpha 3.5 --upper_bound opt --output_dir ./output-alpha-3.5 --answers  /oscar/data/sreda/mabdelat/Pluto/output-eval/answers.jsonl

# python core/eval/evaluator.py  --model qwen2.5-coder  --p 2 --alpha 4 --upper_bound opt --output_dir ./output-alpha-4 --answers /oscar/data/sreda/mabdelat/Pluto/output-eval/answers.jsonl

# python core/eval/evaluator.py  --model qwen2.5-coder  --p 2 --alpha 4.5 --upper_bound opt --output_dir ./output-alpha-4.5 --answers /oscar/data/sreda/mabdelat/Pluto/output-eval/answers.jsonl

python core/eval/evaluator.py  --model qwen2.5-coder  --p 2 --alpha 5.5 --upper_bound opt --output_dir ./output-alpha-5.5 --answers /oscar/data/sreda/mabdelat/Pluto/output-eval/answers.jsonl

python core/eval/evaluator.py  --model qwen2.5-coder  --p 2 --alpha 6 --upper_bound opt --output_dir ./output-alpha-6 --answers /oscar/data/sreda/mabdelat/Pluto/output-eval/answers.jsonl

python core/eval/evaluator.py  --model qwen2.5-coder  --p 2 --alpha 6.5 --upper_bound opt --output_dir ./output-alpha-6.5 --answers /oscar/data/sreda/mabdelat/Pluto/output-eval/answers.jsonl

python core/eval/evaluator.py  --model qwen2.5-coder  --p 2 --alpha 7 --upper_bound opt --output_dir ./output-alpha-7 --answers /oscar/data/sreda/mabdelat/Pluto/output-eval/answers.jsonl

python core/eval/evaluator.py  --model qwen2.5-coder  --p 2 --alpha 7.5 --upper_bound opt --output_dir ./output-alpha-7.5 --answers /oscar/data/sreda/mabdelat/Pluto/output-eval/answers.jsonl

python core/eval/evaluator.py  --model qwen2.5-coder  --p 2 --alpha 8 --upper_bound opt --output_dir ./output-alpha-8 --answers /oscar/data/sreda/mabdelat/Pluto/output-eval/answers.jsonl
