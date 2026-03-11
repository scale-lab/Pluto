
from langgraph.graph import StateGraph, END
from typing_extensions import TypedDict
from typing import Dict, Any, List, Optional
import subprocess
import tempfile
import json
import re
from pathlib import Path

from core.synth.synth import run_synth
from core.eval.tb import run_testbench
from core.eval.evaluator import _extract_verilog
from core.baseline.state import AgentState, call_llm


def generate_initial_code(state: AgentState) -> AgentState:
    prompt = f"""
You are an expert Verilog designer.
Write synthesizable Verilog for this task:

{state['problem']}

Top module name: opt_model

Target optimization objective: {state['metric']}

Return only Verilog code.
"""
    model = state.get("model")
    answer = call_llm(model, prompt)

    verilog = _extract_verilog([answer], num_samples=1, p=1)
   
    return {
        "current_verilog": verilog[0][0],
        "iteration": 0,
        "history": []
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
            output_dir=str(workdir)
        )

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
   
    return {"functional_ok": result}


def better(new: Dict[str, float], old: Dict[str, float], metric: str) -> bool:
    if not old:
        return True
    return new.get(metric, float("inf")) < old.get(metric, float("inf"))


def judge_improvement(state: AgentState) -> AgentState:
    history = state.get("history", [])
    best_metrics = state.get("best_metrics", {})
    best_verilog = state.get("best_verilog", "")

    record = {
        "iteration": state["iteration"],
        "compile_ok": state["compile_ok"],
        "functional_ok": state["functional_ok"],
        "metrics": state.get("current_metrics", {}),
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
    model = state.get("model")

    prompt = f"""
You are optimizing synthesizable Verilog.

Objective: minimize {metric}

Current Verilog:
{state['current_verilog']}

Current synthesis result:
{json.dumps(current_metrics, indent=2)}

Best result so far:
{json.dumps(best_metrics, indent=2)}

Compile OK: {state['compile_ok']}
Functional OK: {state['functional_ok']}

Rules:
- Name your top module opt_model
- Remain synthesizable Verilog
- Preserve functionality
- Optimize specifically for smaller {metric}
- Return only Verilog

Give a revised implementation.
"""
    answer = call_llm(model, prompt)
    new_verilog = _extract_verilog([answer], num_samples=1, p=1)
    return {
        "current_verilog": new_verilog[0][0],
        "iteration": state["iteration"] + 1
    }


def should_continue(state: AgentState) -> str:
    if state["iteration"] >= state["max_iterations"]:
        return "finish"

    if not state.get("compile_ok", False):
        return "rewrite"

    if not state.get("functional_ok", False):
        return "rewrite"

    # continue a few rounds even if improved
    return "rewrite"


def finish(state: AgentState) -> AgentState:
    return {"stop_reason": "done"}