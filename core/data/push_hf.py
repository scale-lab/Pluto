# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
"""Push Json Dataset to huggingface
"""
import os 
import json

from huggingface_hub import login
from huggingface_hub import upload_folder
from huggingface_hub import HfApi
from datasets import load_dataset


def json_to_jsonl(json_path, jsonl_path):
    with open(json_path, "r") as f:
        data = json.load(f)

    with open(jsonl_path, "w") as out:
        if isinstance(data, list):
            for item in data:
                out.write(json.dumps(item) + "\n")

        elif isinstance(data, dict):
            for key, value in data.items():
                if isinstance(value, dict):
                    value = dict(value)
                    value["problem_id"] = key
                out.write(json.dumps(value) + "\n")

        else:
            raise ValueError(f"Unsupported JSON structure in {json_path}")


def main():
    access_token = os.getenv('HF_ACCESS_TOKEN')
    login(token=access_token)

    configs_dict = {
        "yosys-sky130": "./core/data/problems_yosys_sky130.json",
        "yosys-tsmc65": "./core/data/problems_yosys_tsmc65.json",
        "genus-sky130": "./core/data/problems_augmented_genus_sky130.json",
        "genus-tsmc65": "./core/data/problems_augmented_genus_tsmc65.json"
    }

    repo_id="scale-lab/Pluto"
    for cfg, json_path in configs_dict.items():
        jsonl_path = json_path.replace(".json", ".jsonl")

        json_to_jsonl(json_path, jsonl_path)

        ds = load_dataset(
            "json",
            data_files={"eval": jsonl_path},
        )
        ds.push_to_hub(repo_id, config_name=cfg)

    ds = load_dataset(
        "scale-lab/Pluto",
        name="yosys-sky130",
        split="eval"
    )
    print(ds)

    ds = load_dataset(
        "scale-lab/Pluto",
        name="yosys-tsmc65",
        split="eval"
    )
    print(ds)

    ds = load_dataset(
        "scale-lab/Pluto",
        name="genus-sky130",
        split="eval"
    )
    print(ds)

    ds = load_dataset(
        "scale-lab/Pluto",
        name="genus-tsmc65",
        split="eval"
    )
    print(ds)


if __name__ == '__main__':
    main()