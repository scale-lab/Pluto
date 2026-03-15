# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
"""Reports eff@k and pass@k metrics on the evaluation set
"""
import re
import os
import sys
import json
import tqdm
import argparse
import tempfile
import torch
import pandas as pd
from datetime import datetime
from torch.utils.data import DataLoader
import torch.distributed as dist

from core.eval.prompt import SYS_PROMPT_P1, USER_INSTRUCTION_P1, USER_INSTRUCTION_P2, SYS_PROMPT_P2, USER_INSTRUCTION_P3, SYS_PROMPT_P3
from core.eval.model import get_model, HFModel
from core.eval.metrics import compute_eff_at_k, compute_pass_at_k
from core.utils import get_logger, write_answers, write_ground_truth, write_text_answers
from core.eval.dataset import EvalDataset, HFDatasetWrapper
from core.eval.utils import rename_top_module_to_op_model, plot_eff_pass_each_k, write_json

# os.environ["NCCL_TIMEOUT"] = "1800"
# os.environ["NCCL_DEBUG"] = "INFO"
# os.environ["TORCH_DISTRIBUTED_DEBUG"] = "DETAIL"


def _extract_verilog(answers: list[str],  num_samples: int, p: int):
    batched_verilog_modules = []
    total_samples = len(answers)
    for b in range(0, total_samples, num_samples):
        verilog_modules = []
        for i in range(b, min(b + num_samples, total_samples)):
            sample = answers[i]
            verilog = None
                        
            sample = re.sub(r'\s*endmodule', r'\nendmodule\n\n', sample)
            match = re.search(r"CODE BEGIN\s*(.*?)\s*CODE END", sample, re.DOTALL)
            if match:
                verilog = match.group(1).strip()

            if not verilog:
                matches = re.findall(
                    r"```verilog\s*\n(.*?)\n```",
                    sample,
                    flags=re.DOTALL | re.IGNORECASE,
                )

                if matches:
                    if p == 1 and len(matches) > 1: 
                        verilog = matches[-1].strip()
                    elif p == 3 and len(matches) > 1: 
                        verilog = matches[-1].strip()
                    elif p == 2: 
                        verilog = matches[-1].strip()
                    else:
                        verilog = None 

            if not verilog:
                last = None
                opt_model = None 
                opt_model_idx = 0
                module_pat = re.compile(r"(?ms)^[ \t]*module\b(?:(?!^[ \t]*module\b)[\s\S])*?^[ \t]*endmodule\b")
                for i, verilog_module in enumerate(module_pat.finditer(sample)):
                    if "opt_model" in verilog_module.group(0).strip() or "opt\_model" in verilog_module.group(0).strip():
                        opt_model = verilog_module.group(0).strip()
                        opt_model_idx = i
                    last = verilog_module.group(0).strip()

                if last and ("opt_model" in last or "opt\_model" in last):
                    verilog = last
                elif p == 2:
                    if opt_model: 
                        verilog = opt_model
                    else:
                        verilog = last 
                elif p == 1 and opt_model_idx != 0:
                    verilog = opt_model
                elif p == 3 and opt_model_idx != 0:
                    verilog = opt_model

            if not verilog:
                verilog = sample.strip()

            verilog_modules.append(verilog)
        batched_verilog_modules.append(verilog_modules)

    return batched_verilog_modules



