
import re
import json
import shutil
import tempfile
import subprocess
from pathlib import Path

from langgraph.graph import StateGraph, END
from typing_extensions import TypedDict
from typing import Dict, Any, List, Optional, Tuple

from core.synth.synth import run_synth
from core.eval.tb import run_testbench
from core.eval.evaluator import _extract_verilog
from core.baseline.state import AgentState, call_llm


def _is_better_metric(
    new_metrics: Dict[str, float],
    old_metrics: Optional[Dict[str, float]],
    metric: str,
) -> bool:
    if not old_metrics:
        return True
    return new_metrics.get(metric, float("inf")) < old_metrics.get(metric, float("inf"))


def _evaluate_candidate(
    verilog_code: str,
    problem: str,
    metric: str,
    liberty_path: str,
    testbench: str,
    unopt_verilog: str,
    module_name: str = "opt_model",
    target_clock_period: int = 20,
) -> Dict[str, Any]:
    workdir = tempfile.mkdtemp(prefix="lg_candidate_")

    rtl_path = Path(workdir) / f"{module_name}.v"
    pred_path = Path(workdir) / "pred.v"
    gold_path = Path(workdir) / "gold.v"
    tb_path = Path(workdir) / "tb.v"

    rtl_path.write_text(verilog_code)
    pred_path.write_text(verilog_code)
    gold_path.write_text(unopt_verilog)
    tb_path.write_text(testbench)

    try:
        synth_metrics = run_synth(
            design=str(rtl_path),
            liberty=liberty_path,
            tool="yosys",
            target_clock_period=target_clock_period,
            output_dir=str(workdir),
        )
        synth_metrics['power'] = synth_metrics['total_power']

        compile_ok = all(v != -1 for v in synth_metrics.values())
        yosys_log = ""
    except Exception as e:
        synth_metrics = {}
        compile_ok = False
        yosys_log = str(e)

    functional_ok = False
    tb_result = None
    if compile_ok:
        try:
            tb_result = run_testbench(
                pred=str(pred_path),
                gold=str(gold_path),
                testbench=str(tb_path),
            )
            functional_ok = bool(tb_result)
        except Exception as e:
            tb_result = False
            functional_ok = False

    return {
        "verilog": verilog_code,
        "compile_ok": compile_ok,
        "functional_ok": functional_ok,
        "metrics": synth_metrics,
        "yosys_log": yosys_log,
        "tb_result": tb_result,
        "workdir": workdir,
    }


def _select_best_candidate(
    candidates: List[str],
    state: AgentState,
) -> Dict[str, Any]:
    metric = state["metric"]
    evaluated: List[Dict[str, Any]] = []

    for code in candidates:
        if not code or not code.strip():
            continue
        result = _evaluate_candidate(
            verilog_code=code,
            problem=state["problem"],
            metric=metric,
            liberty_path=state["liberty_path"],
            testbench=state["testbench"],
            unopt_verilog=state["unopt_verilog"],
            module_name=state.get("module_name", "opt_model"),
            target_clock_period=state.get("target_clock_period", 20),
        )
        evaluated.append(result)

    valid = [
        r for r in evaluated
        if r["compile_ok"] and r["functional_ok"] and metric in r["metrics"]
    ]

    if valid:
        best = min(valid, key=lambda r: r["metrics"][metric])
        return {
            "current_verilog": best["verilog"],
            "compile_ok": best["compile_ok"],
            "functional_ok": best["functional_ok"],
            "current_metrics": best["metrics"],
            "yosys_log": best["yosys_log"],
            "candidate_results": [
                {
                    "compile_ok": r["compile_ok"],
                    "functional_ok": r["functional_ok"],
                    "metrics": r["metrics"],
                }
                for r in evaluated
            ],
        }

    compile_only = [r for r in evaluated if r["compile_ok"]]
    if compile_only:
        best = min(
            compile_only,
            key=lambda r: r["metrics"].get(metric, float("inf"))
        )
        return {
            "current_verilog": best["verilog"],
            "compile_ok": best["compile_ok"],
            "functional_ok": best["functional_ok"],
            "current_metrics": best["metrics"],
            "yosys_log": best["yosys_log"],
            "candidate_results": [
                {
                    "compile_ok": r["compile_ok"],
                    "functional_ok": r["functional_ok"],
                    "metrics": r["metrics"],
                }
                for r in evaluated
            ],
        }

    fallback_code = candidates[0] if candidates else ""
    return {
        "current_verilog": fallback_code,
        "compile_ok": False,
        "functional_ok": False,
        "current_metrics": {},
        "yosys_log": "No valid candidate found.",
        "candidate_results": [
            {
                "compile_ok": r["compile_ok"],
                "functional_ok": r["functional_ok"],
                "metrics": r["metrics"],
            }
            for r in evaluated
        ],
    }


