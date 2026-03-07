# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
"""Run testbenches using Icarus Verilog 
"""
import os 
import re 
import json
import shutil
import subprocess 
import argparse
import tempfile 

from core.utils import get_logger


def run_testbench(
    pred: str,
    gold: str,
    testbench: str,
    singularity_image: str = "sing.sif"
): 
    iverilog_executable = shutil.which("iverilog")
    
    output_dir = os.path.join(os.path.dirname(pred), "sim")
    os.makedirs(output_dir, exist_ok=True)

    file_name = os.path.basename(pred)
    out_file = os.path.join(output_dir, f"{file_name}.out")

    if iverilog_executable:
        compile_cmd = ["iverilog", "-g2012", "-o", out_file, testbench, pred, gold]
        run_cmd = ["vvp", out_file]
    else:
        compile_cmd = ["singularity", "exec", singularity_image, "iverilog", "-g2012", "-o", out_file, testbench, pred, gold]
        run_cmd = ["singularity", "exec", singularity_image, "vvp", out_file]

    compile_result = subprocess.run(compile_cmd, capture_output=True, text=True)
    
    print(compile_result.stderr)
    correct = False 
    if compile_result.returncode != 0:
        return False 
    
    try:
        run_result = subprocess.run(run_cmd, capture_output=True, text=True, timeout=60*2)
    except subprocess.TimeoutExpired:
        print(f"Simulation timed out after {60*2} seconds for {pred}")
        return False

    print(run_result.stdout)
    if "TIMEOUT" in run_result.stdout: 
        return False 

    match = re.search(r"Total mismatches: (\d+) out of \d+ samples", run_result.stdout)
    
    if not match:
        return False 

    if match and int(match.group(1)) == 0:
       return True 

    return correct


def read_json_file(file_path):
    try:
        with open(file_path, 'r', encoding='utf-8') as file:
            data = json.load(file)
        return data
    except FileNotFoundError:
        print(f"Error: The file {file_path} was not found.")
    except json.JSONDecodeError:
        print(f"Error: Failed to decode JSON from {file_path}.")
    except Exception as e:
        print(f"An unexpected error occurred: {e}")



def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--eval', type=str, help="Path to JSON eval set", default="./core/data/problemstb0.2.json")
    args = parser.parse_args()
     
    eval = args.eval 

    data = read_json_file(eval)

    logger = get_logger('tb.log')
    
    tmp_dir = tempfile.mkdtemp()

    for problem in data.keys(): 
        instance = data[problem]  
        
        logger.info(f"CYAN: Running Problem {problem}")

        testbench_file_path = os.path.join(tmp_dir, f"tb.v")
        with open(testbench_file_path, "w") as file:
            file.write(instance["testbench"])

        gold_file_path = os.path.join(tmp_dir, f"gold.v")
        with open(gold_file_path, "w") as file:
            file.write(instance["unopt"])

        for key in ["opt_area", "opt_delay", "opt_power"]: 
            pred_file_path = os.path.join(tmp_dir, f"pred_{key}.v")
            with open(pred_file_path, "w") as file:
                file.write(instance[key])
      
            correct = run_testbench(
                pred=pred_file_path,
                gold=gold_file_path,
                testbench=testbench_file_path
            )

            if not correct:
                logger.info(f"RED: Problem {problem}-{key} is not working!!")
                import sys 
                sys.exit(0)
            else:
                logger.info(f"GREEN: Problem {problem}-{key} passed!")



if __name__ == '__main__':
    main()