# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
"""
Run Logic Equivalency Check (LEC) with Yosys
"""

import os 
import sys 
import time
import shutil 
import argparse
import subprocess

from core.utils import get_logger
from core.synth.utils import get_top_module


def run_lec(
    pred: str,
    gold: str,
    output_dir: str,
    singularity_image: str = "sing.sif"
):
    os.makedirs(output_dir, exist_ok=True)

    top_module_opt = get_top_module(gold)
    
    yosys_script = f"""
    # Read the original RTL design
    read_verilog {gold}
    rename -top gold
    splitnets -ports

    proc;
    memory; 

    design -stash gold

    # Read the modified RTL design
    read_verilog {pred}
    rename -top opt
    splitnets -ports

    proc;
    memory; 

    design -stash opt

    # Create the equivalence checking module
    design -copy-from gold -as gold gold
    design -copy-from opt -as opt opt

    equiv_make gold opt equiv_top

    async2sync
    
    equiv_induct

    equiv_status -assert
    """

    start = time.time()
    
    yosys_executable = shutil.which("yosys")
    
    if yosys_executable:
        yosys_command = [yosys_executable]
    else:
        print("Yosys not found on the system. Running within Singularity container.")
        yosys_command = ["singularity", "exec", singularity_image, "yosys"]

    try:
        lec_log = open(os.path.join(output_dir, f"{top_module_opt}_synth.log"), 'w')
        lec_err_log = open(os.path.join(output_dir, f"{top_module_opt}_synth_err.log"), 'w')
        process = subprocess.run(
            yosys_command, 
            input=yosys_script, 
            timeout=60*4,
            universal_newlines=True,
            shell=True, 
            stdout=lec_log, 
            stderr=lec_err_log
        )
        lec_log.close()
        lec_err_log.close()
    except subprocess.TimeoutExpired:
        lec_log.close()
        lec_err_log.close()
        print(f"RED: Yosys Timeout, design: {gold}, {pred}.")
        return False
    except subprocess.CalledProcessError as e:
        lec_log.close()
        lec_err_log.close()
        print(f"RED: Yosys execution failed: {e}")
        return False
    
    end = time.time()

    correct = (process.returncode == 0)

    return correct 


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--opt', type=str, help="Path to optimized RTL design", required=True)
    parser.add_argument('--unopt', type=str, help="Path to unoptimized RTL design", required=True)
    parser.add_argument('--output_dir', type=str, help="Path to output directory", default="./lec")
    args = parser.parse_args()
    
    opt = args.opt 
    unopt = args.unopt 
    output_dir = args.output_dir

    logger = get_logger('lec.log')

    if not os.path.isfile(opt):
        logger.info(f"RED: Path {opt} doesn't exist!!")
        sys.exit(1)

    if not os.path.isfile(unopt):
        logger.info(f"RED: Path {unopt} doesn't exist!!")
        sys.exit(1)

    os.makedirs(output_dir, exist_ok=True)

    out = run_lec(
        pred=opt,
        gold=unopt,
        output_dir=output_dir
    )

    if out: 
        logger.info(f"GREEN: The two modules are logically equivalent")
    else:
        logger.info(f"RED: The two modules are NOT logically equivalent")


if __name__ == '__main__':
    main()