def generate_initial_code(state: AgentState) -> AgentState:
    prompt = f"""
Your objective is to generate the most {state['metric']} optimized Verilog Code given the natural language description.

[Instructions]
- You must name your top module "opt_model"

Generate most efficient Verilog code in terms of {state['metric']} for the given problem following [Instructions]: 

[Problem Description]
{state['problem']}

Give me complete code. 
{state['header']}
"""
    model = state.get("model")
    num_samples = state.get("num_samples", 1)

    answer = call_llm(model, prompt, num_samples)

    if isinstance(answer, list):
        extracted = _extract_verilog(answer, num_samples=num_samples, p=1)
    else:   
        extracted = _extract_verilog([answer], num_samples=num_samples, p=1)

    candidates: List[str] = []
    for group in extracted:
        for sample in group:
            if isinstance(sample, str) and sample.strip():
                candidates.append(sample)

    best = _select_best_candidate(candidates, state)

    return {
        "initial_candidate_codes": candidates,
        "current_verilog": best["current_verilog"],
        "compile_ok": best["compile_ok"],
        "functional_ok": best["functional_ok"],
        "current_metrics": best["current_metrics"],
        "yosys_log": best["yosys_log"],
        "candidate_results": best["candidate_results"],
        "iteration": 0,
        "history": [],
    }


def write_verilog_file(state: AgentState) -> AgentState:
    workdir = tempfile.mkdtemp(prefix="lg_yosys_")
    rtl_path = Path(workdir) / f"{state['module_name']}.v"
    rtl_path.write_text(state["current_verilog"])
    return {"workdir": workdir, "rtl_path": str(rtl_path)}


def run_synthesis(state: AgentState) -> AgentState:
    rtl_path = state["rtl_path"]
    liberty = state["liberty_path"]
    workdir = state["workdir"]

    try:
        metrics = run_synth(
            design=str(rtl_path),
            liberty=liberty,
            tool="yosys",
            target_clock_period=20,
            output_dir=str(workdir),
        )

        metrics['power'] = metrics['total_power']
        
        compile_ok = all(value != -1 for value in metrics.values())

        return {
            "compile_ok": compile_ok,
            "current_metrics": metrics,
            "yosys_log": ""
        }
    except Exception as e:
        return {
            "compile_ok": False,
            "current_metrics": {},
            "yosys_log": str(e),
        }


def run_functional_check(state: AgentState) -> AgentState:
    pred_path = Path(state["workdir"]) / "pred.v"
    gold_path = Path(state["workdir"]) / "gold.v"
    tb_path = Path(state["workdir"]) / "tb.v"

    pred_path.write_text(state["current_verilog"])
    gold_path.write_text(state["unopt_verilog"])
    tb_path.write_text(state["testbench"])

    result = run_testbench(
        pred=str(pred_path),
        gold=str(gold_path),
        testbench=str(tb_path),
    )

    return {"functional_ok": bool(result)}


def better(new: Dict[str, float], old: Dict[str, float], metric: str) -> bool:
    if not old:
        return True
    return new.get(metric, float("inf")) < old.get(metric, float("inf"))


def _format_metrics(metrics: Dict[str, float]) -> str:
    if not metrics:
        return "No synthesis metrics available."
    return ", ".join(f"{name}={value}" for name, value in metrics.items())


def _build_history_summary(history: List[Dict[str, Any]], metric: str, limit: int = 3) -> str:
    if not history:
        return "No previous optimization attempts recorded."

    lines: List[str] = []
    for record in history[-limit:]:
        metrics = record.get("metrics", {})
        metric_value = metrics.get(metric, "n/a")
        lines.append(
            f"Iteration {record.get('iteration', 'n/a')}: "
            f"compile_ok={record.get('compile_ok', False)}, "
            f"functional_ok={record.get('functional_ok', False)}, "
            f"{metric}={metric_value}"
        )

    return "\n".join(lines)


