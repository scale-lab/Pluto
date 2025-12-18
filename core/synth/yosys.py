# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
"""Runs yosys to synthesize RTL designs & report area. 
   Runs OpenSTA to report delay, and power numbers.
"""
import re
import os 
import csv
import sys
import time
import shutil
import argparse
import subprocess 

import numpy as np 

from core.utils import get_logger
from core.synth.sdc import SDC_CONSTRAINTS_CLOCK, SDC_DRIVER, SDC_DRIVER_WO_CLOCK, SDC_CONSTRAINTS_WO_CLOCK
from core.synth.utils import has_clk_signal, get_top_module


def parse_delay(filename):
    data_arrival_pattern = re.compile(r"([\d.-]+)\s+data arrival time")

    with open(filename, 'r') as file:
        file_content = file.read()
        match = data_arrival_pattern.search(file_content)
        if match:
            return float(match.group(1))
    return -1


def parse_power(report):
    power = {
        'internal': -1, 
        'switching': -1,
        'static': -1, 
        'total': -1
    }
    with open(report, 'r') as file:
        power_analysis = file.read()

    pattern = r"^Total\s+(\S+)\s+(\S+)\s+(\S+)\s+(\S+)"
    match = re.search(pattern, power_analysis, re.MULTILINE)
    if match:
        power['internal'] = float(match.group(1))
        power['switching'] = float(match.group(2))
        power['static'] = float(match.group(3))
        power['total'] = float(match.group(4))

        total_power = power['internal']+power['static']+power['switching']
        np.isclose(power['total'], total_power, rtol=0.0001)
        
        return power
    else:
        return power


def parse_area(report):

    cells = dict()
    chip_area = -1 

    with open(report, 'r') as file:
        area_analysis = file.read()

    chip_area_pattern = re.compile(r"Chip area for module '\\?\\?([^']+)'?: ([\d.]+)")    
    area_match = chip_area_pattern.search(area_analysis)

    if area_match: 
        chip_area = float(area_match.group(2))
    
    num_wires_pattern = re.compile(r"Number of wires:(.*)")
    num_wires_match = num_wires_pattern.search(area_analysis)
    num_wires = 0
    if num_wires_match: 
        num_wires = float(num_wires_match.group(1))
        
    cell_pattern = re.compile(r'\s*([a-zA-Z0-9_]+)\s+(\d+)')
    matches = cell_pattern.findall(area_analysis)
    
    for name, count in matches:
        cells[name] = {'count': int(count)} 

    return cells, chip_area, num_wires



