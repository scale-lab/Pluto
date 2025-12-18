# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
import os
import csv
import sys
import shutil
import argparse
import subprocess

from core.utils import get_logger
from core.synth.utils import has_clk_signal, get_top_module
from core.synth.yosys import parse_area, parse_delay, parse_power, get_sdc

def run_synth(
    design: str,
    liberty: str,
    target_clock_period: float,
    output_dir: str,
    strategy: str,
    singularity_image: str = "sing.sif"
):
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

    # 1) Build or locate your script. (Edit this path as needed)
    #    Assume you have your main Yosys TCL script at "run_synthesis.tcl"
    synthesis_tcl_script = "core/synth/synth.tcl"
    top_module = get_top_module(design)

    # 2) Prepare environment variables for Yosys
    env = os.environ.copy()
    env["DESIGN_NAME"] = top_module

    env["synth_report_prefix"] = "synth"
    env["VERILOG_FILES"] = design
    env["LIB_SYNTH"]   = liberty
    env["LIB_SYNTH_COMPLETE"]   = liberty
    env["CLOCK_PERIOD"] = str(target_clock_period)

    # Optionally set a specific strategy, e.g., "DELAY 2", "AREA 0", etc.
    env["SYNTH_STRATEGY"] = strategy
    env["LIB_SYNTH_COMPLETE_NO_PG"] = liberty

    # If your script expects these or other environment variables, set them here:
    env["SYNTH_DRIVING_CELL"] = "sky130_fd_sc_hd__inv_1"
    env["OUTPUT_CAP_LOAD"]    = "0.05"
    env["MAX_FANOUT_CONSTRAINT"] = "16"
    env["SYNTH_BUFFERING"] = "0"   # or "1", depending on your flow
    env["SYNTH_SIZING"] = "0"   # or "1", depending on your flow
    env["SYNTH_ABC_LEGACY_REFACTOR"] = "0"  # or "1" if you actually want it on
    env["SYNTH_ABC_LEGACY_REWRITE"] = "0"  # or "1" if you actually want it on
    env["SYNTH_ADDER_TYPE"] = "YOSYS"  # or "1" if you actually want it on
    env["SYNTH_NO_FLAT"] = "1"  # or "1" if you actually want it on
    env["SYNTH_EXTRA_MAPPING_FILE"] = ""  # or "1" if you actually want it on
    env["SYNTH_SHARE_RESOURCES"] = "0"  # or "1" if you actually want it on
    env["SYNTH_TIEHI_PORT"] = "HI"  # or "1" if you actually want it on
    env["SYNTH_TIELO_PORT"] = "LO"  # or "1" if you actually want it on
    env["SYNTH_SPLITNETS"] = "1"  # or "1" if you actually want it on
    env["SYNTH_BUFFER_DIRECT_WIRES"] = "0"  # or "1" if you actually want it on
    env["LIB_SYNTH_NO_PG"] = liberty  # or "1" if you actually want it on
    env["SYNTH_LATCH_MAP"] = "./core/synth/yosys_maps/latch_map.v"

    # ...
    #
    # If you have a directory for intermediate logs, netlists, etc.:
    env["synthesis_tmpfiles"] = os.path.join(output_dir, "tmp")
    env["synthesis_results"]  = os.path.join(output_dir, "results")
    os.makedirs(env["synthesis_tmpfiles"], exist_ok=True)
    os.makedirs(env["synthesis_results"], exist_ok=True)

    area_dir = os.path.join(output_dir, "area_analysis")
    gate_dir = os.path.join(output_dir, "gate_analysis")
    delay_dir = os.path.join(output_dir, "delay_analysis")
    power_dir = os.path.join(output_dir, "power_analysis")
    verilog_dir = os.path.join(output_dir, "synth")
    sdc_dir = os.path.join(output_dir, "sdc")
    log_dir =  os.path.join(output_dir, "log")
    
    file_name = os.path.basename(design)
    output_verilog = os.path.join(verilog_dir, file_name)

    area_report = os.path.join(area_dir, f"{file_name}.txt")
    timing_report = os.path.join(delay_dir, f"{file_name}.txt")
    power_report = os.path.join(power_dir, f"{file_name}.txt")

    for directory in [area_dir, gate_dir, delay_dir, power_dir, verilog_dir, sdc_dir, log_dir]:
        os.makedirs(directory, exist_ok=True)
    
    env["area_report"] = area_report  # or "1" if you actually want it on
    env["timing_report"] = timing_report  # or "1" if you actually want it on
    env["power_report"] = power_report  # or "1" if you actually want it on
    env["output_verilog"] = output_verilog  # or "1" if you actually want it on
    env["SAVE_NETLIST"] = output_verilog

    # 3) Form the Yosys command
    #    '-c' runs Yosys in batch mode, executing the specified TCL script.
    cmd = ["yosys", "-c", synthesis_tcl_script]

    try:
        print(f"[INFO] Running Yosys synthesis for design: {design}")
        subprocess.run(cmd, check=True, env=env)
        print("[INFO] Yosys synthesis completed.")
    except subprocess.CalledProcessError as e:
        print(f"[ERROR] Yosys synthesis failed with return code {e.returncode}")
        raise e

    # 4) (Optional) Parse logs or reports to collect “metrics.”
    #    For example, parse a 'stat.rpt' or 'chk.rpt' for area/timing data.
    if os.path.isfile(area_report):
        cells, metrics['area'], metrics['num_wires'] = parse_area(area_report)
        metrics['gate_count']= sum(cell['count'] for cell in cells.values())
        metrics['comb_cells'] = sum(cell['count'] for name, cell in cells.items() if 'df' not in name)
        metrics['seq_cells'] = metrics['gate_count'] - metrics['comb_cells']
    
    if os.path.isfile(f"{area_report}_before_techmap"):
        cells, _, metrics['num_wires_before_techmap'] = parse_area(f"{area_report}_before_techmap")
        metrics['gate_count_before_techmap']= sum(cell['count'] for cell in cells.values())
    
    has_clk, clk_port = has_clk_signal(design)
    print(has_clk)
    print(clk_port)
    
    _, delay_sdc, power_sdc = get_sdc(
        has_clk=has_clk, 
        clk_port=clk_port, 
        target_clock_period=target_clock_period
    )
    opensta_script = f"""
        read_liberty {liberty}
        read_verilog {output_verilog}
        link_design {top_module}
        {delay_sdc};
        report_checks -sort_by_slack -path_delay max -fields {{slew cap input nets fanout}} -format full_clock_expanded -group_count 1 > {timing_report}
        {power_sdc}
        set_power_activity -global -activity 0.000000001
        report_power > {power_report}
    """

    sta_executable = shutil.which("sta")
    if sta_executable:
        opensta_command = [sta_executable]
    else:
        print("OpenSTA not found on the system. Running within Singularity container.")
        opensta_command = f"singularity exec  --bind /oscar/data/sreda/mabdelat/.volare:/oscar/data/sreda/mabdelat/.volare {singularity_image} sta "

    # Run STA
    try: 
        sta_log = open(os.path.join(log_dir, f"{file_name}_sta.log"), 'w')
        sta_err_log = open(os.path.join(log_dir, f"{file_name}_sta_err.log"), 'w')

        process = subprocess.run(
            opensta_command, 
            input=opensta_script, 
            timeout=60*4,
            universal_newlines=True, 
            shell=True, 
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

    if os.path.isfile(timing_report):
        metrics['delay'] = parse_delay(timing_report) 
    
    if os.path.isfile(power_report):
        power = parse_power(power_report)
        metrics['static_power'] = power['static']
        metrics['switching_power'] = power['switching']
        metrics['internal_power'] = power['internal']
        metrics['total_power'] = power['total']


    return metrics



def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--design', type=str, help="Path to RTL design", default=None)
    parser.add_argument('--strategy', type=str, help="Synthesis strategy", default="AREA 0")
    parser.add_argument('--liberty', type=str, help="Liberty file to use for synthesis", default="sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib")
    parser.add_argument('--target_clock_period', type=int, help="Target clock period in ns", default=20)
    parser.add_argument('--output_dir', type=str, help="Path to output data dir", default="./output")

    args = parser.parse_args()

    design = args.design 
    strategy = args.strategy
    liberty = args.liberty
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
    
    metrics = run_synth(
        design=design, 
        liberty=liberty, 
        target_clock_period=target_clock_period, 
        output_dir=output_dir,
        strategy=strategy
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