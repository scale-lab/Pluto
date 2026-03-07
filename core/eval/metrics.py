# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
import os 
import json 
import time
import tempfile
import argparse
import numpy as np 

from concurrent.futures import ThreadPoolExecutor, ProcessPoolExecutor, as_completed
from functools import partial

from core.eval.lec import run_lec 
from core.eval.tb import run_testbench
from core.synth.synth import run_synth 
from core.utils import get_logger, write_answers, write_ground_truth


def estimator(n: int, c: int, k: int) -> float:
    """
    Calculates 1 - comb(n - c, k) / comb(n, k).
    """
    if n - c < k:
        return 1.0 
    return 1.0 - np.prod(1.0 - k / np.arange(n - c + 1, n + 1))


def eff_estimator(e: list, n: int, k: int):
    """
    Calculates 1 - 
    """
    lbd = [k / n]
    k_ = k - 1
    for r in range(n - 1, k_, -1):
        lbd.append(lbd[-1] * (1 - k_ / r))
    lbd = np.flip(lbd)
    e = np.sort(e)[k_ :]
    return (lbd * e).sum()


def count_correct_tb(
    samples,
    ground_truth,
    testbench
):
    num_correct = 0
    
    for sample in samples:
        correct = run_testbench(
            pred=sample,
            gold=ground_truth,
            testbench=testbench
        )
        num_correct += correct

    return num_correct


def count_correct(
    samples,
    ground_truth,
    testbench
):
    num_correct = 0
    for sample in samples: 
        correct = run_lec(
            pred=sample,
            gold=ground_truth,
            output_dir="./lec"
        ) 
        num_correct += correct
    
    return num_correct


def compute_pass_at_k(
    answers: list[list],
    ground_truth: list,
    testbench: list,
    k_list: list
):
    """
    Compute pass@k value; functional correctness only at different K values
    """

    avg_pass_at_k = [0] * len(k_list)
   
    num_problems = len(answers)
    for i, answer in enumerate(answers):
        num_samples = len(answer)
       
        num_correct = count_correct_tb(
            samples=answer,
            ground_truth=ground_truth[i],
            testbench=testbench[i]
        )

        for j, k in enumerate(k_list): 
            pass_at_k = estimator(
                n=num_samples,
                c=num_correct,
                k=k
            )

            avg_pass_at_k[j] += pass_at_k

    for i in range(len(k_list)): 
        avg_pass_at_k[i] = avg_pass_at_k[i] / num_problems
    
    return avg_pass_at_k


def _compute_one_problem(answer, gt, tb, k_list):
    """
    Returns a list[float] of pass@k for this single problem (one entry per k).
    """
    num_samples = len(answer)
    num_correct = count_correct_tb(samples=answer, ground_truth=gt, testbench=tb)

    # Compute pass@k for all ks for this problem
    out = []
    for k in k_list:
        out.append(estimator(n=num_samples, c=num_correct, k=k))
    return out

def compute_pass_at_k_parallel(
    answers: list[list],
    ground_truth: list,
    testbench: list,
    k_list: list,
    *,
    backend: str = "process",     # "process" for CPU-bound, "thread" for I/O/subprocess-heavy
    max_workers: int = os.cpu_count() ,
    chunksize: int = 1           
):
    """
    Parallel pass@k over problems. Returns list[float] (avg pass@k per k in k_list).
    """
    assert len(answers) == len(ground_truth) == len(testbench), "Mismatched lengths"
    num_problems = len(answers)
    if num_problems == 0:
        return [0.0 for _ in k_list]

    worker = partial(_compute_one_problem, k_list=k_list)
    Executor = ProcessPoolExecutor if backend == "process" else ThreadPoolExecutor

    sums = [0.0] * len(k_list)

    with Executor(max_workers=max_workers) as ex:
        if backend == "process":
            results_iter = ex.map(worker, answers, ground_truth, testbench, chunksize=chunksize)
        else:
            results_iter = ex.map(worker, answers, ground_truth, testbench)

        for per_problem in results_iter:
            for i, v in enumerate(per_problem):
                sums[i] += v

    return [s / num_problems for s in sums]


