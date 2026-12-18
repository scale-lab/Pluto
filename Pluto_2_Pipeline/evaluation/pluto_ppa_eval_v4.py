#!/usr/bin/env python3
"""Paired specification-to-RTL final evaluation: Max's generation prompt and EQY strategy,
plus original Pluto Yosys/OpenSTA synthesis. Python 3.9 compatible."""
import argparse
import csv
import hashlib
import json
import math
import os
from pathlib import Path
import re
import subprocess
import sys
import shutil
import time

BASE = Path('/oscar/data/sreda/mcairo')
PLUTO = BASE / 'Pluto'
CAD = BASE / 'oss-cad-suite/environment'
CONTAINER = Path('/oscar/data/sreda/mabdelat/Pluto/sing.sif')
LIBERTY = Path('/oscar/data/sreda/mabdelat/.volare/volare/sky130/versions/bdc9412b3e468c102d01b7cf6337be06ec6e9c9a/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib')
VERILOG_SYSTEM = """Your role is to generate Verilog from the provided natural language specifications.

Rules:
Output ONLY the generated Verilog code. Do not include any intro, outro, or commentary.
"""
METRICS = ('area', 'delay', 'total_power', 'gate_count')
PILOT = ['easy/counting_ones', 'easy/piso_shift_register', 'easy/gray_code_to_binary',
         'medium/Prob082_lfsr32', 'medium/rtllm_fixed_point_adder', 'medium/pipelined_fir',
         'hard/Prob110_fsm2', 'hard/gray_code_counter', 'hard/multibit_fifo']


def save_json(path, obj):
    path.write_text(json.dumps(obj, indent=2, default=float, allow_nan=False) + '\n', encoding='utf-8')


def generate(client, model, spec, directory, max_tokens):
    response = client.chat.completions.create(
        model=model, temperature=0, max_tokens=max_tokens,
        messages=[{'role': 'system', 'content': VERILOG_SYSTEM},
                  {'role': 'user', 'content': spec}])
    choice = response.choices[0]
    raw = choice.message.content or ''
    (directory / 'raw_response.txt').write_text(raw, encoding='utf-8')
    save_json(directory / 'generation.json', {
        'model_requested': model, 'model_returned': response.model,
        'response_id': response.id, 'finish_reason': choice.finish_reason,
        'temperature': 0, 'max_tokens': max_tokens,
        'usage': response.usage.model_dump() if response.usage else None})
    if choice.finish_reason != 'stop':
        raise ValueError('Incomplete generation: ' + str(choice.finish_reason))
    code = raw.strip()
    if code.startswith('```'):
        code = '\n'.join(line for line in code.splitlines() if not line.startswith('```'))
    if not re.search(r'\bmodule\s+', code) or not re.search(r'\bendmodule\b', code):
        raise ValueError('Response does not contain a complete Verilog module')
    path = directory / 'generated.v'
    path.write_text(code + '\n', encoding='utf-8')
    return path


def valid(value):
    return isinstance(value, (int, float)) and math.isfinite(value) and value >= 0


def synthesize(rtl, directory, args):
    # One writable workspace per run; preserve Pluto's relative map/helper paths.
    workspace = args.output_dir / '_synth_workspace'
    workspace.mkdir(exist_ok=True)
    for name, target in [('core', args.pluto_root / 'core'), ('sing.sif', args.container)]:
        link = workspace / name
        if not link.is_symlink():
            link.symlink_to(target)
        if link.resolve() != target.resolve():
            raise RuntimeError('Unexpected workspace link: ' + str(link))
    env = os.environ.copy()
    env.pop('SINGULARITY_BINDPATH', None)
    env.pop('SINGULARITY_BIND', None)
    env.pop('APPTAINER_BIND', None)
    bindings = dict.fromkeys([str(Path.home()), str(Path.home().resolve()),
                              '/oscar/data/sreda', str(args.output_dir),
                              str(args.pluto_root), str(args.container.parent),
                              str(args.liberty.parent)])
    env.update(PATH=str(Path(sys.executable).parent) + ':/usr/bin:/bin',
               PYTHONPATH=str(args.pluto_root), PYTHONDONTWRITEBYTECODE='1',
               MPLBACKEND='Agg',
               APPTAINER_BINDPATH=','.join(p + ':' + p for p in bindings))
    cmd = [sys.executable, str(Path(__file__).resolve()), '--synth-worker',
           str(rtl), str(directory), str(args.liberty), str(args.container), str(args.clock_period)]
    with (directory / 'synthesis_driver.log').open('w') as log:
        result = subprocess.run(cmd, cwd=workspace, env=env, stdout=log,
                                stderr=subprocess.STDOUT, timeout=600)
    path = directory / 'metrics.json'
    if result.returncode or not path.is_file():
        raise RuntimeError('Synthesis driver failed; see synthesis_driver.log')
    return json.loads(path.read_text())


