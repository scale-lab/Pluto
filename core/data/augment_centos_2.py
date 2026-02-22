#!/usr/bin/env python3
# Copyright (c) 2025, SCALE Lab, Brown University
# All rights reserved.
#
# BSD-style license (see LICENSE in project root).
"""
CentOS7-safe, self-contained JSON augmentation script:
- Reads a JSON dict dataset (keyed by sample name)
- For each entry, synthesizes variants (unopt/opt_area/opt_delay/opt_power) with Cadence Genus
- Attaches synth_metrics {area, delay, power} per variant
- Avoids importing datasets/pyarrow or any Pluto repo modules.

Timeout behavior:
- Each Genus run (local or remote) is capped at 10 minutes (600s).
- If a run exceeds the timeout, we record an error for that variant and move on.

Assumptions:
- $PDK_ROOT is set if --liberty is relative.
- Genus is either:
    (A) available locally on PATH as `genus`, OR
    (B) available remotely via SSH (configure --remote_* args)
"""

import os
import sys
import re
import json
import time
import shutil
import csv
import argparse
import pathlib
import tempfile
import subprocess


# -----------------------------
# Global settings
# -----------------------------

# Hard timeout per Genus run (10 minutes)
GENUS_TIMEOUT_SEC = 600


# -----------------------------
# Helpers
# -----------------------------

def ensure_dir(path: str) -> None:
    pathlib.Path(path).mkdir(parents=True, exist_ok=True)

def read_json_file(path: str):
    with open(path, "r", encoding="utf-8") as f:
        return json.load(f)

def write_json_file(path: str, obj) -> None:
    tmp = path + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump(obj, f, indent=2)
    os.replace(tmp, path)

def materialize_verilog(candidate_value: str, out_dir: str, stem: str) -> str:
    """
    If candidate_value is a path to an existing file, return it.
    Otherwise treat it as Verilog text, write it to out_dir/stem.v and return that path.
    """
    if candidate_value and isinstance(candidate_value, str) and os.path.exists(candidate_value) and os.path.isfile(candidate_value):
        return os.path.abspath(candidate_value)

    ensure_dir(out_dir)
    out_path = os.path.join(out_dir, f"{stem}.v")
    with open(out_path, "w", encoding="utf-8") as f:
        f.write(candidate_value if candidate_value is not None else "")
    return out_path

def has_clk_signal(verilog_path: str):
    """
    Heuristic: detect presence of a clock-like input port.
    Returns (has_clk: bool, clk_name: str or None)
    """
    try:
        txt = open(verilog_path, "r", encoding="utf-8", errors="ignore").read()
    except Exception:
        return (False, None)

    # Try to locate module port declarations (heuristic)
    clk_candidates = ["clk", "clock", "CLK", "Clock", "CK", "ck"]
    for name in clk_candidates:
        # match: input ... clk;  OR input wire clk, ...
        pat = re.compile(r"\binput\b[^;,\n]*\b" + re.escape(name) + r"\b", re.MULTILINE)
        if pat.search(txt):
            return (True, name)

    # Also handle ANSI-style: module m(input clk, ...);
    for name in clk_candidates:
        pat = re.compile(
            r"\bmodule\b\s+\w+\s*\([^)]*\binput\b[^)]*\b" + re.escape(name) + r"\b",
            re.MULTILINE | re.DOTALL
        )
        if pat.search(txt):
            return (True, name)

    return (False, None)


# -----------------------------
# Genus report parsing
# -----------------------------

