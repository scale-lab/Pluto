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


class HFDatasetWrapper(TorchDataset):
    def __init__(self, hf_dataset):
        self.hf_dataset = hf_dataset

    def __len__(self):
        return len(self.hf_dataset)

    def __getitem__(self, idx):
        return {k: self.hf_dataset[k][idx] for k in self.hf_dataset.column_names}
    

class EvalDataset:

    def __init__(self, json_path, model, p=1, tokenizer=None) -> None:
        data = read_json_file(json_path)
        self.p = p 

        if p == 1: 
            self.SYS_PROMPT = SYS_PROMPT_P1
            self.USER_INSTRUCTION = USER_INSTRUCTION_P1
        if p == 3: 
            self.SYS_PROMPT = SYS_PROMPT_P3
            self.USER_INSTRUCTION = USER_INSTRUCTION_P3
        else:
            self.SYS_PROMPT = SYS_PROMPT_P2 
            self.USER_INSTRUCTION = USER_INSTRUCTION_P2

        test_dataset_area = self.create_test_set(data, model, tokenizer, metric='area')
        test_dataset_delay = self.create_test_set(data, model, tokenizer, metric='delay')
        test_dataset_power = self.create_test_set(data, model, tokenizer, metric='power')

        self.dataset = DatasetDict({
            'area': test_dataset_area,
            'delay': test_dataset_delay,
            'power': test_dataset_power,
        })


    def create_test_set(self, data, model, tokenizer, metric):
        prompts = []
        metrics = []
        opts = [] 
        unopts = []
        testbenches = []
        problems = []
        descr = []
        headers = []
        opt_synth_metrics_area = []
        opt_synth_metrics_delay = []
        opt_synth_metrics_power = []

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

        for problem in data.keys(): 
            if self.p == 1 or self.p == 3: 
                user_prompt = self.USER_INSTRUCTION(metric=metric_redefined, problem=data[problem]["prompt"], unopt=data[problem]["unopt"])
            else: 
                user_prompt = self.USER_INSTRUCTION(metric=metric_redefined, problem=data[problem]["prompt"], header=data[problem]["header"])

            full_prompt = model.generate_chat_template(
                system_prompt=self.SYS_PROMPT(metric=metric_redefined), 
                user_prompt=user_prompt, 
                tokenizer=tokenizer if tokenizer else model.tokenizer
            )

            prompts.append(full_prompt)
            unopts.append(data[problem]["unopt"])
            testbenches.append(data[problem]["testbench"])
            problems.append(problem)
            descr.append(data[problem]["prompt"])
            headers.append(data[problem]["header"])

            opt_synth_metrics_area.append(data[problem]["synth_metrics"]["opt_area"]["area"])
            opt_synth_metrics_delay.append(data[problem]["synth_metrics"]["opt_delay"]["delay"])
            opt_synth_metrics_power.append(data[problem]["synth_metrics"]["opt_power"]["total_power"])

            if metric == "area": 
                opts.append(data[problem]["opt_area"])
                # opt_synth_metrics.append(data[problem]["synth_metrics"]["opt_area"])
            elif metric == "delay":
                opts.append(data[problem]["opt_delay"])
                # opt_synth_metrics.append(data[problem]["synth_metrics"]["opt_delay"])
            elif metric == "power":
                opts.append(data[problem]["opt_power"])
                # opt_synth_metrics.append(data[problem]["synth_metrics"]["opt_power"])
            else:
                opts.append(data[problem]["opt_area"])
                print("[ERROR] Invalid metric: ", metric)
                # sys.exit(0)

        test_dataset = Dataset.from_dict({
            "prompts": prompts, 
            "opt": opts,
            "unopt": unopts, 
            "testbenches": testbenches,
            "problems": problems,
            "descr": descr,
            "headers": headers,
            "opt_synth_metrics_area": opt_synth_metrics_area,
            "opt_synth_metrics_delay": opt_synth_metrics_delay,
            "opt_synth_metrics_power": opt_synth_metrics_power
        })

        return test_dataset 



def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--model', type=str, help="Model name: mistral, llama3.1:8b, mixtral, gpt3.5", required=False, default="gpt-3.5-turbo")
    parser.add_argument('--eval', type=str, help="Path to evaluation set", default="./core/evaluation_set/problemstb.json")
    args = parser.parse_args()

    model_name = args.model 
    eval = args.eval

    batch_size = 1
    logger = get_logger('eval.log')

    access_token = os.getenv('HF_ACCESS_TOKEN')
    login(token=access_token)

    model = get_model(model_name)

    instruct_dataset = EvalDataset(
        json_path=eval, 
        metric="area",
        model=model,
    )    

    for i in tqdm.tqdm(range(0, len(instruct_dataset.dataset), batch_size)):
        batch = instruct_dataset.dataset['area'][i:i + batch_size]
        prompts = batch['prompts']

    logger.info(f"MAGENTA: Test Prompt: {instruct_dataset.dataset['area']['prompts'][0]}")
    logger.info(f"YELLOW: Test Metric: {instruct_dataset.dataset['area']['metrics'][0]}")
    logger.info(f"GREEN: Test Output: {instruct_dataset.dataset['area']['opt'][0]}")

  


if __name__ == '__main__':
    main()