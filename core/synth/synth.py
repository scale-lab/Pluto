# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
"""Runs yosys to synthesize RTL designs & report area. 
Runs OpenSTA to report delay, and power numbers.
"""

import os 
import re
import csv
import sys
import glob
import time
import tqdm
import shutil
import argparse
import subprocess 

from core.utils import get_logger
from core.synth.yosys import yosys_synth
from core.synth.genus import genus_synth


def run_synth(
    design,
    liberty,
    tool,
    target_clock_period,
    output_dir 
):
    if tool == 'yosys': 
        metrics = yosys_synth(
            design=design, 
            liberty=liberty, 
            target_clock_period=target_clock_period, 
            output_dir=output_dir
        )
    else:
        metrics = genus_synth(
            design=design, 
            liberty=liberty, 
            # target_clock_period=target_clock_period, 
            output_dir=output_dir
        )
    return metrics 


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--design', type=str, help="Path to RTL design", default=None)
    parser.add_argument('--dir', type=str, help="Path data directory", default="./benchamrks")
    parser.add_argument('--tool', type=str, help="Synthesis Tool (yosys/genus)", default="yosys")
    parser.add_argument('--liberty', type=str, help="Liberty file to use for synthesis", default="sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib")
    parser.add_argument('--target_clock_period', type=int, help="Target clock period in ns", default=20)
    parser.add_argument('--output_dir', type=str, help="Path to output data dir", default="./output")

    args = parser.parse_args()

    design = args.design 
    dir = args.dir
    liberty = args.liberty
    tool = args.tool
    output_dir = args.output_dir 
    target_clock_period = args.target_clock_period

    pdk_root = os.getenv("PDK_ROOT")
    liberty = os.path.join(pdk_root, liberty)

    logger = get_logger('yosys.log')

    if not os.path.isfile(design):
        logger.info(f"RED: Path {design} doesn't exist!!")
        sys.exit(1)

    if os.path.exists(output_dir):
        shutil.rmtree(output_dir)

    os.makedirs(output_dir, exist_ok=True)
    
    csv_path = os.path.join(output_dir, "data.csv")

    headers = ['Design','Gate Count Before Techmap', 'Wire Count Before Techmap', 'Gate Count', 'Wire Count', 'Sequential Cells' , 'Combinational Cells', \
        'Area', 'Delay', 'Static Power', 'Switching Power', 'Time']
    
    with open(csv_path, mode='a', newline='') as file:
        writer = csv.writer(file)
        writer.writerow(headers)

    
    logger.info(f"BLUE: Running {design}")
    
    if tool == 'yosys': 
        metrics = yosys_synth(
            design=design, 
            liberty=liberty, 
            target_clock_period=target_clock_period, 
            output_dir=output_dir
        )
    else:
        metrics = genus_synth(
            design=design, 
            liberty=liberty, 
            target_clock_period=target_clock_period, 
            output_dir=output_dir,
            logger=logger
        )

    file_name = os.path.basename(design)

    row = [file_name,
        metrics['gate_count_before_techmap'], 
        metrics['num_wires_before_techmap'],
        metrics['gate_count'], 
        metrics['num_wires'], 
        metrics['seq_cells'],
        metrics['comb_cells'], 
        metrics['area'],
        metrics['delay'], 
        metrics['static_power'], 
        metrics['switching_power'],
        metrics['internal_power'],
        metrics['total_power'],
        metrics['time']
    ]

    for key, value in metrics.items(): 
        logger.info(f"YELLOW: Synthesis Results, {key}, {value}")
    
    with open(csv_path, mode='a', newline='') as file:
        writer = csv.writer(file)
        writer.writerow(row) 

    
if __name__ == '__main__':
    main()