def get_max_eff(
    samples,
    ground_truth,
    unopt,  # gold ref for running testbenches
    testbench,
    liberty,
    tool,
    n,
    k_list,
    alpha,
    upper_bound,
    ground_truth_metrics = None
):
    
    max_eff_score_list = []
    for i in range(len(k_list)): 
        max_eff_score = {
            'area': 0,
            'delay': 0,
            'power': 0,
            'adp': 0,
            'app': 0,
            'pdp': 0,
            'adpp': 0
        }
        max_eff_score_list.append(max_eff_score)

    e_list = {
        'area': [],
        'delay': [],
        'power': [],
        'adp': [],
        'app': [],
        'pdp': [],
        'adpp': []
    }

    for sample in samples: 
        eff_score = compute_efficiency_score_normalized(
            pred=sample,
            gold=ground_truth,
            testbench=testbench,
            unopt=unopt,   # gold ref for running testbench
            liberty=liberty,
            tool=tool,
            alpha=alpha,
            upper_bound=upper_bound,
            ground_truth_metrics=ground_truth_metrics
        )
        
        for key in eff_score.keys(): 
            e_list[key].append(eff_score[key])

    for i, k in enumerate(k_list): 
        for key in e_list:
            max_eff_score_list[i][key] = eff_estimator(
                e=e_list[key],
                n=n,
                k=k
            )

        
    return max_eff_score_list



def _score_one_sample(sample, ground_truth, testbench, unopt, liberty, tool, alpha, upper_bound, ground_truth_metrics):
    """
    Compute normalized efficiency scores for a single sample.
    Returns a dict like {'area': ..., 'delay': ..., 'power': ..., 'adp': ..., 'pdp': ..., 'adpp': ...}
    or None if it failed (compile/sim error, etc.).
    """
    try:
        return compute_efficiency_score_normalized(
            pred=sample,
            gold=ground_truth,
            testbench=testbench,
            unopt=unopt,
            liberty=liberty,
            tool=tool,
            alpha=alpha,
            upper_bound=upper_bound,
            ground_truth_metrics=ground_truth_metrics,
        )
    except Exception:
        # You can log here if desired
        return None

def get_max_eff_parallel(
    samples,
    ground_truth,
    unopt,      # gold ref for running testbenches
    testbench,
    liberty,
    tool,
    n,
    k_list,
    alpha,
    upper_bound: str,
    ground_truth_metrics=None,
    *,
    backend: str = "process",     # "process" for CPU-bound; "thread" for I/O/subprocess-heavy
    max_workers: int = os.cpu_count() - 1,
    chunksize: int = 8            # helpful for ProcessPool on large arrays
):
    max_eff_score_list = [{k: 0 for k in ("area", "delay", "power", "adp", "app", "pdp", "adpp")} for _ in k_list]
    e_list = {k: [] for k in ("area", "delay", "power", "adp", "app", "pdp", "adpp")}

    # Choose executor
    Executor = ProcessPoolExecutor if backend == "process" else ThreadPoolExecutor
    if max_workers is None:
        if backend == "process":
            max_workers = os.cpu_count() or 1
        else:
            # threads can exceed core count if you mostly wait on simulators/I/O
            max_workers = 4 * (os.cpu_count() or 1)

    worker = partial(
        _score_one_sample,
        ground_truth=ground_truth,
        testbench=testbench,
        unopt=unopt,
        liberty=liberty,
        tool=tool,
        alpha=alpha,
        upper_bound=upper_bound,
        ground_truth_metrics=ground_truth_metrics,
    )

    with Executor(max_workers=max_workers) as ex:
        if backend == "process":
            results_iter = ex.map(worker, samples, chunksize=chunksize)
        else:
            results_iter = ex.map(worker, samples)

        for eff_score in results_iter:
            if not eff_score:
                continue  # skip failures
            for key, val in eff_score.items():
                e_list[key].append(val)

    for i, k in enumerate(k_list):
        for key, vals in e_list.items():
            max_eff_score_list[i][key] = eff_estimator(e=vals, n=n, k=k)

    return max_eff_score_list