def parse_area_from_report(area_report_path: str):
    """
    Parse report_area output and return total area.
    Tries to detect 'total' line or sum of per-cell areas.
    """
    if not os.path.isfile(area_report_path):
        return None

    data = open(area_report_path, "r", encoding="utf-8", errors="ignore").read()

    # Try "total" style line:
    # Example pattern: "total  1234  5678.90"
    m = re.search(r"^total\s+\d+\s+([\d\.]+)\s*$", data, flags=re.MULTILINE)
    if m:
        try:
            return float(m.group(1))
        except Exception:
            pass

    # Fallback: sum third column of lines "cell instances area"
    pat = re.compile(r"^(\S+)\s+(\d+)\s+([\d\.]+)\s*$", re.MULTILINE)
    total = 0.0
    any_line = False
    for cell, inst, area in pat.findall(data):
        if cell == "total":
            continue
        try:
            total += float(area)
            any_line = True
        except Exception:
            continue

    return total if any_line else None

def parse_delay_from_timing(report_path: str):
    """
    Extract slack and treat delay := -slack (keeps your prior behavior, but supports float).
    """
    if not os.path.isfile(report_path):
        return None
    data = open(report_path, "r", encoding="utf-8", errors="ignore").read()

    # Match "Slack: = -12.34" or "Slack:=12"
    m = re.search(r"Slack:\s*=\s*(-?\d+(?:\.\d+)?)", data)
    if not m:
        return None
    try:
        slack = float(m.group(1))
        return -1.0 * slack
    except Exception:
        return None

def parse_power_total(report_path: str):
    """
    Parse report_power -by_libcell output.
    Tries to get the last 'Total' row with leakage/internal/switching/total.
    Returns total power (float) or None.
    """
    if not os.path.isfile(report_path):
        return None
    data = open(report_path, "r", encoding="utf-8", errors="ignore").read()

    num = r"(\d+(?:\.\d+)?(?:e[-+]\d+)?)"
    pat = re.compile(num + r"\s+" + num + r"\s+" + num + r"\s+" + num + r"\s+Total\b", re.IGNORECASE)
    matches = pat.findall(data)
    if not matches:
        return None
    leak, internal, switching, total = matches[-1]
    try:
        return float(total)
    except Exception:
        try:
            return float(leak) + float(internal) + float(switching)
        except Exception:
            return None


# -----------------------------
# Genus execution
# -----------------------------

def build_genus_tcl(design_basename: str, liberty_basename: str, clk_name: str, has_clk: bool, clk_period_ns: float):
    """
    Generate a TCL script that produces:
      area_analysis/<design>.txt
      delay_analysis/<design>.txt
      power_analysis/<design>.txt
      synth/<design>   (mapped)
    """
    if has_clk and clk_name:
        sdc = f"""
create_clock -name {clk_name} -period {clk_period_ns} [get_ports {clk_name}]
set_input_delay  -clock {clk_name} 0 [remove_from_collection [all_inputs] [get_ports {clk_name}]]
set_output_delay -clock {clk_name} 0 [all_outputs]
"""
    else:
        sdc = f"""
create_clock -name clk -period {clk_period_ns}
set_input_delay  -clock clk 0 [all_inputs]
set_output_delay -clock clk 0 [all_outputs]
"""

    tcl = f"""
read_libs {liberty_basename}
read_hdl -sv {design_basename}
elaborate
flatten
synthesize -to_generic -effort high
report_area  > area_analysis/{design_basename}.txt_before_techmap
report_gates > gate_analysis/{design_basename}.txt_before_techmap
syn_map
syn_opt
report_area  > area_analysis/{design_basename}.txt
report_gates > gate_analysis/{design_basename}.txt
write_hdl -mapped > synth/{design_basename}
{sdc}
report_timing > delay_analysis/{design_basename}.txt
report_power -by_libcell > power_analysis/{design_basename}.txt
exit
"""
    return tcl.strip() + "\n"

def run_genus_local(workdir: str):
    """
    Run Genus in workdir assuming run_genus.tcl exists. Enforced 10-minute timeout.
    """
    cmd = ["genus", "-abort_on_error", "-files", "run_genus.tcl", "-log", "genus.log"]
    try:
        subprocess.run(cmd, cwd=workdir, check=True, timeout=GENUS_TIMEOUT_SEC)
    except subprocess.TimeoutExpired as e:
        raise RuntimeError(f"Genus timeout after {GENUS_TIMEOUT_SEC} seconds") from e

