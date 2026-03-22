
import re
import os
import sys
import json
import tqdm
import argparse

from datetime import datetime
from torch.utils.data import DataLoader

from core.baseline.graph import Runner 
from core.utils import get_logger
from core.eval.evaluator import Evaluator
from core.eval.dataset import EvalDataset, HFDatasetWrapper
from core.eval.metrics import compute_eff_at_k, compute_pass_at_k
from core.eval.model import get_model, HFModel
from core.eval.utils import write_json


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
    parser.add_argument("--batch_size", type=int, help="Batch Size", default=1)
    parser.add_argument("--k", type=list, help="K values", default=[1, 5, 10])
    parser.add_argument("--alpha", type=float, help="alpha value for computing eff@k", default=5)
    parser.add_argument("--max_iters", type=int, help="Maximum iterations for the runner", default=10)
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
    max_iters = args.max_iters
    upper_bound = args.upper_bound
    answers = args.answers
    num_samples = args.num_samples
    batch_size = args.batch_size
    tool = args.tool
    output_dir = args.output_dir
    metrics = args.metrics
    p = args.p
    lora_path = args.lora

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

    model = get_model(
        name=model_name, 
        load_model=True,
        lora_path=lora_path
    )

    runner = Runner()

    eval_dataset = EvalDataset(json_path=eval, model=model, p=p)

    for metric in metrics:
        wrapped_dataset = HFDatasetWrapper(eval_dataset.dataset[metric])
        dataloader = DataLoader(wrapped_dataset, batch_size=batch_size, num_workers=0)
        output_path = os.path.join(output_dir, f"answers_{metric}.jsonl")

        for batch in dataloader:
            state = {
                "problem": batch["specs"][0],
                "header": batch["headers"][0],
                "module_name": "opt_model",
                "metric": metric,
                "liberty_path": liberty,
                "unopt_verilog": batch["unopt"][0],
                "current_verilog": batch["unopt"][0],
                "testbench": batch["testbenches"][0],
                "max_iterations": max_iters,
                "model": model,
                "p": p,
                "num_samples": num_samples  
            }
            output = runner.forward(state)

            answers = [output.get("best_verilog", output.get("current_verilog", ""))]
            # best_verilog = output.get("best_verilog", output.get("current_verilog", ""))
            # rewritten_candidates = output.get("rewritten_code_candidates", [])

            # answers = []
            # seen = set()

            # def add_candidate(code):
            #     if isinstance(code, str) and code.strip() and code not in seen:
            #         answers.append(code)
            #         seen.add(code)

            # add_candidate(best_verilog)

            # for code in rewritten_candidates:
            #     if len(answers) >= num_samples:
            #         break
            #     add_candidate(code)

            # if len(answers) < num_samples:
            #     for code in output.get("initial_candidate_codes", []):
            #         if len(answers) >= num_samples:
            #             break
            #         add_candidate(code)

            with open(output_path, "a", encoding="utf-8") as f:
                record = {
                    "problems": batch["problems"],
                    "headers": batch["headers"],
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
                    "p": p,
                    "num_samples": num_samples
                }
                f.write(json.dumps(record) + "\n")
    
        all_pass_at_k_by_problem, all_eff_at_k_by_problem, metric, p = evaluator.evaluate_json(
            json_path=output_path,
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
            save_path=os.path.join(evaluator.results_dir, f"metrics_{metric}_problem_{p}.json"),
        )






if __name__ == '__main__':
    main()