def yosys_synth(design, liberty, target_clock_period, output_dir, singularity_image: str = "sing.sif"):
    
    metrics = {
        'area': -1, 
        'gate_count': -1,
        'gate_count_before_techmap': -1,
        'num_wires': -1,
        'num_wires_before_techmap': -1,
        'comb_cells': -1,
        'seq_cells': -1,
        'delay': -1, 
        'static_power': -1, 
        'switching_power': -1, 
        'internal_power': -1, 
        'total_power': -1,
        'time': -1
    }
     
    area_dir = os.path.join(output_dir, "area_analysis")
    gate_dir = os.path.join(output_dir, "gate_analysis")
    delay_dir = os.path.join(output_dir, "delay_analysis")
    power_dir = os.path.join(output_dir, "power_analysis")
    verilog_dir = os.path.join(output_dir, "synth")
    sdc_dir = os.path.join(output_dir, "sdc")
    log_dir =  os.path.join(output_dir, "log")
   
    for directory in [area_dir, gate_dir, delay_dir, power_dir, verilog_dir, sdc_dir, log_dir]:
        os.makedirs(directory, exist_ok=True)
        
    has_clk, clk_port = has_clk_signal(design)

    file_name = os.path.basename(design)
    output_verilog = os.path.join(verilog_dir, file_name)
    sdc_file = os.path.join(sdc_dir, f"{file_name[:-2]}.sdc")
    area_report = os.path.join(area_dir, f"{file_name}.txt")
    timing_report = os.path.join(delay_dir, f"{file_name}.txt")
    power_report = os.path.join(power_dir, f"{file_name}.txt")

    tri_buf_map = f"core/synth/yosys_maps/tribuf_map.v"
    latch_map = f"core/synth/yosys_maps/latch_map.v"
    
    synth_sdc_script, delay_sdc, power_sdc = get_sdc(has_clk, clk_port, target_clock_period)
     
    buff = "sky130_fd_sc_hd__buf_2 A X"

    with open(sdc_file, "w") as file: 
        file.write(synth_sdc_script)

    buff = "sky130_fd_sc_hd__buf_2 A X"

    yosys_script = f"""
        # Read the liberty file
        read_liberty -lib -ignore_miss_dir -setattr blackbox {liberty}
        
        # Read the design
        read_verilog -sv {design}
                
        # Attempt to automatically determine the top module
        hierarchy -check -auto-top

        # Convert the design to a generic netlist
        synth -auto-top -flatten
        
        # report area 
        tee -o {area_report}_before_techmap stat -liberty {liberty} 

        # map tri-state buffers
        techmap -map {tri_buf_map}
        
        # map latches
        techmap -map {latch_map}

        # insert buffers
        insbuf -buf {buff}


        # mapping flip-flops
        dfflibmap -liberty {liberty}

        # abc optimizations
        abc -liberty {liberty}

        # Technology mapping of constant hi- and/or lo-drivers
        hilomap -singleton \
        -hicell sky130_fd_sc_hd__conb_1 HI \
        -locell sky130_fd_sc_hd__conb_1 LO

        # write synthesized netlist
        opt_clean -purge
       
        # report area 
        tee -o {area_report} stat -liberty {liberty} 
        
        write_verilog -noattr -noexpr -nohex -nodec -defparam  {output_verilog}
    """

    start = time.time()

    
    yosys_executable = shutil.which("yosys")
    
    if yosys_executable:
        yosys_command = [yosys_executable]
    else:
        print("Yosys not found on the system. Running within Singularity container.")
        yosys_command = [
            "singularity", "exec",
            "--bind", f"{liberty}:{liberty}",  # Mount the PDK directory
            singularity_image,
            "yosys"
        ]   

    try:
        synth_log = open(os.path.join(log_dir, f"{file_name}_synth.log"), 'w')
        synth_err_log = open(os.path.join(log_dir, f"{file_name}_synth_err.log"), 'w')
        process = subprocess.run(
            yosys_command, 
            input=yosys_script, 
            timeout=60*4,
            universal_newlines=True,
            text=True,
            shell=False, 
            stdout=synth_log, 
            stderr=synth_err_log
        )
        synth_log.close()
        synth_err_log.close()
    except subprocess.TimeoutExpired:
        synth_log.close()
        synth_err_log.close()
        print(f"RED: Yosys Timeout, design: {design}.")
        return metrics
    except subprocess.CalledProcessError as e:
        synth_log.close()
        synth_err_log.close()
        print(f"RED: Yosys execution failed: {e}")
        return metrics

    correct = (process.returncode == 0)

    # report timing and power
    top_module = None 
    if os.path.isfile(output_verilog): 
        top_module = get_top_module(output_verilog)
    
    if top_module is None: 
        return metrics

    opensta_script = f"""
        read_liberty {liberty}
        read_verilog {output_verilog}
        link_design {top_module}
        {delay_sdc};
        report_checks -sort_by_slack -path_delay max -fields {{slew cap input nets fanout}} -format full_clock_expanded -group_count 1 > {timing_report}
        {power_sdc}
        report_power > {power_report}
        exit
    """

    sta_executable = shutil.which("sta")
    if sta_executable:
        opensta_command = [sta_executable]
    else:
        print("OpenSTA not found on the system. Running within Singularity container.")
        # opensta_command = f"singularity exec  --bind /oscar/data/sreda/mabdelat/.volare:/oscar/data/sreda/mabdelat/.volare {singularity_image} sta "
        opensta_command = [
            "singularity", "exec",
            "--bind", f"{os.path.dirname(liberty)}:{os.path.dirname(liberty)}",
            singularity_image, "sta", "-exit"
        ]
    # Run STA
    try: 
        sta_log = open(os.path.join(log_dir, f"{file_name}_sta.log"), 'w')
        sta_err_log = open(os.path.join(log_dir, f"{file_name}_sta_err.log"), 'w')

        process = subprocess.run(
            opensta_command, 
            input=opensta_script, 
            timeout=60*4,
            universal_newlines=True, 
            shell=False, 
            stdout=sta_log,
            stderr=sta_err_log
        )
        sta_log.close()
        sta_err_log.close()
    except subprocess.TimeoutExpired:
        sta_log.close()
        sta_err_log.close()
        print(f"RED: OpenSTA Timeout, design: {design}.")
        return metrics
    except subprocess.CalledProcessError as e:
        sta_log.close()
        sta_err_log.close()
        print(f"RED: OpenSTA execution failed: {e}")
        return metrics

    end = time.time()
    
    metrics['time'] = end-start 
    
    if os.path.isfile(area_report):
        cells, metrics['area'], metrics['num_wires'] = parse_area(area_report)
        metrics['gate_count']= sum(cell['count'] for cell in cells.values())
        metrics['comb_cells'] = sum(cell['count'] for name, cell in cells.items() if 'df' not in name)
        metrics['seq_cells'] = metrics['gate_count'] - metrics['comb_cells']
    
    if os.path.isfile(f"{area_report}_before_techmap"):
        cells, _, metrics['num_wires_before_techmap'] = parse_area(f"{area_report}_before_techmap")
        metrics['gate_count_before_techmap']= sum(cell['count'] for cell in cells.values())
        

    if os.path.isfile(timing_report):
        metrics['delay'] = parse_delay(timing_report) 
    
    if os.path.isfile(power_report):
        power = parse_power(power_report)
        metrics['static_power'] = power['static']
        metrics['switching_power'] = power['switching']
        metrics['internal_power'] = power['internal']
        metrics['total_power'] = power['total']

    return metrics