def compute_eff_at_k(
    answers: list[list],
    ground_truth: list,
    unopt: list,  # reference for runnnig testbench
    testbench: list,
    liberty: str, 
    k_list: int,
    alpha: float,
    upper_bound: str,
    tool: str = 'yosys',
    ground_truth_metrics: dict = None, # to avoid running synthesis again
    parallel : bool = True
):
    """
    Compute eff@k value; PPA Efficiency + Functional correctness
    """

    avg_eff_at_k_list = []

    for i in range(len(k_list)): 
        avg_eff_at_k = {
            'area': 0,
            'delay': 0,
            'power': 0,
            'adp': 0,
            'app': 0,
            'pdp': 0,
            'adpp': 0
        }
        avg_eff_at_k_list.append(avg_eff_at_k)

    num_problems = len(answers)
    for i, answer in enumerate(answers):
        num_samples = len(answer)
       
        if parallel: 
            eff_score_list = get_max_eff_parallel(
                samples=answer,
                ground_truth=ground_truth[i],
                testbench=testbench[i],
                unopt=unopt[i],   # ref for runinng testbench
                liberty=liberty,
                tool=tool,
                n=num_samples,
                k_list=k_list,
                alpha=alpha,
                upper_bound=upper_bound,
                ground_truth_metrics=ground_truth_metrics,
                backend="thread",                  # <-- important for Yosys/OpenSTA
                max_workers=os.cpu_count() - 1     # leave one core free
            )
        else:
            eff_score_list = get_max_eff(
                samples=answer,
                ground_truth=ground_truth[i],
                testbench=testbench[i],
                unopt=unopt[i],   # ref for runinng testbench
                liberty=liberty,
                tool=tool,
                n=num_samples,
                k_list=k_list,
                alpha=alpha,
                upper_bound=upper_bound,
                ground_truth_metrics=ground_truth_metrics
            )

        for idx in range(len(k_list)): 
            for key in eff_score_list[idx].keys(): 
                avg_eff_at_k_list[idx][key] += eff_score_list[idx][key]

    for idx in range(len(k_list)): 
        for key in avg_eff_at_k_list[idx].keys(): 
            avg_eff_at_k_list[idx][key] = avg_eff_at_k_list[idx][key] / num_problems
    
    return avg_eff_at_k_list 


def compute_efficiency_score(
    pred,
    gold,
    testbench,
    unopt,   # gold reference for running testbenches
    liberty,
    tool='yosys',
):
    
    scores = {
        'area': 0, 
        'delay': 0, 
        'power': 0, 
        'adp': 0, 
        'pdp': 0,
        'adpp': 0
    }

    correct = run_testbench(
        pred=pred,
        gold=unopt,   # gold reference for running testbenches
        testbench=testbench,
        # output_dir="./lec",
    ) 

    if correct: 
        pred_metrics = run_synth(
            design=pred,
            liberty=liberty,
            tool=tool,
            target_clock_period=20,
            output_dir="./synth"
        )

        gold_metrics = run_synth(
            design=gold,
            liberty=liberty,
            tool=tool,
            target_clock_period=20,
            output_dir="./synth"
        )

        # print("Pred Metrics: ", pred_metrics)
        # print("Gold Metrics: ", gold_metrics)

        if -1 in [gold_metrics['area'] , gold_metrics['delay'], gold_metrics['delay']] or 0 in [gold_metrics['area'] , gold_metrics['delay'], gold_metrics['delay']] or -1 in [pred_metrics['area'] , pred_metrics['delay'], pred_metrics['delay']] or None in [pred_metrics['area'] , pred_metrics['delay'], pred_metrics['delay']] or None in [gold_metrics['area'] , gold_metrics['delay'], gold_metrics['delay']]: 
            print(f"Skipping {gold}...")
            return scores 

        scores['area'] = pred_metrics['area'] / gold_metrics['area']
        scores['delay'] = pred_metrics['delay'] / gold_metrics['delay']
        scores['power'] = pred_metrics['total_power'] / gold_metrics['total_power']
        scores['adp'] = (pred_metrics['area']*pred_metrics['delay']) / (gold_metrics['area']*gold_metrics['delay'])
        scores['pdp'] = (pred_metrics['total_power']*pred_metrics['delay']) / (gold_metrics['total_power']*gold_metrics['delay'])
        scores['adpp'] = (pred_metrics['area']*pred_metrics['total_power']*pred_metrics['delay']) / (gold_metrics['area']*gold_metrics['total_power']*gold_metrics['delay'])
    
    return scores




