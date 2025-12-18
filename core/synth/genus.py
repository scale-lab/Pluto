# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.

# This source code is licensed under the BSD-style license found in the
# LICENSE file in the root directory of this source tree. 
"""Runs synthesis with Cadence Genus and reports area/delay/power
"""
import re 
import os
import sys
import csv 
import time
import shutil
import tempfile
import argparse 
import subprocess
import numpy as np 

from core.utils import get_logger 
from core.synth.utils import has_clk_signal


def parse_area(area_report):
    cells = {}
    total_area = -1 
   
    with open(area_report, 'r') as file:
        data = file.read()
        
    pattern = re.compile(r"^(\S+)\s+(\d+)\s+([\d\.]+)", re.MULTILINE)
    matches = pattern.findall(data)
    
    area_sum = 0.0 
    for gate_type, instances, area in matches: 
        if gate_type == 'total':
            total_area = float(area) 
            break 
        area_sum += float(area) 
        
        if float(instances) != 0: 
            cell_area = float(area) / float(instances)
        else:
            cell_area = 0.0
        cells[gate_type] = {'count': float(instances), 'area': cell_area}
    
    if total_area != -1: 
        assert np.isclose(area_sum, total_area, rtol=0.0001)
   
    return cells, total_area   

def parse_delay(report):
    delay = None 
    with open(report, 'r') as file:
        file_content = file.read()
        slack_pattern = re.compile(r"Slack:\s*=\s*(-?\d+)")
        match = slack_pattern.search(file_content)
        if match:
            delay = -1*float(match.group(1))
    return delay 


def parse_power(report):
    power = {'leakage': None, 'internal': None, 'switching': None, 'total': None} 
    with open(report, 'r') as file:
        file_content = file.read()
        power_pattern = re.compile(r'(\d+\.\d+e[-+]\d+)\s+(\d+\.\d+e[-+]\d+)\s+(\d+\.\d+e[-+]\d+)\s+(\d+\.\d+e[-+]\d+)\s+Total\s+N')
        matches = power_pattern.findall(file_content)
        if matches:
            for i, power_type in enumerate(['leakage', 'internal', 'switching', 'total']): 
                power[power_type] = float(matches[-1][i])

            total_power = power['leakage'] + power['internal'] + power['switching']
            assert np.isclose(power['total'], total_power, rtol=0.0001)

    return power 


