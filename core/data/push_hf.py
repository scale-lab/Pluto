# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
"""Push Json Dataset to huggingface
"""
import os 

from huggingface_hub import login
from huggingface_hub import upload_folder
from huggingface_hub import HfApi
from datasets import load_dataset


def main():
    access_token = os.getenv('HF_ACCESS_TOKEN')
    login(token=access_token)

    api = HfApi(token=access_token)
    api.upload_file(
        path_or_fileobj="core/data/problemstb0.2.jsonl",   
        path_in_repo="problemstb0.2.json",           
        repo_id="scale-lab/Pluto",
        repo_type="dataset"
    )

    dataset = load_dataset("scale-lab/Pluto", token=access_token)
    print(len(dataset))
    print(dataset)

if __name__ == '__main__':
    main()