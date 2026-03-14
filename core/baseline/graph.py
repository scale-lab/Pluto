
import os
import re
import json
import tempfile
import argparse
import subprocess

from pathlib import Path
from typing_extensions import TypedDict
from typing import Dict, Any, List, Optional
from langgraph.graph import StateGraph, END
from langsmith import traceable, tracing_context

from core.eval.model import get_model 
from core.baseline.state import AgentState, call_llm
from core.baseline.agents import generate_initial_code, write_verilog_file, run_synthesis, run_functional_check, judge_improvement, rewrite_for_metric, finish , should_continue, should_continue_synth, select_start_node, route_start


class Runner():
    def __init__(self):
                
        graph = StateGraph(AgentState)

        graph.add_node("route_start", route_start)

        graph.add_node("generate_initial_code", generate_initial_code)
        graph.add_node("write_verilog_file", write_verilog_file)
        graph.add_node("run_synthesis", run_synthesis)
        graph.add_node("run_functional_check", run_functional_check)
        graph.add_node("judge_improvement", judge_improvement)
        graph.add_node("rewrite_for_metric", rewrite_for_metric)
        graph.add_node("finish", finish)

        graph.set_entry_point("route_start")

        graph.add_conditional_edges(
            "route_start",
            select_start_node,
            {
                "rewrite": "rewrite_for_metric",
                "generate": "generate_initial_code",
            },
        )

        graph.add_edge("generate_initial_code", "write_verilog_file")
        graph.add_edge("rewrite_for_metric", "write_verilog_file")
        graph.add_edge("write_verilog_file", "run_functional_check")

        graph.add_conditional_edges(
            "run_functional_check",
            should_continue_synth,
            {
                "rewrite": "rewrite_for_metric",
                "synthesis": "run_synthesis",
            },
        )

        graph.add_edge("run_synthesis", "judge_improvement")

        graph.add_conditional_edges(
            "judge_improvement",
            should_continue,
            {
                "rewrite": "rewrite_for_metric",
                "finish": "finish",
            },
        )

        graph.add_edge("finish", END)


        self.app = graph.compile()

    def forward(self, state: AgentState) -> AgentState:
        return self.app.invoke(state, config={"recursion_limit": 100})



def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--model', type=str, help='Model name', default='gpt-4o-mini-2024-07-18')
    parser.add_argument('--num_samples', type=int, help='Number of samples to generate', default=1)
    parser.add_argument('--output', type=str, help='Path to output file for storing the output of each query', default='./output/refiner_eval.log')
    parser.add_argument('--liberty', type=str, help="Liberty file to use for synthesis", default="sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib")
    parser.add_argument('--lora', type=str, help='Path to LoRA weights file', default=None)
    parser.add_argument(
        "--p",
        type=int,
        help="Problem Formulation: 1. unopt-RTL-to-opt-RTL, 2. Desc.-to-opt-RTL, 3. unopt-RTL-to-opt-RTL with optimization strategies",
        default=1,
    )

    args = parser.parse_args()

    model = args.model 
    p = args.p 
    output = args.output  
    liberty = args.liberty
    lora_path = args.lora 
    num_samples = args.num_samples
    
    pdk_root = os.getenv("PDK_ROOT")
    liberty = os.path.join(pdk_root, liberty)

    model = get_model(
        name=model, 
        load_model=True,
        lora_path=lora_path
    )

    runner = Runner()

    problem = """
        Design a 2-to-1 multiplexer.

        Inputs:
        - a (1 bit)
        - b (1 bit)
        - sel (1 bit)

        Output:
        - y (1 bit)

        Behavior:
        If sel = 0 -> y = a
        If sel = 1 -> y = b
    """

    module_name = "opt_model"

    header = """
module opt_model(
    input a,
    input b,
    input sel,
    output reg y
);
"""
    unopt_verilog = """
module unopt_model(
    input a,
    input b,
    input sel,
    output reg y
);

always @(*) begin
    if (sel)
        y = b;
    else
        y = a;
end

endmodule
"""

    testbench = """
module tb;

reg a;
reg b;
reg sel;
wire y;

integer errors;
integer clocks;

opt_model uut(
    .a(a),
    .b(b),
    .sel(sel),
    .y(y)
);

initial begin
    errors = 0;
    clocks = 0;

    a = 0; b = 0; sel = 0; #10;
    clocks = clocks + 1;
    if (y != 0) begin
        errors = errors + 1;
    end

    a = 1; b = 0; sel = 0; #10;
    clocks = clocks + 1;
    if (y != 1) begin
        errors = errors + 1;
    end

    a = 0; b = 1; sel = 1; #10;
    clocks = clocks + 1;
    if (y != 1) begin
        errors = errors + 1;
    end

    a = 1; b = 0; sel = 1; #10;
    clocks = clocks + 1;
    if (y != 0) begin
        errors = errors + 1;
    end

    $display("Total mismatches: %0d out of %0d samples", errors, clocks);

    if (errors == 0)
        $display("TEST PASSED");
    else
        $display("TEST FAILED");

    $finish;
end

endmodule
"""

    state = {
        "problem": problem,
        "module_name": module_name,
        "metric": "area",
        "header": header,
        "liberty_path": liberty,
        "unopt_verilog": unopt_verilog,
        "current_verilog": unopt_verilog,
        "testbench": testbench,
        "max_iterations": 3,
        "p": p,
        "model": model,
        "num_samples": num_samples
    }
    
    output = runner.forward(state)

    print(output.get("best_verilog", output.get("current_verilog", "")))


if __name__ == '__main__':
    main()
