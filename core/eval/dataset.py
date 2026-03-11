# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
"""
Loads the evaluation dataset for easier batching/tokenization,..etc
"""

import os 
import sys 
import tqdm
import json
import argparse 

from datasets import DatasetDict, Dataset
from huggingface_hub import login
from torch.utils.data import Dataset as TorchDataset
from datasets import load_dataset


from core.utils import get_logger
from core.eval.prompt import SYS_PROMPT_P1, USER_INSTRUCTION_P1
from core.eval.prompt import SYS_PROMPT_P2, USER_INSTRUCTION_P2
from core.eval.prompt import SYS_PROMPT_P3, USER_INSTRUCTION_P3
from core.eval.model import get_model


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


def load_eval_source(json_path=None, hf_repo="scale-lab/Pluto", hf_config="yosys-sky130", hf_split="eval"):
    """
    Returns either:
      - dict/list loaded from json, OR
      - HF Dataset loaded from hub
    """
    if json_path:
        return read_json_file(json_path)
    return load_dataset(hf_repo, name=hf_config, split=hf_split)


def iter_problem_records(data):
    """
    Yields (problem_id, record_dict) for:
      - dict-of-problem_id -> record
      - list-of-records (must contain problem_id or problems)
      - HuggingFace Dataset (must contain problem_id or problems)
    """
    if isinstance(data, dict):
        for pid, rec in data.items():
            if isinstance(rec, dict):
                r = dict(rec)
                r.setdefault("problem_id", pid)
                yield pid, r
            else:
                yield str(pid), {"problem_id": str(pid), "value": rec}
        return

    if isinstance(data, list):
        for i, rec in enumerate(data):
            if not isinstance(rec, dict):
                yield str(i), {"problem_id": str(i), "value": rec}
                continue
            pid = rec.get("problem_id", rec.get("problems", str(i)))
            yield str(pid), rec
        return

    try:
        for i, rec in enumerate(data):
            pid = rec.get("problem_id", rec.get("problems", str(i)))
            yield str(pid), rec
        return
    except TypeError:
        raise TypeError(f"Unsupported data type for dataset source: {type(data)}")


class HFDatasetWrapper(TorchDataset):
    def __init__(self, hf_dataset):
        self.hf_dataset = hf_dataset

    def __len__(self):
        return len(self.hf_dataset)

    def __getitem__(self, idx):
        return {k: self.hf_dataset[k][idx] for k in self.hf_dataset.column_names}
    

