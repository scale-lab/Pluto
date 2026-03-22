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

# # Check if a model name was provided as an argument
# if [ $# -eq 0 ]; then
#     echo "Error: Please provide a model name as an argument."
#     echo "Usage: sbatch script.sh <model_name>"
#     exit 1
# fi

# python core/eval/evaluator.py --model "$1" --p 1

# python core/eval/evaluator.py --liberty /oscar/data/sreda/mabdelat/.volare/volare/sky130/versions/bdc9412b3e468c102d01b7cf6337be06ec6e9c9a/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib  --model llama3.3:70b --num_samples 20 --batch_size 1

# accelerate launch --multi_gpu --main_process_port 29602 core/eval/evaluator.py  --model  llama3.3:70b   --num_samples 20 --batch_size 2  --p 1

python core/eval/evaluator.py  --model llama3.3:70b  --num_samples 10 --batch_size 2  --p 1  --alpha 0.5  --upper_bound opt --output_dir ./output-eval-final/alpha_0.5 --metrics adp app adpp pdp 
# --metrics area delay power