def compute_efficiency_score_normalized(
    pred,
    gold,
    testbench,
    unopt,
    liberty,
    alpha,
    upper_bound,
    tool='yosys',
    ground_truth_metrics = None
):
    
    scores = {
        'area': 0, 
        'delay': 0, 
        'power': 0, 
        'adp': 0, 
        'app': 0, 
        'pdp': 0,
        'adpp': 0
    }

    metric_limit = {
        'area': 0, 
        'delay': 0,
        'power': 0,
        'adp': 0,
        'app': 0, 
        'pdp': 0,
        'adpp': 0
    }

    correct = run_testbench(
        pred=pred,
        gold=unopt,
        testbench=testbench,
    ) 
    
    if correct: 
        pred_metrics = run_synth(
            design=pred,
            liberty=liberty,
            tool=tool,
            target_clock_period=20,
            output_dir=os.path.join(os.path.dirname(pred), "synth_pred")
        )
        print(pred_metrics)
        if ground_truth_metrics: 
            gold_metric_area = ground_truth_metrics["area"]
            gold_metric_delay = ground_truth_metrics["delay"]
            gold_metric_power = ground_truth_metrics["total_power"]
            gold_metrics = {
                "area": gold_metric_area,
                "delay": gold_metric_delay,
                "total_power": gold_metric_power
            }
            unopt_metrics = {
                "area": ground_truth_metrics["area_unopt"],
                "delay": ground_truth_metrics["delay_unopt"],
                "total_power": ground_truth_metrics["total_power_unopt"]
            }
        else:
            gold_metrics = run_synth(
                design=gold,
                liberty=liberty,
                tool=tool,
                target_clock_period=20,
                output_dir=os.path.join(os.path.dirname(gold), "synth_gold")
            )

            unopt_metrics = run_synth(
                design=unopt,
                liberty=liberty,
                tool=tool,
                target_clock_period=20,
                output_dir=os.path.join(os.path.dirname(unopt), "synth_unopt")
            )

        if upper_bound == "unopt":
            for key, value in unopt_metrics.items():
                metric_limit[key] = value + (value*alpha)
        else:
            for key, value in gold_metrics.items():
                metric_limit[key] = value + (value*alpha)

        print(metric_limit)
        print("Pred Metrics: ", pred_metrics)
        print("Gold Metrics: ", gold_metrics)

        if  -1 in [pred_metrics['area'] , pred_metrics['delay'], pred_metrics['delay']] or None in [pred_metrics['area'] , pred_metrics['delay'], pred_metrics['delay']]: 
            return scores 

        scores['area'] = max(0, metric_limit['area'] - pred_metrics['area'])  / (metric_limit['area'] - gold_metrics['area'])
        scores['delay'] =  max(0, metric_limit['delay'] - pred_metrics['delay'])  / (metric_limit['delay'] - gold_metrics['delay'])
        scores['power'] = max(0, metric_limit['total_power'] - pred_metrics['total_power'])  / (metric_limit['total_power'] - gold_metrics['total_power'])
        
        # TODO: fix the gold metrics this should correspoind to the most optimized...
        scores['adp'] = 0.5 * scores['area'] + 0.5 * scores['delay']
        scores['pdp'] = 0.5 * scores['power'] + 0.5 * scores['delay']
        scores['app'] = 0.5 * scores['area'] + 0.5 * scores['power']
        scores['adpp'] = (1.0/3)* scores['area'] + (1.0/3)*scores['delay'] + (1.0/3)*scores['power']
    
    return scores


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
    parser.add_argument('--liberty', type=str, help="Path to liberty file", required=False,  default="sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib")
    parser.add_argument('--alpha', type=float, help="", default=5)
    parser.add_argument('--upper_bound', type=str, help="", default="opt")
    parser.add_argument('--eval', type=str, help="Path to JSON eval set", default="./core/data/problems_yosys_sky130.json")
    parser.add_argument('--output_dir', type=str, help="Path to output directory", default="./lec")
    args = parser.parse_args() 

    liberty = args.liberty 
    eval = args.eval
    upper_bound = args.upper_bound
    alpha = args.alpha
    output_dir = args.output_dir 

    pdk_root = os.getenv("PDK_ROOT")
    liberty = os.path.join(pdk_root, liberty)

    logger = get_logger('metrics.log')
    
    tmp_dir = tempfile.mkdtemp()
    data = read_json_file(eval)

    for problem in data.keys(): 
        instance = data[problem]  
        logger.info(f"CYAN: Running Problem {problem}")

        pred_file_path = os.path.join(tmp_dir, f"pred.v")
        with open(pred_file_path, "w") as file:
            file.write(instance["opt_area"])
        
        gold_file_path = os.path.join(tmp_dir, f"gold.v")
        with open(gold_file_path, "w") as file:
            file.write(instance["unopt"])
        
        testbench_file_path = os.path.join(tmp_dir, f"tb.v")
        with open(testbench_file_path, "w") as file:
            file.write(instance["testbench"])
        
        start_time = time.time()
        pass_at_k = compute_pass_at_k(
            answers=[[pred_file_path, pred_file_path, pred_file_path, pred_file_path, pred_file_path, pred_file_path, pred_file_path, pred_file_path, pred_file_path, pred_file_path]],
            ground_truth=[gold_file_path],
            testbench=[testbench_file_path], 
            k_list=[1, 5, 10]
        )
        total_time = time.time() - start_time 

        logger.info(f"YELLOW: Pass@k is {pass_at_k}, Total Time {total_time}")

        start_time = time.time()
        pass_at_k = compute_pass_at_k_parallel(
            answers=[[pred_file_path, pred_file_path, pred_file_path, pred_file_path, pred_file_path, pred_file_path, pred_file_path, pred_file_path, pred_file_path, pred_file_path]],
            ground_truth=[gold_file_path],
            testbench=[testbench_file_path], 
            k_list=[1, 5, 10],
            backend="thread",
            max_workers=os.cpu_count() - 1     
        )
        total_time = time.time() - start_time 

        logger.info(f"YELLOW: Pass@k is {pass_at_k}, Total Time {total_time}")

        opt_synth_metrics = {
            "area": instance["synth_metrics"]["opt_area"]["area"],
            "delay":  instance["synth_metrics"]["opt_delay"]["delay"],
            "total_power":  instance["synth_metrics"]["opt_power"]["power"],
            "area_unopt": instance["synth_metrics"]["unopt"]["area"],
            "delay_unopt": instance["synth_metrics"]["unopt"]["delay"],
            "total_power_unopt": instance["synth_metrics"]["unopt"]["power"]
        }

        start_time = time.time()
        eff_at_k = compute_eff_at_k(
            answers=[[pred_file_path, pred_file_path, pred_file_path, pred_file_path, pred_file_path, pred_file_path, pred_file_path, pred_file_path, pred_file_path, pred_file_path]],
            ground_truth=[gold_file_path],
            testbench=[testbench_file_path], 
            liberty=liberty,
            k_list=[1, 5, 10],
            alpha=alpha,
            upper_bound=upper_bound,
            unopt=[gold_file_path],
            ground_truth_metrics=opt_synth_metrics,
            parallel=False
        )
        total_time = time.time() - start_time 

        logger.info(f"YELLOW: eff@k is {eff_at_k[0]['power']}, Total Time {total_time}")
        logger.info(f" Total Time {total_time}")

        start_time = time.time()

        eff_at_k = compute_eff_at_k(
            answers=[[pred_file_path, pred_file_path, pred_file_path, pred_file_path, pred_file_path, pred_file_path, pred_file_path, pred_file_path, pred_file_path, pred_file_path]],
            ground_truth=[gold_file_path],
            testbench=[testbench_file_path], 
            liberty=liberty,
            k_list=[1, 5, 10],
            alpha=alpha,
            upper_bound=upper_bound,
            unopt=[gold_file_path],
            ground_truth_metrics=None,
            parallel=True
        )
        total_time = time.time() - start_time 

        logger.info(f"YELLOW: eff@k is {eff_at_k}, Total Time (Parallel) {total_time}")
        logger.info(f" Total Time (Parallel) {total_time}")
        break 

if __name__ == '__main__':
    main()