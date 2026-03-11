from langgraph.graph import StateGraph, END
from typing_extensions import TypedDict
from typing import Dict, Any, List, Optional
import subprocess
import tempfile
import json
import re
from pathlib import Path


class AgentState(TypedDict, total=False):
    problem: str
    module_name: str
    metric: str
    liberty_path: str
    unopt_verilog: str
    testbench: str
    current_verilog: str
    current_metrics: Dict[str, float]
    best_verilog: str
    rtl_path: str
    best_metrics: Dict[str, float]
    compile_ok: bool
    functional_ok: bool
    iteration: int
    max_iterations: int
    history: List[Dict[str, Any]]
    stop_reason: str
    workdir: str
    model: Any



def call_llm(model, prompt: str) -> str:
    answer = model.message(
        system_prompt="", 
        user_prompt=prompt
    ) 
    return answer