def judge_improvement(state: AgentState) -> AgentState:
    history = state.get("history", [])
    best_metrics = state.get("best_metrics", {})
    best_verilog = state.get("best_verilog", "")

    record = {
        "iteration": state["iteration"],
        "compile_ok": state["compile_ok"],
        "functional_ok": state["functional_ok"],
        "metrics": state.get("current_metrics", {}),
        "candidate_results": state.get("candidate_results", []),
    }
    history.append(record)

    update = {"history": history}

    if state["compile_ok"] and state["functional_ok"]:
        if better(state["current_metrics"], best_metrics, state["metric"]):
            update["best_metrics"] = state["current_metrics"]
            update["best_verilog"] = state["current_verilog"]

    return update


def rewrite_for_metric(state: AgentState) -> AgentState:
    metric = state["metric"]
    best_metrics = state.get("best_metrics", {})
    current_metrics = state.get("current_metrics", {})
    current_verilog = state.get("current_verilog", state.get("unopt_verilog", ""))
    model = state.get("model")
    num_samples = state.get("num_samples", 1)
    history_summary = _build_history_summary(state.get("history", []), metric)
    current_metric_value = current_metrics.get(metric)
    best_metric_value = best_metrics.get(metric)

    if current_metric_value is None:
        metric_feedback = (
            f"The previous attempt did not produce a usable {metric} measurement. "
            "Fix correctness or synthesizability first, then continue optimizing."
        )
    elif best_metric_value is None:
        metric_feedback = (
            f"The latest candidate achieved {metric}={current_metric_value}. "
            "Use this as your baseline and try to improve it further."
        )
    else:
        delta = current_metric_value - best_metric_value
        if delta < 0:
            metric_feedback = (
                f"The latest candidate improved the best-known result by {-delta} "
                f"({metric}: {current_metric_value} vs prior best {best_metric_value}). "
                "Preserve the successful ideas and push the metric lower."
            )
        elif delta == 0:
            metric_feedback = (
                f"The latest candidate matched the best-known result at {metric}={current_metric_value}. "
                "Try a different structural optimization strategy to beat it."
            )
        else:
            metric_feedback = (
                f"The latest candidate regressed by {delta} "
                f"({metric}: {current_metric_value} vs best {best_metric_value}). "
                "Revise the approach and target a result below the best-known metric."
            )

    prompt = f"""
Your objective is to optimize the given Verilog Code to obtain better {state['metric']} synthesis results.

Objective: minimize {state['metric']}

[Problem Description]
{state['problem']}

[Current Candidate Verilog]
{current_verilog}

[Latest Evaluation]
- compile_ok: {state.get('compile_ok', False)}
- functional_ok: {state.get('functional_ok', False)}
- latest metrics: {_format_metrics(current_metrics)}
- best metrics so far: {_format_metrics(best_metrics)}

[Optimization Feedback]
{metric_feedback}

[Recent Optimization History]
{history_summary}

[Instructions]
- You must name your top module "opt_model"
- Preserve functionality.
- Improve {state['metric']} relative to the best result seen so far.
- If the previous attempt regressed or failed, change optimization strategy instead of repeating the same approach.

Give me complete {state['metric']} optimized code. 
"""

    answer = call_llm(model, prompt, num_samples)

    if isinstance(answer, list): 
        extracted = _extract_verilog(answer, num_samples=num_samples, p=1)
    else: 
        extracted = _extract_verilog([answer], num_samples=num_samples, p=1)

    candidates: List[str] = []
    for group in extracted:
        for sample in group:
            if isinstance(sample, str) and sample.strip():
                candidates.append(sample)

    best = _select_best_candidate(candidates, state)

    return {
        "current_verilog": best["current_verilog"],
        "rewritten_code_candidates":candidates,
        "compile_ok": best["compile_ok"],
        "functional_ok": best["functional_ok"],
        "current_metrics": best["current_metrics"],
        "yosys_log": best["yosys_log"],
        "candidate_results": best["candidate_results"],
        "iteration": state.get("iteration", 0) + 1,
    }


def should_continue(state: AgentState) -> str:
    if state["iteration"] >= state["max_iterations"]:
        return "finish"

    return "rewrite"

def should_continue_synth(state: AgentState) -> str: 
    if state["functional_ok"]: return "synthesis"
    return "rewrite"

def select_start_node(state: AgentState) -> str:
    p = state.get("p", 1)
    if p == 1:
        return "rewrite"
    elif p == 2:
        return "generate"
    else:
        raise ValueError(f"Unsupported p={p}. Expected 1 or 2.")

def route_start(state: AgentState) -> AgentState:
    return {}

def finish(state: AgentState) -> AgentState:
    return {"stop_reason": "done"}
