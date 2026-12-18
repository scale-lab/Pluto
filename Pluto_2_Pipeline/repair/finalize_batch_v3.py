#!/usr/bin/env python3
"""Preview or finalize approved batches, committing each benchmark separately."""
import argparse
import json
import subprocess
import sys
from pathlib import Path

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--batch', required=True, choices=['01', '02', '03', '04'])
    p.add_argument('--apply', action='store_true')
    a = p.parse_args()
    repo = Path('Pluto').resolve()
    difficulty = {'01':'easy','02':'easy','03':'medium','04':'hard'}[a.batch]
    batch = Path('spec_repair_v8_9_batch' + a.batch)
    logs = {f.parent.name: json.loads(f.read_text()) for f in (batch/difficulty).glob('*/repair_log.json')}
    expected = {'01':20,'02':15,'03':43,'04':38}[a.batch]
    if len(logs) != expected:
        p.error(f'Expected {expected} benchmark logs; found {len(logs)}')
    names = sorted(n for n,v in logs.items() if v['original_findings'] > 0)
    if a.batch == '01':
        names = [n for n in names if n not in ('basic_alu','counting_ones')]
    def git(*args):
        return subprocess.check_output(['git','-C',str(repo),*args])
    if git('branch','--show-current').strip() != b'version-2':
        p.error('Must be on version-2')
    if git('status','--porcelain','--untracked-files=all').strip():
        p.error('Repository must be clean before batch finalization')
    def run(n, apply=False):
        cmd = [sys.executable,'finalize_benchmark.py','--repo',str(repo),'--batch',str(batch),'--problem',f'{difficulty}/{n}','--approved-dir',f'approved_repairs/{difficulty}/{n}']
        subprocess.run(cmd+(['--apply'] if apply else []),check=True)
    print(f'Batch {a.batch}: {len(names)} selected repairs; {len(logs)-sum(v["original_findings"]>0 for v in logs.values())} zero-finding benchmarks preserved.',flush=True)
    for n in names:
        run(n)
    if a.apply:
        for n in names:
            run(n,True)
            paths = [f'problems/{difficulty}/{n}/{f}' for f in ['prompt.txt','original_prompt.txt','generated_prompt.txt','changes.md','repair_report.json']]
            git('add','--',*paths)
            print(git('commit','-m',f'Repair {n} specification and document review','--',*paths).decode(),flush=True)
    print('Finished. No push performed.')

if __name__ == '__main__':
    main()
