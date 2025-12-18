# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
import re 
from pyverilog.vparser.parser import parse


def get_top_module(design):
    top_module = None 
    try: 
        ast, directives = parse([design]) 
        for definition in ast.description.definitions:
            def_type = type(definition).__name__
            if def_type == "ModuleDef":
                top_module = definition.name 
    except: 
        print("[Error] Pyverilog Failed at extracting the top module name")
        module_pattern = re.compile(r'^\s*module\s+([a-zA-Z_][a-zA-Z0-9_]*)')
        with open(design, 'r') as file:
            for line in file:
                match = module_pattern.search(line)
                if match:
                    top_module = match.group(1)
                    break 

    if top_module is None: 
        print("[Error] Failed at extracting the top module name!!")
        
    print("Top Module: ", top_module)
    
    return top_module 


def has_clk_signal(input_file):
    has_clk = False
    clk_name = None
    with open(input_file, 'r') as f:
        line = f.readline()
        while line:
            tokens = re.split('[ ,()_]', line.strip().strip(';').strip())
            if ('input' in tokens and ('clk' in tokens or 'CLK' in tokens or 'clock' in tokens)):
                has_clk = True
                tokens_2 = re.split('[ ,()]', line.strip().strip(';').strip())
                for token in tokens_2:
                    if ('clk' in token or 'CLK' in token):
                        clk_name = token
                break     
            line = f.readline()       
    return has_clk, clk_name