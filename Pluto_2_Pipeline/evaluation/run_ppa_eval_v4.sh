#!/bin/bash
#SBATCH --job-name=pluto_ppa_v4
#SBATCH --partition=batch
#SBATCH --time=24:00:00
#SBATCH --cpus-per-task=1
#SBATCH --mem=4G
#SBATCH --output=ppa_eval_v4_%j.log

set -e

cd "$HOME/pluto2"

export PYTHONDONTWRITEBYTECODE=1
export MPLBACKEND=Agg

"$HOME/pluto-env/bin/python" -u pluto_ppa_eval_v4.py \
    --output-dir "ppa_eval_v4_${SLURM_JOB_ID}" "$@"