def run_genus_remote(
    local_workdir: str,
    remote_user: str,
    remote_host: str,
    remote_dir: str,
    ssh_key: str,
    remote_genus_path: str,
    remote_license_env: str,
):
    """
    Copy local_workdir contents to remote, run genus with a 10-minute timeout, copy back.
    """
    ssh = ["ssh"]
    scp = ["scp"]
    if ssh_key:
        ssh += ["-i", ssh_key]
        scp += ["-i", ssh_key]

    # Create remote dir
    subprocess.run(ssh + [f"{remote_user}@{remote_host}", f"rm -rf {remote_dir} && mkdir -p {remote_dir}"], check=True)

    # Copy files to remote
    subprocess.run(scp + ["-r", local_workdir + "/.", f"{remote_user}@{remote_host}:{remote_dir}"], check=True)

    # Run genus remotely
    remote_cmd = (
        f"export PATH={remote_genus_path}:$PATH; "
        f"{remote_license_env} "
        f"cd {remote_dir} && genus -abort_on_error -files run_genus.tcl -log genus.log"
    )

    try:
        subprocess.run(ssh + [f"{remote_user}@{remote_host}", remote_cmd], check=True, timeout=GENUS_TIMEOUT_SEC)
    except subprocess.TimeoutExpired as e:
        # Best-effort kill of the specific run command on remote host
        kill_cmd = "pkill -f 'genus -abort_on_error -files run_genus.tcl' || true"
        subprocess.run(ssh + [f"{remote_user}@{remote_host}", kill_cmd], check=False)
        raise RuntimeError(f"Remote Genus timeout after {GENUS_TIMEOUT_SEC} seconds") from e

    # Copy results back
    tmp_pull = tempfile.mkdtemp(prefix="genus_pull_")
    try:
        subprocess.run(scp + ["-r", f"{remote_user}@{remote_host}:{remote_dir}/.", tmp_pull], check=True)
        # merge back
        for root, dirs, files in os.walk(tmp_pull):
            rel = os.path.relpath(root, tmp_pull)
            dst_root = os.path.join(local_workdir, rel) if rel != "." else local_workdir
            ensure_dir(dst_root)
            for d in dirs:
                ensure_dir(os.path.join(dst_root, d))
            for fn in files:
                shutil.copy2(os.path.join(root, fn), os.path.join(dst_root, fn))
    finally:
        shutil.rmtree(tmp_pull, ignore_errors=True)