class Evaluator:

    def __init__(self, liberty, tool, output_dir, p=1, batch_size=8) -> None:
        self.liberty = liberty
        self.tool = tool
        self.output_dir = output_dir
        self.p = p

        if p == 1:
            self.SYS_PROMPT = SYS_PROMPT_P1
            self.USER_INSTRUCTION = USER_INSTRUCTION_P1
        elif p == 3:
            self.SYS_PROMPT = SYS_PROMPT_P3
            self.USER_INSTRUCTION = USER_INSTRUCTION_P3
        else:
            self.SYS_PROMPT = SYS_PROMPT_P2
            self.USER_INSTRUCTION = USER_INSTRUCTION_P2

        self.output_dir = output_dir
        self.results_dir = os.path.join(output_dir, "results")
        self.batch_size = batch_size

        os.makedirs(self.results_dir, exist_ok=True)


    def run_inference_only(
        self,
        dataloader,
        model,
        num_samples: int,
        temperature: float,
        logger,
        output_format: str = "both",
        filename_prefix: str = "inference_only",
    ):
        ts = datetime.now().strftime("%Y%m%d_%H%M%S")
        base = os.path.join(self.results_dir, f"{filename_prefix}_{ts}")
        jsonl_path = base + ".jsonl"
        progress_path = base + ".progress.json"
        final_json_path = base + ".json"

        # open JSONL in line-buffered mode
        os.makedirs(self.results_dir, exist_ok=True)
        f = open(jsonl_path, "w", buffering=1)  # line-buffered

        def write_progress(count: int):
            # atomic update of sidecar progress file
            payload = {"count": count, "jsonl": jsonl_path}
            dir_name = os.path.dirname(progress_path)
            os.makedirs(dir_name, exist_ok=True)
            with tempfile.NamedTemporaryFile("w", dir=dir_name, delete=False) as tmp:
                json.dump(payload, tmp, indent=2)
                tmp.flush()
                os.fsync(tmp.fileno())
                tmp_name = tmp.name
            os.replace(tmp_name, progress_path)

        total = 0

        try:
            for batch in dataloader:
                problems = batch["problems"]
                logger.info(f"CYAN: Running (inference-only) Problems {problems}")

                answers = model.message_batch(
                    prompts=batch["prompts"],
                    temperature=temperature,
                    num_samples=num_samples,
                )

                # Regroup raw answers per problem
                per_problem_answers = []
                for b in range(0, len(answers), num_samples):
                    per_problem_answers.append(answers[b:b + num_samples])

                # Save raw text blobs for debugging (unchanged behavior)
                write_text_answers(
                    tmp_dir=self.output_dir,
                    problems=problems,
                    answers=answers,
                    metric="inference_only",
                    num_samples=num_samples,
                )

                # Extract verilog (optional but helpful)
                logger.info("YELLOW: Extracting Verilog (inference-only)")
                batched_verilog_modules = _extract_verilog(
                    answers=answers, num_samples=num_samples, p=self.p
                )

                # Stream each problem as one JSONL line
                for j, problem in enumerate(problems):
                    rec = {
                        "problem": problem,
                        "answers": per_problem_answers[j],
                        "extracted_verilog": batched_verilog_modules[j],
                    }
                    line = json.dumps(rec, separators=(",", ":"))
                    f.write(line + "\n")
                    f.flush()
                    os.fsync(f.fileno())
                    total += 1
                    write_progress(total)

        finally:
            try:
                f.close()
            except Exception:
                pass  # best effort; JSONL is already flushed per-record

        # Optionally finalize to a JSON array
        if output_format in ("json", "both"):
            self._finalize_jsonl_to_json(jsonl_path, final_json_path)
            logger.info(f"✔ Final JSON saved to {final_json_path}")

        logger.info(f"✔ Inference-only JSONL saved to {jsonl_path}")
        logger.info(f"Progress file: {progress_path}")
        return {
            "count": total,
            "jsonl": jsonl_path,
            "json": final_json_path if output_format in ("json", "both") else None,
            "progress": progress_path,
        }

    def evaluate_answers(self, metric, answers, problems, opts, unopts, testbenches,opt_synth_metrics_area, opt_synth_metrics_delay, opt_synth_metrics_power, unopt_synth_metrics_area, unopt_synth_metrics_delay, unopt_synth_metrics_power , num_samples, k_list, alpha, upper_bound, logger): 
        pass_at_k_by_problem = []
        eff_at_k_by_problem = []
        num_problems_seen = 0
        
        avg_pass_at_k = [0.0] * len(k_list)
        avg_eff_at_k = []
        for _ in k_list:
            avg_eff_at_k.append(
                {"area": 0, "delay": 0, "power": 0, "adp": 0, "pdp": 0, "app": 0, "adpp": 0}
            )

        logger.info(f"CYAN: Running Problems {problems}")

        batched_verilog_modules = _extract_verilog(
            answers=answers, num_samples=num_samples, p=self.p
        )
        logger.info(f"CYAN: Extracted {len(batched_verilog_modules)} Verilog")

        for j, modules in enumerate(batched_verilog_modules):
            if any(module is None for module in modules):
                logger.info(
                    f"RED: Failed to extract verilog from {batched_verilog_modules[j]}"
                )
                pass_at_k_by_problem.append(
                    {"problem": problems[j], "pass@k": [0.0]}
                )
                eff_at_k_by_problem.append({"problem": problems[j], "eff@k": [0.0]})
                continue

        for j, modules in enumerate(batched_verilog_modules):
            if any(module is None for module in modules):
                logger.info(
                    f"RED: Failed to extract verilog from {batched_verilog_modules[j]}"
                )
                pass_at_k_by_problem.append(
                    {"problem": problems[j], "pass@k": [0.0]}
                )
                eff_at_k_by_problem.append({"problem": problems[j], "eff@k": [0.0]})
                continue

        for j in range(len(problems)):
            num_problems_seen += 1
            logger.info(
                f"YELLOW: Problem {problems[j]}, {j}, {len(batched_verilog_modules)}"
            )

            verilog_files = write_answers(
                tmp_dir=self.output_dir,
                problem=problems[j],
                metric=metric,
                answers=batched_verilog_modules[j],
            )

            for file in verilog_files:
                rename_top_module_to_op_model(file)

                opt_files = write_ground_truth(
                    tmp_dir=self.output_dir,
                    problem=problems[j],
                    ground_truth=[opts[j]],
                )

                testbench_file_path = os.path.join(
                    self.output_dir, f"{problems[j]}_tb.v"
                )
                with open(testbench_file_path, "w") as f:
                    f.write(testbenches[j])

                unopt_file_path = os.path.join(
                    self.output_dir, f"{problems[j]}_unopt.v"
                )
                with open(unopt_file_path, "w") as f:
                    f.write(unopts[j])

                pass_at_k_list = compute_pass_at_k(
                    answers=[verilog_files],
                    ground_truth=[unopt_file_path],
                    testbench=[testbench_file_path],
                    k_list=k_list,
                )

                opt_synth_metrics = {
                    "area": opt_synth_metrics_area[j],
                    "delay": opt_synth_metrics_delay[j],
                    "total_power":  opt_synth_metrics_power[j],
                    "area_unopt": unopt_synth_metrics_area[j],
                    "delay_unopt": unopt_synth_metrics_delay[j],
                    "total_power_unopt": unopt_synth_metrics_power[j],
                }

                eff_at_k_list = compute_eff_at_k(
                    answers=[verilog_files],
                    ground_truth=opt_files,
                    unopt=[unopt_file_path],
                    ground_truth_metrics=opt_synth_metrics,
                    testbench=[testbench_file_path],
                    liberty=self.liberty,
                    tool=self.tool,
                    k_list=k_list,
                    alpha=alpha,
                    upper_bound=upper_bound
                )

                pass_at_k_by_problem.append(
                    {"problem": problems[j], "pass@k": pass_at_k_list}
                )

                eff_at_k_by_problem.append(
                    {"problem": problems[j], "eff@k": eff_at_k_list}
                )

                for idx, k_val in enumerate(k_list):
                    avg_pass_at_k[idx] += pass_at_k_list[idx]
                    avg_eff_at_k[idx][metric] += eff_at_k_list[idx][metric]
                    logger.info(
                        f"YELLOW: Problem {problems[j]}, pass@{k_val} {pass_at_k_list[idx]}, eff@{k_val}-{metric} {eff_at_k_list[idx][metric]}"
                    ) 
        return pass_at_k_by_problem, eff_at_k_by_problem

    def evaluate_json(self, json_path, k_list, alpha, upper_bound, logger):
        all_pass_at_k_by_problem = []
        all_eff_at_k_by_problem = []
        num_problems_seen = 0

        with open(json_path, "r", encoding="utf-8") as f:
            
            for _, line in enumerate(f, start=1):
                line = line.strip()
                record = json.loads(line)

                pass_at_k_by_problem, eff_at_k_by_problem = self.evaluate_answers(
                    answers=record["answers"],
                    problems=record["problems"],
                    opts=record["opt"],
                    unopts=record["unopt"],
                    testbenches=record["testbench"],
                    opt_synth_metrics_area=record["opt_synth_metrics_area"],
                    opt_synth_metrics_delay=record["opt_synth_metrics_delay"],
                    opt_synth_metrics_power=record["opt_synth_metrics_power"],  
                    unopt_synth_metrics_area=record["unopt_synth_metrics_area"],    
                    unopt_synth_metrics_delay=record["unopt_synth_metrics_delay"],
                    unopt_synth_metrics_power=record["unopt_synth_metrics_power"],
                    num_samples=record["num_samples"],
                    metric=record["metric"],
                    alpha=alpha,
                    upper_bound=upper_bound,
                    logger=logger,
                    k_list=k_list
                )

                all_pass_at_k_by_problem.extend(pass_at_k_by_problem)
                all_eff_at_k_by_problem.extend(eff_at_k_by_problem)

        return all_pass_at_k_by_problem, all_eff_at_k_by_problem, record["metric"], record["metric"]


    def evaluate(
        self,
        dataloader: EvalDataset,
        metric: str,
        model: HFModel,
        num_samples: int,
        k_list: list,
        alpha: float,
        upper_bound: str,
        temperature: float,
        logger,
        output_dir
    ):
        results_for_csv = []

        avg_pass_at_k = [0.0] * len(k_list)
        avg_eff_at_k = []
        for _ in k_list:
            avg_eff_at_k.append(
                {"area": 0, "delay": 0, "power": 0, "adp": 0, "pdp": 0, "app": 0, "adpp": 0}
            )

        pass_at_k_by_problem = []
        eff_at_k_by_problem = []
        num_problems_seen = 0

        output_path = os.path.join(output_dir, "answers.jsonl")

        for batch in dataloader:
            problems = batch["problems"]
            logger.info(f"CYAN: Running Problems {problems}")

            answers = model.message_batch(
                prompts=batch["prompts"],
                temperature=temperature,
                num_samples=num_samples,
            )
            # print("** Example prompt:", batch["prompts"])
            write_text_answers(
                tmp_dir=self.output_dir,
                problems=problems,
                answers=answers,
                metric=metric,
                num_samples=num_samples,
            )

            # dump answers to json file 
            with open(output_path, "a", encoding="utf-8") as f:
                record = {
                    "problems": problems,
                    "unopt": batch["unopt"],
                    "opt": batch["opt"],
                    "testbench": batch["testbenches"],
                    "opt_synth_metrics_area": batch["opt_synth_metrics_area"].tolist(),
                    "opt_synth_metrics_delay": batch["opt_synth_metrics_delay"].tolist(),
                    "opt_synth_metrics_power": batch["opt_synth_metrics_power"].tolist(),
                    "unopt_synth_metrics_area": batch["unopt_synth_metrics_area"].tolist(),
                    "unopt_synth_metrics_delay": batch["unopt_synth_metrics_delay"].tolist(),
                    "unopt_synth_metrics_power": batch["unopt_synth_metrics_power"].tolist(),
                    "answers": answers,
                    "metric": metric,
                    "p": self.p,
                    "num_samples": num_samples
                }
                f.write(json.dumps(record) + "\n")

            logger.info("YELLOW: Extracting Verilog")
            batched_verilog_modules = _extract_verilog(
                answers=answers, num_samples=num_samples, p=self.p
            )
            logger.info(f"CYAN: Extracted {len(batched_verilog_modules)} Verilog")

            for j, modules in enumerate(batched_verilog_modules):
                if any(module is None for module in modules):
                    logger.info(
                        f"RED: Failed to extract verilog from {batched_verilog_modules[j]}"
                    )
                    pass_at_k_by_problem.append(
                        {"problem": problems[j], "pass@k": [0.0]}
                    )
                    eff_at_k_by_problem.append({"problem": problems[j], "eff@k": [0.0]})
                    continue

            for j in range(len(problems)):
                num_problems_seen += 1
                logger.info(
                    f"YELLOW: Problem {problems[j]}, {j}, {len(batched_verilog_modules)}"
                )

                verilog_files = write_answers(
                    tmp_dir=self.output_dir,
                    problem=problems[j],
                    metric=metric,
                    answers=batched_verilog_modules[j],
                )

                for file in verilog_files:
                    rename_top_module_to_op_model(file)

                opt_files = write_ground_truth(
                    tmp_dir=self.output_dir,
                    problem=problems[j],
                    ground_truth=[batch["opt"][j]],
                )

                testbench_file_path = os.path.join(
                    self.output_dir, f"{problems[j]}_tb.v"
                )
                with open(testbench_file_path, "w") as f:
                    f.write(batch["testbenches"][j])

                unopt_file_path = os.path.join(
                    self.output_dir, f"{problems[j]}_unopt.v"
                )
                with open(unopt_file_path, "w") as f:
                    f.write(batch["unopt"][j])

                pass_at_k_list = compute_pass_at_k(
                    answers=[verilog_files],
                    ground_truth=[unopt_file_path],
                    testbench=[testbench_file_path],
                    k_list=k_list,
                )

                opt_synth_metrics = {
                    "area": batch["opt_synth_metrics_area"][j],
                    "delay": batch["opt_synth_metrics_delay"][j],
                    "total_power":  batch["opt_synth_metrics_power"][j],
                    "area_unopt": batch["unopt_synth_metrics_area"][j],
                    "delay_unopt": batch["unopt_synth_metrics_delay"][j],
                    "total_power_unopt": batch["unopt_synth_metrics_power"][j],
                }
                eff_at_k_list = compute_eff_at_k(
                    answers=[verilog_files],
                    ground_truth=opt_files,
                    unopt=[unopt_file_path],
                    ground_truth_metrics=opt_synth_metrics,
                    testbench=[testbench_file_path],
                    liberty=self.liberty,
                    tool=self.tool,
                    k_list=k_list,
                    alpha=alpha,
                    upper_bound=upper_bound
                )

                pass_at_k_by_problem.append(
                    {"problem": problems[j], "pass@k": pass_at_k_list}
                )

                eff_at_k_by_problem.append(
                    {"problem": problems[j], "eff@k": eff_at_k_list}
                )

                for idx, k_val in enumerate(k_list):
                    avg_pass_at_k[idx] += pass_at_k_list[idx]
                    avg_eff_at_k[idx][metric] += eff_at_k_list[idx][metric]
                    logger.info(
                        f"YELLOW: Problem {problems[j]}, pass@{k_val} {pass_at_k_list[idx]}, eff@{k_val}-{metric} {eff_at_k_list[idx][metric]}"
                    )

                results_for_csv.append(
                    {
                        "problem": problems[j],
                        "metric": metric,
                        "pass@1": pass_at_k_list[0],
                        "eff@1": eff_at_k_list[0][metric],
                        "pass@10": pass_at_k_list[1],
                        "eff@10": eff_at_k_list[1][metric],
                        "pass@20": pass_at_k_list[2],
                        "eff@20": eff_at_k_list[2][metric],
                    }
                )

        total_problems = num_problems_seen
        avg_pass_at_k = [val / total_problems for val in avg_pass_at_k]
        for idx in range(len(k_list)):
            avg_eff_at_k[idx][metric] = avg_eff_at_k[idx][metric] / total_problems

        df = pd.DataFrame(results_for_csv)
        csv_path = os.path.join(self.results_dir, f"results_{metric}.csv")
        df.to_csv(csv_path, index=False)
        logger.info(f"Saved results table to {csv_path}")

        result = {
            "pass_at_k": avg_pass_at_k,
            "eff_at_k": avg_eff_at_k,
            "pass_at_k_by_problem": pass_at_k_by_problem,
            "eff_at_k_by_problem": eff_at_k_by_problem,
        }

        return result


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--model",
        type=str,
        help="Model name: mistral, llama3.1:8b, mixtral, gpt3.5",
        required=False,
        default="gpt-3.5-turbo",
    )
    parser.add_argument(
        "--liberty",
        type=str,
        help="Liberty file to use for synthesis",
        default="sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib",
    )
    parser.add_argument(
        "--tool", type=str, help="Synthesis Tool (yosys/genus)", default="yosys"
    )
    parser.add_argument(
        "--eval",
        type=str,
        help="Path to evaluation set json -- if not specified the dataset is pulled from huggingface",
        default=None,
    )
    parser.add_argument(
        "--output_dir", type=str, help="Path to output directory", default="./output-eval"
    )
    parser.add_argument(
        "--num_samples", type=int, help="number of samples to generate (n)", default=10
    )
    parser.add_argument("--batch_size", type=int, help="Batch Size", default=8)
    parser.add_argument("--k", type=list, help="K values", default=[1, 5, 10])
    parser.add_argument("--alpha", type=float, help="alpha value for computing eff@k", default=5)
    parser.add_argument("--upper_bound", type=str, help="Upper bound: unopt/opt", default="opt")
    parser.add_argument("--answers", type=str, help="Path to answers json to evalue", default=None)
    parser.add_argument(
        "--p",
        type=int,
        help="Problem Formulation: 1. unopt-RTL-to-opt-RTL, 2. Desc.-to-opt-RTL, 3. unopt-RTL-to-opt-RTL with optimization strategies",
        default=1,
    )
    parser.add_argument(
        "--metrics",
        type=str,
        nargs="+",
        help="Metrics",
        default=["area", "delay", "power", "adp", "pdp", "app","adpp"]
    )    
    parser.add_argument("--lora", type=str, help="Path to Lora weights", default=None)
    
    args = parser.parse_args()

    model_name = args.model
    eval = args.eval
    liberty = args.liberty
    k = args.k
    alpha = args.alpha
    upper_bound = args.upper_bound
    answers = args.answers
    num_samples = args.num_samples
    batch_size = args.batch_size
    tool = args.tool
    output_dir = args.output_dir
    metrics = args.metrics
    p = args.p
    lora = args.lora

    output_dir = os.path.join(output_dir, model_name)
    os.makedirs(output_dir, exist_ok=True)

    pdk_root = os.getenv("PDK_ROOT")
    liberty = os.path.join(pdk_root, liberty)

    logger = get_logger(f"eval_{model_name}.log")
    logger.info(f"CYAN: Model, {model_name}")

    base_dir = os.path.join(output_dir, model_name)
    os.makedirs(base_dir, exist_ok=True)

    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    output_dir = os.path.join(base_dir, f"problem_{p}_{timestamp}")
    os.makedirs(output_dir, exist_ok=True)

    evaluator = Evaluator(
        liberty=liberty, tool=tool, output_dir=output_dir, p=p, batch_size=batch_size
    )

    if answers:
        all_pass_at_k_by_problem, all_eff_at_k_by_problem, metric, p = evaluator.evaluate_json(
            json_path=answers,
            k_list=k,
            alpha=alpha,
            upper_bound=upper_bound,
            logger=logger
        ) 
        write_json(
            n=num_samples,
            k_list=k,
            pass_at_k_by_problem=all_pass_at_k_by_problem,
            eff_at_k_by_problem=all_eff_at_k_by_problem,
            metric=metric,
            save_path=os.path.join(evaluator.results_dir, f"metrics_{metric}_problem_{p}_{alpha}_{upper_bound}.json"),
        )
    else: 
        if lora: 
            model = get_model(
                model_name, 
                load_model=True,
                lora_path=lora, 
                merge_lora=True
            )
        else: 
            model = get_model(model_name)

        eval_dataset = EvalDataset(json_path=eval, model=model, p=p)
        for metric in metrics:
            wrapped_dataset = HFDatasetWrapper(eval_dataset.dataset[metric])
            dataloader = DataLoader(wrapped_dataset, batch_size=batch_size, num_workers=0)

            result = evaluator.evaluate(
                dataloader=dataloader,
                model=model,
                metric=metric,
                num_samples=num_samples,
                k_list=k,
                alpha=alpha,
                upper_bound=upper_bound,
                temperature=0.4,
                logger=logger,
                output_dir=output_dir
            )
            
            plot_eff_pass_each_k(
                result["pass_at_k_by_problem"], result["eff_at_k_by_problem"], metric=metric,
                k_list=k,
                save_dir=evaluator.results_dir,
                prefix=f"{metric}_eff_pass",
                autoscale_ylim=False  # lets values exceed 1 if they do
            )
            
            write_json(
                n=num_samples,
                k_list=k,
                pass_at_k_by_problem=result["pass_at_k_by_problem"],
                eff_at_k_by_problem=result["eff_at_k_by_problem"],
                metric=metric,
                save_path=os.path.join(evaluator.results_dir, f"metrics_{metric}_problem_{p}.json"),
            )

            for i, k_val in enumerate(k):
                logger.info(
                    f"YELLOW: Overall pass@{k_val} [{metric}] {result['pass_at_k'][i]}, eff@{k_val} {result['eff_at_k'][i][metric]}"
                )

        logger.info("✔ Evaluation completed.")
        sys.exit(0)


if __name__ == "__main__":
    main()