def synth_worker(argv):
    from core.synth.yosys import yosys_synth
    rtl, out, liberty, image, period = argv
    directory = Path(out)
    metrics = yosys_synth(design=rtl, liberty=liberty, target_clock_period=int(period),
                          output_dir=str(directory / 'synthesis'), singularity_image=image)
    # Convert nonfinite values into null rather than misleading valid measurements.
    metrics = {k: (float(v) if math.isfinite(float(v)) else None) for k, v in metrics.items()}
    save_json(directory / 'metrics.json', metrics)
    print(json.dumps(metrics, indent=2))


def equivalence(v1, v2, directory, cad):
    directory.mkdir()
    # Same group-all, SAT depth 20, SBY SMT strategy as Max's equiv.py.
    # Auto-top replaces explicit module-name arguments; no RTL edits are made.
    config = f'''[gold]
read_verilog -sv {v1}
hierarchy -check -auto-top
rename -top top

[gate]
read_verilog -sv {v2}
hierarchy -check -auto-top
rename -top top

[script]
prep -top top
memory_map

[collect top]
group *

[strategy sat]
use sat
depth 20

[strategy prove]
use sby
engine smtbmc
'''
    (directory / 'run.eqy').write_text(config, encoding='utf-8')
    with (directory / 'eqy.log').open('w') as log:
        try:
            result = subprocess.run(['bash', '-c', 'source "$1" && timeout 300s eqy -d results -f run.eqy', 'bash', str(cad)],
                                    cwd=directory, stdout=log, stderr=subprocess.STDOUT, timeout=330)
        except subprocess.TimeoutExpired:
            return 'TIMEOUT', None
    code = result.returncode
    return {0: 'PROVED_EQUIVALENT', 2: 'FAILED_PROOF', 124: 'TIMEOUT'}.get(code, 'ERROR'), code


def inspect_rtl(rtl, directory, cad):
    """Elaborate default configuration; use Yosys JSON, not regex on RTL."""
    script = directory / 'interface.ys'
    output = directory / 'interface_raw.json'
    script.write_text(f'read_verilog -sv "{rtl}"\nhierarchy -check -auto-top\nproc\nwrite_json "{output}"\n')
    log = directory / 'interface.log'
    try:
        with log.open('w') as f:
            r = subprocess.run(['bash','-c','source "$1" && yosys -s "$2"','bash',str(cad),str(script)],
                               cwd=directory,stdout=f,stderr=subprocess.STDOUT,timeout=120)
        message = log.read_text(errors='replace')
        if r.returncode or not output.is_file():
            status = 'SYNTAX_ERROR' if re.search(r'syntax error|parse error',message,re.I) else 'ELABORATION_ERROR'
            return {'status':status}
        modules = json.loads(output.read_text())['modules']
        tops = [m for m in modules.values() if str(m.get('attributes',{}).get('top','0')).strip('0') == '1']
        if len(tops)!=1: raise ValueError('Expected one elaborated top')
        top = tops[0]
        ports = {n:{'direction':v['direction'],'width':len(v['bits']), 'offset':v.get('offset',0),
                    'upto':v.get('upto',0),'signed':v.get('signed',0)} for n,v in top['ports'].items()}
        result = {'status':'OK','ports':ports,'parameter_defaults':top.get('parameter_default_values',{})}
        save_json(directory/'interface.json',result)
        return result
    except Exception as e:
        return {'status':'INSPECTION_ERROR','error':str(e)}