def genus_synth_one(
    design_path: str,
    liberty_path: str,
    out_dir: str,
    clk_period_ns: float,
    remote: bool,
    remote_user: str,
    remote_host: str,
    ssh_key: str,
    remote_base_dir: str,
    remote_genus_path: str,
    remote_license_env: str,
):
    """
    Synthesize one verilog file, produce metrics dict:
      {"area": float or None, "delay": float or None, "total_power": float or None, "error": str or None}
    """
    ensure_dir(out_dir)

    # Subdirs consistent with your Genus script
    area_dir  = os.path.join(out_dir, "area_analysis")
    gate_dir  = os.path.join(out_dir, "gate_analysis")
    delay_dir = os.path.join(out_dir, "delay_analysis")
    power_dir = os.path.join(out_dir, "power_analysis")
    synth_dir = os.path.join(out_dir, "synth")
    log_dir   = os.path.join(out_dir, "log")
    for d in [area_dir, gate_dir, delay_dir, power_dir, synth_dir, log_dir]:
        ensure_dir(d)

    design_base  = os.path.basename(design_path)
    liberty_base = os.path.basename(liberty_path)

    # Copy inputs into workdir (Genus script expects basenames)
    shutil.copy2(design_path, os.path.join(out_dir, design_base))
    shutil.copy2(liberty_path, os.path.join(out_dir, liberty_base))

    has_clk, clk_name = has_clk_signal(design_path)
    tcl = build_genus_tcl(design_base, liberty_base, clk_name, has_clk, clk_period_ns)
    with open(os.path.join(out_dir, "run_genus.tcl"), "w", encoding="utf-8") as f:
        f.write(tcl)

    start = time.time()
    try:
        if not remote:
            run_genus_local(out_dir)
        else:
            job_id = f"genus_{int(time.time()*1000)}_{os.getpid()}"
            remote_dir = os.path.join(remote_base_dir.rstrip("/"), job_id)
            run_genus_remote(
                local_workdir=out_dir,
                remote_user=remote_user,
                remote_host=remote_host,
                remote_dir=remote_dir,
                ssh_key=ssh_key,
                remote_genus_path=remote_genus_path,
                remote_license_env=remote_license_env,
            )
    except subprocess.CalledProcessError as e:
        return {"area": None, "delay": None, "total_power": None, "error": f"Genus failed: {e}"}
    except Exception as e:
        return {"area": None, "delay": None, "total_power": None, "error": str(e)}
    finally:
        _ = time.time() - start

    # Parse outputs
    area_report   = os.path.join(area_dir,  f"{design_base}.txt")
    timing_report = os.path.join(delay_dir, f"{design_base}.txt")
    power_report  = os.path.join(power_dir, f"{design_base}.txt")

    area  = parse_area_from_report(area_report)
    delay = parse_delay_from_timing(timing_report)
    pwr   = parse_power_total(power_report)

    return {"area": area, "delay": delay, "total_power": pwr, "error": None}


# -----------------------------
# Main augmentation loop
# -----------------------------

