#!/usr/bin/env python3
"""Install explicitly approved specification files; never commit or modify RTL."""
import argparse
import hashlib
import json
import subprocess
from pathlib import Path


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--repo', type=Path, default=Path('Pluto'))
    p.add_argument('--batch', type=Path, required=True)
    p.add_argument('--problem', required=True, help='e.g. easy/basic_alu')
    p.add_argument('--approved-dir', type=Path, required=True)
    p.add_argument('--apply', action='store_true', help='Without this, validate and preview only')
    a = p.parse_args()
    def require(ok, message):
        if not ok:
            p.error(message)
    parts = a.problem.split('/')
    require(len(parts) == 2 and parts[0] in ('easy','medium','hard') and parts[1] not in ('','.','..') and '\\' not in parts[1], 'Invalid benchmark path')
    repo = a.repo.resolve()
    def git(*args):
        return subprocess.check_output(['git','-C',str(repo),*args])
    require(git('branch','--show-current').strip() == b'version-2', 'Must be on version-2')
    rel = 'problems/' + a.problem
    dest = repo / rel
    require(dest.is_dir() and dest.resolve() == dest, 'Missing benchmark or symlinked directory')
    require(not git('status','--porcelain','--untracked-files=all','--',rel).strip(), 'Benchmark has uncommitted changes')
    src = a.batch / a.problem
    log = json.loads((src/'repair_log.json').read_text())
    require(log.get('original_findings',0) > 0, 'Zero NSE findings: leave benchmark untouched')
    original = git('show','main:'+rel+'/prompt.txt')
    require((src/'original_prompt.txt').read_bytes().rstrip(b'\r\n') == original.rstrip(b'\r\n'), 'Batch original differs from main')
    require((dest/'prompt.txt').read_bytes() == original, 'Current prompt differs from main; refusing overwrite')
    generated = (src/'generated_prompt.txt').read_bytes()
    approved = a.approved_dir
    report = json.loads((approved/'repair_report.json').read_text())
    require(report.get('benchmark') == a.problem and report.get('review_status') == 'APPROVED', 'Report must identify benchmark and explicitly record approval')
    require(report.get('original_findings') == log['original_findings'], 'Finding count mismatch')
    report['automated_repair_log'] = log
    report['rtl_modified'] = False
    files = {'original_prompt.txt':original,'generated_prompt.txt':generated,'prompt.txt':(approved/'prompt.txt').read_bytes(),'changes.md':(approved/'changes.md').read_bytes()}
    require(all(v.strip() for v in files.values()), 'Empty file')
    report['sha256'] = {k:hashlib.sha256(v).hexdigest() for k,v in files.items()}
    files['repair_report.json'] = (json.dumps(report,indent=2,ensure_ascii=False)+'\n').encode()
    for name in files:
        target = dest/name
        require(not target.is_symlink() and (name=='prompt.txt' or not target.exists()), 'Refusing overwrite: '+str(target))
    print('Benchmark:',a.problem,'| Findings:',log['original_findings'])
    for name in files: print('  '+('Replace ' if name=='prompt.txt' else 'Create  ')+str(dest/name))
    if not a.apply:
        print('Preview only. Add --apply after approval.'); return
    written=[]
    try:
        for name,data in files.items():
            written.append(name)
            (dest/name).write_bytes(data)
    except Exception:
        for name in written:
            if name=='prompt.txt': (dest/name).write_bytes(original)
            else: (dest/name).unlink(missing_ok=True)
        raise
    print(git('status','--short','--',rel).decode())
    print('No commit or push performed.')

if __name__=='__main__':
    main()