class EvalDataset:

    def __init__(self, model, p=1, json_path=None, tokenizer=None) -> None:
        
        data = load_eval_source(json_path=json_path, hf_repo="scale-lab/Pluto", hf_config="yosys-sky130", hf_split="eval")
        # if json_path: 
        #     data = read_json_file(json_path)
        # else:
        #     data = load_dataset("scale-lab/Pluto", name="yosys-sky130", split="eval")
        self.p = p 

        if p == 1: 
            self.SYS_PROMPT = SYS_PROMPT_P1
            self.USER_INSTRUCTION = USER_INSTRUCTION_P1
        elif p == 3: 
            self.SYS_PROMPT = SYS_PROMPT_P3
            self.USER_INSTRUCTION = USER_INSTRUCTION_P3
        elif p == 2:
            self.SYS_PROMPT = SYS_PROMPT_P2 
            self.USER_INSTRUCTION = USER_INSTRUCTION_P2
        else:
            print("Invalid Problem Formulation")
            sys.exit(0)

        test_dataset_area = self.create_test_set(data, model, tokenizer, metric='area')
        test_dataset_delay = self.create_test_set(data, model, tokenizer, metric='delay')
        test_dataset_power = self.create_test_set(data, model, tokenizer, metric='power')
        test_dataset_adp = self.create_test_set(data, model, tokenizer, metric='adp')
        test_dataset_pdp = self.create_test_set(data, model, tokenizer, metric='pdp')
        test_dataset_app = self.create_test_set(data, model, tokenizer, metric='app')
        test_dataset_adpp = self.create_test_set(data, model, tokenizer, metric='adpp')

        self.dataset = DatasetDict({
            'area': test_dataset_area,
            'delay': test_dataset_delay,
            'power': test_dataset_power,
            'adp': test_dataset_adp,
            'pdp': test_dataset_pdp,
            'app': test_dataset_app,
            'adpp': test_dataset_adpp
        })


    def create_test_set(self, data, model, tokenizer, metric):
        prompts = []
        metrics = []
        opts = [] 
        unopts = []
        specs = []
        testbenches = []
        problems = []
        descr = []
        headers = []
        opt_synth_metrics_area = []
        opt_synth_metrics_delay = []
        opt_synth_metrics_power = []
        
        unopt_synth_metrics_area = []
        unopt_synth_metrics_delay = []
        unopt_synth_metrics_power = []

        if metric == "adp": 
            metric_redefined = "area and delay"
        elif metric == "pdp":
            metric_redefined = "power and delay"
        elif metric == "app":
            metric_redefined = "area and power"
        elif metric == "adpp":
            metric_redefined = "area, delay, and power"
        else:
            metric_redefined = metric
        
        for problem, rec in iter_problem_records(data):
            prompt = rec["prompt"]
            unopt  = rec["unopt"]
            tb     = rec["testbench"]
            header = rec["header"]

            specs.append(prompt)

            if self.p == 1 or self.p == 3:
                user_prompt = self.USER_INSTRUCTION(
                    metric=metric_redefined,
                    problem=prompt,
                    unopt=unopt
                )
            else:
                user_prompt = self.USER_INSTRUCTION(
                    metric=metric_redefined,
                    problem=prompt,
                    header=header
                )

            full_prompt = model.generate_chat_template(
                system_prompt=self.SYS_PROMPT(metric=metric_redefined),
                user_prompt=user_prompt,
                tokenizer=tokenizer if tokenizer else model.tokenizer
            )

            prompts.append(full_prompt)
            unopts.append(unopt)
            testbenches.append(tb)
            problems.append(problem)
            descr.append(prompt)
            headers.append(header)

            synth_metrics = rec.get("synth_metrics", {})
            opt_area_sm  = synth_metrics.get("opt_area", {})
            opt_delay_sm = synth_metrics.get("opt_delay", {})
            opt_power_sm = synth_metrics.get("opt_power", {})
            unopt_sm = synth_metrics.get("unopt", {})

            opt_synth_metrics_area.append(opt_area_sm["area"])
            opt_synth_metrics_delay.append(opt_delay_sm["delay"])
            opt_synth_metrics_power.append(opt_power_sm["power"])
            
            unopt_synth_metrics_area.append(unopt_sm["area"])
            unopt_synth_metrics_delay.append(unopt_sm["delay"])
            unopt_synth_metrics_power.append(unopt_sm["power"])
            
            # TODO: remove me 
            opts.append(rec.get("opt_area", "")) 

        test_dataset = Dataset.from_dict({
            "prompts": prompts, 
            "opt": opts,
            "unopt": unopts, 
            "specs": specs, 
            "testbenches": testbenches,
            "problems": problems,
            "descr": descr,
            "headers": headers,
            "opt_synth_metrics_area": opt_synth_metrics_area,
            "opt_synth_metrics_delay": opt_synth_metrics_delay,
            "opt_synth_metrics_power": opt_synth_metrics_power,
            "unopt_synth_metrics_area": unopt_synth_metrics_area,
            "unopt_synth_metrics_delay": unopt_synth_metrics_delay,
            "unopt_synth_metrics_power": unopt_synth_metrics_power
        })

        return test_dataset 



def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--model', type=str, help="Model name: mistral, llama3.1:8b, mixtral, gpt3.5", required=False, default="gpt-3.5-turbo")
    parser.add_argument('--eval', type=str, help="Path to evaluation set", default="./core/data/problems_yosys_sky130.json")
    args = parser.parse_args()

    model_name = args.model 
    eval = args.eval

    access_token = os.getenv('HF_ACCESS_TOKEN')
    login(token=access_token)


    batch_size = 1
    logger = get_logger('eval.log')

    access_token = os.getenv('HF_ACCESS_TOKEN')
    login(token=access_token)

    model = get_model(model_name)

    instruct_dataset = EvalDataset(
        json_path=None, 
        model=model,
    )    

    for i in tqdm.tqdm(range(0, len(instruct_dataset.dataset), batch_size)):
        batch = instruct_dataset.dataset['area'][i:i + batch_size]
        prompts = batch['prompts']

    logger.info(f"MAGENTA: Test Prompt: {instruct_dataset.dataset['area']['prompts'][0]}")
    logger.info(f"GREEN: Test Output: {instruct_dataset.dataset['area']['opt'][0]}")
    logger.info(f"GREEN: Test Output: {instruct_dataset.dataset['area']['unopt'][0]}")

  


if __name__ == '__main__':
    main()