def main():
    ap = argparse.ArgumentParser(description="Augment JSON dataset with Genus synthesis metrics (CentOS7-safe).")
    ap.add_argument("--json", default="./core/data/problemstb0.2.json", help="Input JSON (dict keyed by name).")
    ap.add_argument("--output_json", default="./core/data/problems_augmented_genus.json", help="Output JSON path.")
    ap.add_argument("--output_dir", default="./output", help="Output directory for logs/artifacts.")
    ap.add_argument(
        "--liberty",
        default="sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib",
        help="Liberty path relative to $PDK_ROOT or absolute."
    )
    ap.add_argument("--target_clock_period", type=float, default=20.0, help="Clock period (ns).")
    ap.add_argument("--variants", default="unopt,opt_area,opt_delay,opt_power", help="Comma-separated variants to synthesize.")
    ap.add_argument("--csv", default="", help="Optional CSV summary path (leave empty to skip).")

    # Remote execution toggles
    ap.add_argument("--force_remote", action="store_true", help="Force remote run even if genus exists locally.")
    ap.add_argument("--remote_user", default="manar", help="Remote SSH username.")
    ap.add_argument("--remote_host", default="scale01.engin.brown.edu", help="Remote SSH host.")
    ap.add_argument(
        "--ssh_key",
        default=os.path.expanduser("~/.ssh/id_test_scale01"),
        help="SSH private key path (empty to use default ssh agent)."
    )
    ap.add_argument("--remote_base_dir", default="/tmp/genus_jobs", help="Remote base dir for jobs.")
    ap.add_argument("--remote_genus_path", default="/local-disk/tools/Cadence/Genus/bin", help="Remote directory containing genus binary (added to PATH).")
    ap.add_argument(
        "--remote_license_env",
        default="export CDS_LIC_FILE=5280@eng-cadence.ad.brown.edu;",
        help="Remote license environment exports, as a shell snippet ending with ';'."
    )

    args = ap.parse_args()

    json_path = os.path.abspath(args.json)
    out_json  = os.path.abspath(args.output_json)
    output_dir = os.path.abspath(args.output_dir)
    ensure_dir(output_dir)

    # Resolve liberty
    if os.path.isabs(args.liberty):
        liberty = args.liberty
    else:
        pdk_root = os.getenv("PDK_ROOT")
        if not pdk_root:
            print("ERROR: --liberty is relative but $PDK_ROOT is not set.", file=sys.stderr)
            sys.exit(1)
        liberty = os.path.join(pdk_root, args.liberty)

    if not os.path.isfile(liberty):
        print(f"ERROR: Liberty file not found: {liberty}", file=sys.stderr)
        sys.exit(1)

    # Load data
    try:
        data = read_json_file(json_path)
    except Exception as e:
        print(f"ERROR: Failed to read JSON {json_path}: {e}", file=sys.stderr)
        sys.exit(1)

    if not isinstance(data, dict):
        print("ERROR: Expected top-level JSON to be a dict keyed by sample name.", file=sys.stderr)
        sys.exit(1)

    variants = [v.strip() for v in args.variants.split(",") if v.strip()]
    if not variants:
        print("ERROR: No variants specified.", file=sys.stderr)
        sys.exit(1)

    # Decide local vs remote
    local_has_genus = shutil.which("genus") is not None
    use_remote = args.force_remote or (not local_has_genus)

    if use_remote:
        print(f"[info] Using remote Genus on {args.remote_host} (local genus found? {local_has_genus})")
    else:
        print("[info] Using local Genus (genus found on PATH)")

    # Optional CSV summary
    csv_writer = None
    csv_f = None
    if args.csv:
        csv_path = os.path.abspath(args.csv)
        ensure_dir(os.path.dirname(csv_path))
        csv_f = open(csv_path, "w", newline="", encoding="utf-8")
        csv_writer = csv.writer(csv_f)
        csv_writer.writerow(["sample", "variant", "area", "delay", "power", "error"])

    tmp_root = os.path.join(output_dir, "tmp_synth")
    ensure_dir(tmp_root)

    try:
        for name, sample in data.items():
            if not isinstance(sample, dict):
                continue

            sample_tmp = os.path.join(tmp_root, name.replace(os.sep, "_"))
            ensure_dir(sample_tmp)

            # Materialize variant verilog files
            vpaths = {}
            for key in variants:
                if key in sample and sample[key] is not None:
                    vpaths[key] = materialize_verilog(sample[key], sample_tmp, key)

            synth_metrics = sample.setdefault("synth_metrics", {})

            for key, vpath in vpaths.items():
                per_variant_out = os.path.join(output_dir, key, name.replace(os.sep, "_"))
                ensure_dir(per_variant_out)

                metrics = genus_synth_one(
                    design_path=vpath,
                    liberty_path=liberty,
                    out_dir=per_variant_out,
                    clk_period_ns=float(args.target_clock_period),
                    remote=use_remote,
                    remote_user=args.remote_user,
                    remote_host=args.remote_host,
                    ssh_key=args.ssh_key if args.ssh_key else "",
                    remote_base_dir=args.remote_base_dir,
                    remote_genus_path=args.remote_genus_path,
                    remote_license_env=args.remote_license_env,
                )

                if metrics.get("error"):
                    synth_metrics[key] = {"area": None, "delay": None, "power": None, "error": metrics["error"]}
                    print(f"[{name}] {key}: synthesis failed: {metrics['error']}", file=sys.stderr)
                else:
                    synth_metrics[key] = {
                        "area": metrics.get("area"),
                        "delay": metrics.get("delay"),
                        "power": metrics.get("total_power"),
                    }
                    print(f"[{name}] {key}: area={metrics.get('area')} delay={metrics.get('delay')} power={metrics.get('total_power')}")

                if csv_writer:
                    csv_writer.writerow([
                        name,
                        key,
                        synth_metrics[key].get("area"),
                        synth_metrics[key].get("delay"),
                        synth_metrics[key].get("power"),
                        synth_metrics[key].get("error"),
                    ])

        write_json_file(out_json, data)
        print(f"[done] Wrote updated JSON to: {out_json}")

    finally:
        if csv_f:
            csv_f.close()


if __name__ == "__main__":
    main()
