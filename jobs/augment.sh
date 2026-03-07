#!/bin/bash

# Request half an hour of runtime:
#SBATCH -t 24:00:00

# Ask for the GPU partition and 1 GPU
#SBATCH -p gpu --gres=gpu:1 

#Default resources are 1 core with 2.8GB of memory, SBATCH -p gpu-he --gres=gpu:1 -C ampere.

# Use more memory (4GB) (CPU RAM):
#SBATCH --mem=50g

#SBATCH -n 2

# Set up the environment by loading modules
source ~/.bashrc
source /oscar/data/sreda/mabdelat/MetricTune/pluto/bin/activate

# python core/data/update_logicode.py

# python core/data/augment.py --json /oscar/data/sreda/mabdelat/Pluto/core/data/old_problems.json --output_json ./core/data/problems_yosys_sky130_old.json --output_dir ./output-old

python core/data/augment.py --output_json ./core/data/problems_yosys_sky130.json
python core/data/augment.py --liberty /oscar/data/sreda/mabdelat/MetricTune/core/tsmc65.lib --output_json ./core/data/problems_yosys_tsmc65.json
# python core/data/augment.py --tool genus --output_json ./core/eval/evaluation_set/problems_genus_sky130.json
# python core/data/augment.py --tool genus --liberty ./core/tsmc65.lib  --output_json ./core/eval/evaluation_set/problems_genus_tsmc.json