def classify(row, inspections, base):
    a,b = (inspections.get(v, {}) for v in ('v1','v2'))
    for v, d in [('v1',a),('v2',b)]:
        row[v+'_rtl_valid'] = {'OK':'YES','SYNTAX_ERROR':'NO'}.get(d.get('status'),'UNKNOWN')
        row[v+'_rtl_check'] = d.get('status','NOT_RUN')
    both = a.get('status') == b.get('status') == 'OK'
    row['interface_match'] = ('YES' if a['ports']==b['ports'] else 'NO') if both else 'UNKNOWN'
    row['parameter_defaults_match'] = ('YES' if a['parameter_defaults']==b['parameter_defaults'] else 'NO') if both else 'UNKNOWN'
    path = base/'equivalence/eqy.log'
    log = path.read_text(errors='replace') if path.is_file() else ''
    old = row['equivalence']
    if 'SYNTAX_ERROR' in (a.get('status'),b.get('status')) or re.search(r'syntax error|parse error',log,re.I):
        row['equivalence']='RTL_SYNTAX_ERROR'
    elif old != 'PROVED_EQUIVALENT' and (row['interface_match']=='NO' or re.search(r'no matching port|port.*(?:mismatch|different width)',log,re.I)):
        row['equivalence']='INTERFACE_MISMATCH'
    elif old=='FAILED_PROOF':
        # An unsuccessful proof alone does not establish a counterexample.
        row['equivalence']='INCONCLUSIVE'
    elif old=='ERROR': row['equivalence']='TOOL_ERROR'
    row['ppa_comparable'] = 'YES' if (row['equivalence']=='PROVED_EQUIVALENT' and row['interface_match']=='YES' and row['parameter_defaults_match']=='YES' and row['v1_synthesis']==row['v2_synthesis']=='OK') else 'NO'
    reasons=[]
    if row['equivalence']!='PROVED_EQUIVALENT': reasons.append(row['equivalence'])
    for k in ('interface_match','parameter_defaults_match'):
        if row[k]!='YES': reasons.append(k+'='+row[k])
    for v in ('v1','v2'):
        if row[v+'_synthesis']!='OK': reasons.append(v+'_synthesis='+row[v+'_synthesis'])
    row['failure_reason']='; '.join(reasons)


def inventory(args):
    v1 = {p.relative_to(args.v1_root).parent.as_posix() for p in args.v1_root.glob('*/*/prompt.txt')}
    v2 = {p.relative_to(args.v2_root).parent.as_posix() for p in args.v2_root.glob('*/*/prompt.txt')}
    if args.all or args.repaired_only:
        if v1 != v2 or len(v1) != 116:
            raise ValueError(f'Expected matching 116 benchmarks; V1={len(v1)}, V2={len(v2)}, V1-only={sorted(v1-v2)}, V2-only={sorted(v2-v1)}')
        if args.repaired_only:
            changed = sorted(p for p in v1 if (args.v1_root/p/'prompt.txt').read_bytes() != (args.v2_root/p/'prompt.txt').read_bytes())
            if len(changed) != 52:
                raise ValueError(f'Expected 52 changed prompts, found {len(changed)}')
            for p in changed:
                if (args.v2_root/p/'original_prompt.txt').read_bytes() != (args.v1_root/p/'prompt.txt').read_bytes():
                    raise ValueError('Original prompt mismatch: '+p)
            return changed
        return sorted(v1)
    selected = list(dict.fromkeys(PILOT if args.pilot else args.problem or ['easy/basic_alu']))
    if not set(selected) <= v1 & v2:
        raise ValueError('Requested benchmark missing from one or both datasets: ' + str(set(selected)-(v1 & v2)))
    return selected