def genus_synth(design, liberty, output_dir):

    metrics = {
        'area': -1, 'gate_count': -1, 'gate_count_before_techmap': -1,
        'num_wires': -1, 'num_wires_before_techmap': -1,
        'comb_cells': -1, 'seq_cells': -1, 'delay': -1,
        'static_power': -1, 'switching_power': -1,
        'internal_power': -1, 'total_power': -1, 'time': -1
    }

    file_name = os.path.basename(design)
    has_clk, clk_name = has_clk_signal(design)

    # Local paths
    area_dir = os.path.join(output_dir, "area_analysis")
    gate_dir = os.path.join(output_dir, "gate_analysis")
    delay_dir = os.path.join(output_dir, "delay_analysis")
    power_dir = os.path.join(output_dir, "power_analysis")
    verilog_dir = os.path.join(output_dir, "synth")
    log_dir = os.path.join(output_dir, "log")

    for d in [area_dir, gate_dir, delay_dir, power_dir, verilog_dir, log_dir]:
        os.makedirs(d, exist_ok=True)

    output_verilog = os.path.join(verilog_dir, file_name)
    area_report = os.path.join(area_dir, f"{file_name}.txt")
    gate_report = os.path.join(gate_dir, f"{file_name}.txt")
    timing_report = os.path.join(delay_dir, f"{file_name}.txt")
    power_report = os.path.join(power_dir, f"{file_name}.txt")

    if has_clk:
        sdc_timing = f"""
            create_clock -name {clk_name} -period 0 [get_ports {clk_name}]; 
            set_input_delay -clock {clk_name} 0 [remove_from_collection [all_inputs] [get_ports {clk_name}]]; 
            set_output_delay -clock {clk_name} 0 [all_outputs];
        """
    else: 
        sdc_timing = f"""
            create_clock -name clk -period 0;
            set_input_delay -clock clk 0 [all_inputs]; 
            set_output_delay -clock clk 0 [all_outputs]; 
        """

    genus_script = f'''
        read_libs {os.path.basename(liberty)};
        read_hdl -sv {os.path.basename(design)};
        elaborate;
        flatten;
        synthesize -to_generic -effort high;
        report_area > area_analysis/{file_name}.txt_before_techmap;
        report_gates > gate_analysis/{file_name}.txt_before_techmap;
        syn_map;
        syn_opt;
        report_area > area_analysis/{file_name}.txt;
        report_gates > gate_analysis/{file_name}.txt;
        write_hdl -mapped > synth/{file_name};
        {sdc_timing}
        report_timing > delay_analysis/{file_name}.txt;
        report_power -by_libcell > power_analysis/{file_name}.txt;
        exit;
    '''

    genus_path = shutil.which("genus")
    start = time.time()

    if genus_path:
        print("Genus found locally — running locally")
        shutil.copy2(design, os.path.join(output_dir, os.path.basename(design)))
        shutil.copy2(liberty, os.path.join(output_dir, os.path.basename(liberty)))
        tcl_path = os.path.join(output_dir, "run_genus.tcl")
        with open(tcl_path, "w") as f:
            f.write(genus_script)

        try:
            subprocess.run([
                "genus", "-abort_on_error", "-files", "run_genus.tcl", "-log", "genus.log"
            ], check=True, cwd=output_dir)
        except subprocess.CalledProcessError:
            print("Genus failed locally.")
            return metrics

    else:
        print("Genus not found locally — running on scale01 remotely")

        username = "manar"
        ssh_key = os.path.expanduser("~/.ssh/id_test_scale01")
        job_id = f"job_123"
        remote_dir = f"/tmp/genus_jobs/{job_id}"
        local_tmp = tempfile.mkdtemp()

        for subdir in ["area_analysis", "gate_analysis", "delay_analysis", "power_analysis", "synth", "log"]:
            os.makedirs(os.path.join(local_tmp, subdir), exist_ok=True)

        shutil.copy2(design, os.path.join(local_tmp, os.path.basename(design)))
        shutil.copy2(liberty, os.path.join(local_tmp, os.path.basename(liberty)))
        with open(os.path.join(local_tmp, "run_genus.tcl"), "w") as f:
            f.write(genus_script)

        subprocess.run([
            "ssh", "-i", ssh_key, f"{username}@scale01.engin.brown.edu",
            f"rm -rf {remote_dir} && mkdir -p {remote_dir}/output"
        ], check=True)

        subprocess.run([
            "scp", "-i", ssh_key, "-r", f"{local_tmp}/.",
            f"{username}@scale01.engin.brown.edu:{remote_dir}/output"
        ], check=True)

        try:
            subprocess.run([
                "ssh", "-i", ssh_key, f"{username}@scale01.engin.brown.edu",
                f"export PATH=/local-disk/tools/Cadence/Genus/bin:$PATH && "
                f"export CDS_LIC_FILE=5280@eng-cadence.ad.brown.edu && "
                f"cd {remote_dir}/output && genus -abort_on_error -files run_genus.tcl -log run.log"
            ], check=True)
        except subprocess.CalledProcessError:
            print("Genus failed on scale01.engin.brown.edu.")
            return metrics

        subprocess.run([
            "scp", "-i", ssh_key, "-r",
            f"{username}@scale01.engin.brown.edu:{remote_dir}/output/.",
            output_dir
        ], check=True)

        print("Contents of output_dir after SCP:")
        for root, dirs, files in os.walk(output_dir):
            for file in files:
                print(os.path.join(root, file))

    end = time.time()
    metrics["time"] = end - start

    if os.path.isfile(gate_report):
        cells, metrics['area'] = parse_area(gate_report)
        metrics['gate_count'] = sum(cell['count'] for cell in cells.values())
        metrics['comb_cells'] = sum(cell['count'] for name, cell in cells.items() if 'DF' not in name and 'df' not in name)
        metrics['seq_cells'] = metrics['gate_count'] - metrics['comb_cells']

    if os.path.isfile(f"{area_report}_before_techmap"):
        cells, _ = parse_area(f"{area_report}_before_techmap")
        metrics['gate_count_before_techmap'] = sum(cell['count'] for cell in cells.values())

    if os.path.isfile(timing_report):
        metrics['delay'] = parse_delay(timing_report)

    if os.path.isfile(power_report):
        power = parse_power(power_report)
        metrics['static_power'] = power['leakage']
        metrics['switching_power'] = power['switching']
        metrics['internal_power'] = power['internal']
        metrics['total_power'] = power['total']

    return metrics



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

    pdk_root = os.getenv("PDK_ROOT")
    if not pdk_root:
        print("PLEASE SET PDK_ROOT!!")
        sys.exit(0)

    liberty = os.path.join(pdk_root, liberty)

    logger = get_logger("genus.log")
    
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
       
    metrics = genus_synth(
        design=design,
        liberty=liberty,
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
    
  