def get_sdc(has_clk, clk_port, target_clock_period):
    if has_clk: 
        synth_sdc_script = SDC_CONSTRAINTS_CLOCK.format(
            clock_name="clk", 
            clock_port=clk_port, 
            clock_period=target_clock_period, 
            max_fanout=10, 
        )
        delay_sdc = SDC_CONSTRAINTS_CLOCK.format(
            clock_name="clk",
            clock_port=clk_port,
            clock_period=0,
            max_fanout=10
        )
        power_sdc = SDC_CONSTRAINTS_CLOCK.format(
            has_clk, 
            clock_name="myClock", 
            clock_port=clk_port, 
            clock_period=1, 
            max_fanout=10, 
            driving_cell="sky130_fd_sc_hd__inv_2", 
            driving_cell_pin="Y"
        )

        synth_sdc_script += SDC_DRIVER.format(
            driving_cell="sky130_fd_sc_hd__inv_2",
            driving_cell_pin="Y"
        )
        
        delay_sdc += SDC_DRIVER.format(
            driving_cell="sky130_fd_sc_hd__inv_2",
            driving_cell_pin="Y"
        )
        
        power_sdc += SDC_DRIVER.format(
            driving_cell="sky130_fd_sc_hd__inv_2",
            driving_cell_pin="Y"
        )
    else:
        synth_sdc_script = SDC_CONSTRAINTS_WO_CLOCK.format(
            clock_name="clk", 
            clock_period=target_clock_period, 
            max_fanout=10, 
        )
        delay_sdc = SDC_CONSTRAINTS_WO_CLOCK.format(
            clock_name="clk",
            clock_period=0,
            max_fanout=10
        )
        power_sdc = SDC_CONSTRAINTS_WO_CLOCK.format(
            has_clk, 
            clock_name="myClock", 
            clock_period=1, 
            max_fanout=10, 
        )
        
        synth_sdc_script += SDC_DRIVER_WO_CLOCK.format(
            driving_cell="sky130_fd_sc_hd__inv_2",
            driving_cell_pin="Y"
        )
        
        delay_sdc += SDC_DRIVER_WO_CLOCK.format(
            driving_cell="sky130_fd_sc_hd__inv_2",
            driving_cell_pin="Y"
        )
        
        power_sdc += SDC_DRIVER_WO_CLOCK.format(
            driving_cell="sky130_fd_sc_hd__inv_2",
            driving_cell_pin="Y"
        )

        power_sdc += """
        set_load 0.01 [all_outputs];
        set_power_activity -input_ports [all_inputs] -activity 0.2 -duty 0.5 -clock myClock
        """
    
    return synth_sdc_script, delay_sdc, power_sdc


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--design', type=str, help="Path to RTL design", default="./core/benchmarks/module.v")
    parser.add_argument('--liberty', type=str, help="Liberty file to use for synthesis", default="sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib")
    parser.add_argument('--target_clock_period', type=int, help="Target clock period in ns", default=20)
    parser.add_argument('--output_dir', type=str, help="Path to output data dir", default="./output")

    args = parser.parse_args()

    design = args.design 
    liberty = args.liberty
    output_dir = args.output_dir 
    target_clock_period = args.target_clock_period

    pdk_root = os.getenv("PDK_ROOT")

    if not pdk_root:
        print("PLEASE SET PDK_ROOT!!")
        sys.exit(0)
        
    liberty = os.path.join(pdk_root, liberty)

    logger = get_logger('yosys.log')

    if not os.path.isfile(design):
        logger.info(f"RED: Path {design} doesn't exist!!")
        sys.exit(1)


    if os.path.exists(output_dir):
        shutil.rmtree(output_dir)

    os.makedirs(output_dir, exist_ok=True)
    
    csv_path = os.path.join(output_dir, "data.csv")
    headers = ['Design','Gate Count Before Techmap', 'Wire Count Before Techmap', \
               'Gate Count', 'Wire Count', 'Sequential Cells' , 'Combinational Cells', \
               'Area', 'Delay', 'Static Power', 'Switching Power', 'Time']
    with open(csv_path, mode='a', newline='') as file:
        writer = csv.writer(file)
        writer.writerow(headers)

    logger.info(f"BLUE: Running {design}")
        
    metrics = yosys_synth(
        design=design, 
        liberty=liberty, 
        target_clock_period=target_clock_period, 
        output_dir=output_dir,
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