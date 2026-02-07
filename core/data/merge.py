# Copyright (c) 2025, Pluto Benchmark, SCALE Lab, Brown University
# All rights reserved.
#
# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree.
import os
import sys
import json
import argparse 
import yaml

from core.eval.tb import run_testbench 

def strip_verilog_header(text: str) -> str:
    lines = text.splitlines()
    i = 0
    n = len(lines)

    while i < n and lines[i].strip() == "":
        i += 1

    while i < n and lines[i].lstrip().startswith("//"):
        i += 1

    if i < n and lines[i].lstrip().startswith("/*"):
        i += 1
        while i < n and "*/" not in lines[i]:
            i += 1
        if i < n:
            i += 1 

    while i < n and lines[i].strip() == "":
        i += 1

    return "\n".join(lines[i:])


def generate_json(base_dir, verify=False):
    result = {}

    for level in ["easy", "medium", "hard"]:
        level_path = os.path.join(base_dir, level)
        if os.path.exists(level_path):
            for problem in os.listdir(level_path):
                problem_path = os.path.join(level_path, problem)
                if os.path.isdir(problem_path):
                    result[problem] = {}
                    
                    files_dict = {
                        "prompt": os.path.join(problem_path, "prompt.txt"),
                        "unopt": os.path.join(problem_path, "unopt.v"),
                        "opt_area": os.path.join(problem_path, "opt_area.v"),
                        "opt_delay": os.path.join(problem_path, "opt_delay.v"),
                        "opt_power": os.path.join(problem_path, "opt_power.v"),
                        "testbench": os.path.join(problem_path, "testbench.v"),
                        "header": os.path.join(problem_path, "header.v"),
                        "category": os.path.join(problem_path, "category.yaml")
                    }

                    for name, file in files_dict.items():
                        content = ""
                        if (os.path.exists(file)):
                            if ".yaml" in file: 
                                with open(file, "r") as f:
                                    category = yaml.safe_load(f)
                                    content = {
                                        "area": category["area"], 
                                        "delay": category["delay"], 
                                        "power": category["power"]
                                    }
                            else: 
                                with open(file, "r") as f:
                                    content = f.read()
                                    if file.endswith(".v"):
                                        content = strip_verilog_header(content)
                        else:
                            print("[ERROR] Can't find file: ", file)
                            sys.exit(0)

                        result[problem][name] = content

                    result[problem]["level"] = level 
                    
                    if verify:
                        for opt_file_instance in [files_dict["opt_area"], files_dict["opt_delay"], files_dict["opt_power"]]: 
                            if (os.path.exists(opt_file_instance)):
                                correct = run_testbench(
                                    pred=opt_file_instance,
                                    gold=files_dict["unopt"],
                                    testbench=files_dict["testbench"]
                                )

                                if not correct: 
                                    print(f"[ERROR]: File {opt_file_instance} doesn't pass the testbench!!!!")
                                else:
                                    print(f"[CORRECT]: File {opt_file_instance} passes the testbench.")
    return result


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--base_dir', type=str, help="Path to output directory", default="problems")
    parser.add_argument('--verify', action='store_true', default=False)
    parser.add_argument('--output_file', type=str, help="Path to output directory", default="./core/data/problemstb0.2.json")
    parser.add_argument('--output_jsonl', type=str, help="Path to output directory", default="./core/data/problemstb0.2.jsonl")
    args = parser.parse_args() 

    output_file = args.output_file 
    output_jsonl = args.output_jsonl
    base_dir = args.base_dir    
    verify = args.verify 

    output_json = generate_json(base_dir, verify=verify)

    with open(output_file, "w") as f:
        json.dump(output_json, f, indent=4)

    print(f"JSON file generated at: {output_file}")

    with open(output_file, "r") as f:
        data = json.load(f)          

    with open(output_jsonl, "w") as f:
        for k, v in data.items():
            row = {"id": k, **v}
            f.write(json.dumps(row) + "\n")

if __name__ == '__main__':
    main()