def reuse_reason(old, current_prompt, args, system_matches):
    """Return None only for a complete generation with matching provenance."""
    if not system_matches:
        return 'system prompt missing or different'
    try:
        if not all((old/n).is_file() for n in ('generated.v','prompt.txt','generation.json')):
            return 'prior complete generation missing'
        if (old/'prompt.txt').read_bytes() != current_prompt.read_bytes():
            return 'specification changed'
        meta = json.loads((old/'generation.json').read_text())
        if (meta.get('model_requested') != args.model or meta.get('max_tokens') != args.max_tokens
                or meta.get('temperature') != 0 or meta.get('finish_reason') != 'stop'):
            return 'generation settings or completion status differ'
        code = (old/'generated.v').read_text(encoding='utf-8')
        if not re.search(r'\bmodule\s+',code) or not re.search(r'\bendmodule\b',code):
            return 'prior RTL incomplete'
        return None
    except (OSError, ValueError, TypeError) as e:
        return 'prior generation metadata unreadable: '+str(e)


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--v1-root', type=Path, default=PLUTO / 'problems')
    p.add_argument('--v2-root', type=Path, default=Path.home() / 'pluto2/Pluto/problems')
    p.add_argument('--pluto-root', type=Path, default=PLUTO)
    p.add_argument('--liberty', type=Path, default=LIBERTY)
    p.add_argument('--container', type=Path, default=CONTAINER)
    p.add_argument('--cad-env', type=Path, default=CAD)
    p.add_argument('--output-dir', type=Path, required=True)
    p.add_argument('--model', default='gpt-4.1-mini')
    p.add_argument('--max-tokens', type=int, default=4096)
    p.add_argument('--clock-period', type=int, default=20)
    group = p.add_mutually_exclusive_group()
    group.add_argument('--problem', action='append', help='Difficulty/name; repeat to select more')
    group.add_argument('--all', action='store_true')
    group.add_argument('--repaired-only', action='store_true', help='Evaluate the 52 changed specifications')
    group.add_argument('--pilot', action='store_true', help='Nine selected benchmarks, three per difficulty')
    p.add_argument('--reuse-rtl-from', type=Path, help='Copy existing RTL and prompt snapshots from an earlier run; no API calls')
    p.add_argument('--reuse-available-from', type=Path, help='Reuse each matching RTL generation independently; generate missing or changed inputs')
    p.add_argument('--skip-eqy', action='store_true')
    p.add_argument('--dry-run', action='store_true')
    args = p.parse_args()
    for key in ('v1_root','v2_root','pluto_root','liberty','container','cad_env','output_dir'):
        setattr(args, key, getattr(args,key).expanduser().resolve())
    if args.reuse_rtl_from and args.reuse_available_from:
        raise ValueError('Choose only one reuse option')
    prior = args.reuse_rtl_from or args.reuse_available_from
    if prior:
        prior = prior.expanduser().resolve()
        if not prior.is_dir():
            raise FileNotFoundError(prior)
    if args.reuse_rtl_from and not (args.problem or args.pilot or args.all or args.repaired_only):
        args.problem = sorted(str(p.parent.parent.relative_to(prior))
                              for p in prior.glob('*/*/v1/generated.v'))
        if not args.problem:
            raise ValueError('No existing V1 RTL found')
    problems = inventory(args)
    reuse = {}
    system_matches = bool(prior and (prior/'system_prompt.txt').is_file()
                          and (prior/'system_prompt.txt').read_text(encoding='utf-8') == VERILOG_SYSTEM)
    for problem in problems:
        for version, root in [('v1',args.v1_root),('v2',args.v2_root)]:
            old = prior/problem/version if prior else None
            reason = 'no prior run supplied'
            if old:
                reason = reuse_reason(old, root/problem/'prompt.txt', args, system_matches)
                if reason is None:
                    reuse[problem,version] = old
                elif args.reuse_rtl_from:
                    raise ValueError(f'Cannot reuse {problem}/{version}: {reason}')
            print(f'{problem}/{version}: '+('REUSE' if reason is None else 'GENERATE ('+reason+')'), flush=True)
    planned = 2*len(problems)-len(reuse)
    print(f'{len(problems)} paired benchmarks; {planned} planned RTL generations', flush=True)
    for version in ('v1','v2'):
        count = sum(v == version for _,v in reuse)
        print(f'{version}: {count} reused, {len(problems)-count} new generations', flush=True)
    if args.dry_run:
        return
    for path in (args.pluto_root, args.liberty, args.container):
        if not path.exists(): raise FileNotFoundError(path)
    if not args.cad_env.is_file(): raise FileNotFoundError(args.cad_env)
    client = None
    if planned:
        if not os.getenv('OPENAI_API_KEY'): raise RuntimeError('OPENAI_API_KEY is not set')
        from openai import OpenAI
        client = OpenAI(timeout=120, max_retries=2)
    args.output_dir.mkdir(parents=True, exist_ok=False)
    (args.output_dir/'system_prompt.txt').write_text(VERILOG_SYSTEM, encoding='utf-8')
    save_json(args.output_dir/'run_config.json', {**{k: str(v) if isinstance(v,Path) else v for k,v in vars(args).items()}, 'temperature':0, 'problems':problems})
    columns = ['benchmark','v1_generation','v2_generation','v1_synthesis','v2_synthesis','equivalence','eqy_exit_code']
    columns += ['v1_rtl_valid','v2_rtl_valid','v1_rtl_check','v2_rtl_check','interface_match','parameter_defaults_match','ppa_comparable','failure_reason']
    for key in METRICS:
        columns += ['v1_'+key, 'v2_'+key, key+'_improvement_pct']
    with (args.output_dir/'comparison.csv').open('w', newline='') as f:
        writer = csv.DictWriter(f, fieldnames=columns); writer.writeheader(); f.flush()
        for i, problem in enumerate(problems,1):
            print(f'[{i}/{len(problems)}] {problem}',flush=True)
            base = args.output_dir / problem
            row = {'benchmark':problem, 'equivalence':'NOT_RUN'}
            rtl = {}; measurements = {}; inspections = {}
            for version, root in [('v1',args.v1_root),('v2',args.v2_root)]:
                d = base / version; d.mkdir(parents=True)
                old = reuse.get((problem,version))
                source = (root/problem/'prompt.txt').read_bytes()
                (d/'prompt.txt').write_bytes(source)
                save_json(d/'input.json', {'sha256':hashlib.sha256(source).hexdigest(), 'reused_from':str(old) if old else None})
                row[version+'_generation']='FAILED'; row[version+'_synthesis']='NOT_RUN'
                try:
                    if old:
                        print(f'  {version}: reusing RTL', flush=True)
                        for name in ('generated.v', 'raw_response.txt', 'generation.json'):
                            if (old/name).is_file(): shutil.copy2(old/name, d/name)
                        rtl[version] = d/'generated.v'
                        row[version+'_generation']='REUSED'
                    else:
                        print(f'  {version}: generating RTL',flush=True)
                        rtl[version] = generate(client,args.model,source.decode('utf-8'),d,args.max_tokens)
                        row[version+'_generation']='OK'
                except Exception as e:
                    (d/'generation_error.txt').write_text(str(e)); print(f'  {version}: generation failed',flush=True); continue
                inspections[version] = inspect_rtl(rtl[version],d,args.cad_env)
                try:
                    print(f'  {version}: measuring PPA',flush=True)
                    m = synthesize(rtl[version],d,args); measurements[version]=m
                    row[version+'_synthesis']='OK' if all(valid(m.get(k)) for k in METRICS[:3]) else 'INCOMPLETE'
                    for k in METRICS:
                        if valid(m.get(k)): row[version+'_'+k]=m[k]
                except Exception as e:
                    row[version+'_synthesis']='ERROR'; (d/'synthesis_error.txt').write_text(str(e)); print(f'  {version}: synthesis failed',flush=True)
            for key in METRICS:
                a,b = (measurements.get(v,{}).get(key) for v in ('v1','v2'))
                if valid(a) and valid(b) and a>0: row[key+'_improvement_pct']=100*(a-b)/a
            if len(rtl)==2 and not args.skip_eqy:
                print('  EQY: comparing generated RTL',flush=True)
                try:
                    row['equivalence'],row['eqy_exit_code']=equivalence(rtl['v1'],rtl['v2'],base/'equivalence',args.cad_env)
                except Exception as e:
                    row['equivalence']='ERROR'; (base/'equivalence_error.txt').write_text(str(e))
            classify(row,inspections,base)
            if row['ppa_comparable'] != 'YES':
                for key in METRICS:
                    row.pop(key+'_improvement_pct', None)
            writer.writerow(row); f.flush(); save_json(base/'comparison.json',row)
            print(json.dumps(row,indent=2),flush=True)
    print('Results:', args.output_dir/'comparison.csv',flush=True)
    with (args.output_dir/'comparison.csv').open() as f:
        rows = list(csv.DictReader(f))
    complete = sum(r['v1_synthesis'] == r['v2_synthesis'] == 'OK' for r in rows)
    print(f'Complete PPA pairs: {complete}/{len(problems)}', flush=True)
    from collections import Counter
    summary = {'benchmarks':len(rows),'complete_ppa_pairs':complete,'equivalence':dict(Counter(r['equivalence'] for r in rows)), 'comparable_pairs':sum(r['ppa_comparable']=='YES' for r in rows)}
    from statistics import mean, median
    for version in ('v1','v2'):
        summary[version] = {
            'generation':dict(Counter(r[version+'_generation'] for r in rows)),
            'synthesis':dict(Counter(r[version+'_synthesis'] for r in rows)),
            'synthesis_success_rate_pct':100*sum(r[version+'_synthesis']=='OK' for r in rows)/len(rows) if rows else None}
    summary['comparable_improvements'] = {}
    for key in METRICS:
        values = [float(r[key+'_improvement_pct']) for r in rows
                  if r['ppa_comparable']=='YES' and r[key+'_improvement_pct']]
        summary['comparable_improvements'][key] = {
            'n':len(values), 'mean_pct':mean(values) if values else None,
            'median_pct':median(values) if values else None,
            'improved':sum(v>0 for v in values), 'unchanged':sum(v==0 for v in values),
            'worsened':sum(v<0 for v in values)}
    save_json(args.output_dir/'summary.json',summary)
    print(json.dumps(summary,indent=2),flush=True)
    # Invalid RTL is an experimental outcome, not a batch execution failure.


if __name__ == '__main__':
    if len(sys.argv)>1 and sys.argv[1]=='--synth-worker': synth_worker(sys.argv[2:])
    else: main()
