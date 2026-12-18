#!/usr/bin/env python3
"""Pluto 2.0 specification repair v1: deterministic merge and grouping.
Python 3.9+, standard library only. No API calls or specification edits.
"""
import argparse
import csv
import json
from collections import Counter, defaultdict
from pathlib import Path

DECISION_FIELDS = {'problem','category','quote','max_explanation','original_specification','run_status','action','proposed_spec_edit','python_calculation','dependencies','clarification_questions','conflicts_with_explicit_requirement','rtl_fixable'}
RTL_FIELDS = {'problem','category','original_error','prior_action','inspection_status','rtl_resolves_error','rtl_evidence','new_action','proposed_spec_edit','reason'}


def read_csv(path, required):
    with open(path, encoding='utf-8-sig', newline='') as f:
        reader = csv.DictReader(f)
        missing = required - set(reader.fieldnames or [])
        if missing:
            raise ValueError(f'{path}: missing columns {sorted(missing)}')
        rows = list(reader)
    if any(None in r or any(v is None for v in r.values()) for r in rows):
        raise ValueError(f'{path}: malformed CSV row')
    return rows


def key(row, rtl=False):
    return (row['problem'].strip().lower(), row['category'].strip().upper(),
            row['original_error' if rtl else 'max_explanation'].strip())


def flag(value):
    return value.strip().lower() == 'true'


def array(row, name):
    value = json.loads(row.get(name) or '[]')
    if not isinstance(value, list):
        raise ValueError(f'{name} must be a JSON array')
    return value


def merge(decisions, rtl_rows):
    """Use decisions as the authoritative finding inventory; never silently drop rows."""
    index = defaultdict(list)
    for i, row in enumerate(rtl_rows, 1):
        index[key(row, True)].append((i, row))
    counts = Counter(key(r) for r in decisions)
    groups = {}
    matched = set()
    diagnostics = {'unmatched_decisions': [], 'unmatched_rtl': [], 'ambiguous_matches': [], 'warnings': []}
    for i, row in enumerate(decisions, 1):
        k = key(row)
        problem = k[0]
        group = groups.setdefault(problem, {'problem': problem, 'original_specification': row['original_specification'], 'errors': []})
        if group['original_specification'] != row['original_specification']:
            raise ValueError(f'Conflicting original specifications for {problem}')
        eid = f'E{len(group["errors"])+1:03d}'
        ref = {'problem': problem, 'error_id': eid, 'decision_row': i}
        deps = array(row, 'dependencies')
        questions = array(row, 'clarification_questions')
        conflict = flag(row['conflicts_with_explicit_requirement']) or 'HUMAN_APPROVAL_FOR_EXPLICIT_REQUIREMENT_CHANGE' in deps
        action = row['action'].strip().upper()
        eligible = row['run_status'].strip().upper() == 'OK' and action == 'HUMAN_REVIEW' and flag(row['rtl_fixable'])
        matches = index.get(k, [])
        rtl = None
        rtl_row = None
        if counts[k] > 1 or len(matches) > 1:
            diagnostics['ambiguous_matches'].append(dict(ref, rtl_rows=[n for n,_ in matches], duplicate_decisions=counts[k]))
        elif matches:
            rtl_row, rtl = matches[0]
            matched.add(rtl_row)
        elif eligible:
            diagnostics['unmatched_decisions'].append(ref)
        final = action
        edit = row['proposed_spec_edit']
        source = 'V9'
        status = 'PROPOSAL_AVAILABLE'
        if row['run_status'].strip().upper() != 'OK' or action not in {'DIRECT_FIX','PYTHON_FIX','HUMAN_REVIEW'}:
            final, status = 'UNCLASSIFIED', 'BLOCKED_CLASSIFICATION'
        elif counts[k] > 1 or len(matches) > 1:
            status = 'BLOCKED_AMBIGUOUS_MATCH'
        elif eligible and rtl:
            evidence = array(rtl, 'rtl_evidence')
            if (rtl['inspection_status'].strip().upper() == 'OK' and rtl['prior_action'].strip().upper() == 'HUMAN_REVIEW'
                and flag(rtl['rtl_resolves_error']) and rtl['new_action'].strip().upper() == 'DIRECT_FIX'
                and rtl['proposed_spec_edit'].strip() and evidence):
                final, edit, source = 'DIRECT_FIX', rtl['proposed_spec_edit'], 'RTL_V7'
        elif rtl and not eligible:
            diagnostics['warnings'].append(dict(ref, message='RTL match is not eligible under v7 filter; ignored.'))
        if status == 'PROPOSAL_AVAILABLE':
            if conflict:
                status = 'BLOCKED_APPROVAL'
            elif final == 'HUMAN_REVIEW':
                status = 'BLOCKED_HUMAN_REVIEW'
            elif source == 'RTL_V7' and (deps or questions):
                status = 'PROPOSAL_AVAILABLE'  # preserve original dependencies for later verification
            elif deps or questions:
                status = 'BLOCKED_DEPENDENCIES'
            elif final == 'PYTHON_FIX' and not row['python_calculation'].strip():
                status = 'BLOCKED_MISSING_CALCULATION'
            elif final == 'DIRECT_FIX' and not edit.strip():
                status = 'BLOCKED_MISSING_EDIT'
        group['errors'].append(dict(ref, category=k[1], original_error=row['max_explanation'], flagged_quote=row['quote'], original_action=action, final_action=final, repair_source=source, status=status, proposed_spec_edit=edit, python_calculation=row['python_calculation'], dependencies=deps, clarification_questions=questions, dependencies_need_verification=bool(deps or questions), requires_approval=conflict, rtl_row=rtl_row, rtl_inspection=rtl, original_decision={a:b for a,b in row.items() if a != 'original_specification'}, applied=False))
    diagnostics['unmatched_rtl'] = [{'rtl_row':i,'problem':r['problem'],'category':r['category'],'original_error':r['original_error']} for i,r in enumerate(rtl_rows,1) if i not in matched]
    return list(groups.values()), diagnostics


def summarize(groups):
    result = []
    for group in groups:
        errors = group['errors']
        result.append({'problem':group['problem'],'findings':len(errors), 'rtl_resolved_proposals':sum(e['repair_source']=='RTL_V7' for e in errors), 'direct_fix':sum(e['final_action']=='DIRECT_FIX' for e in errors), 'python_fix':sum(e['final_action']=='PYTHON_FIX' for e in errors), 'human_review':sum(e['final_action']=='HUMAN_REVIEW' for e in errors), 'unclassified':sum(e['final_action']=='UNCLASSIFIED' for e in errors), 'blocked':sum(e['status'].startswith('BLOCKED') for e in errors), 'dependencies_need_verification':sum(e['dependencies_need_verification'] for e in errors), 'repairs_applied':0})
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--decisions', required=True, help='v9 repair decisions CSV')
    parser.add_argument('--rtl-results', required=True, help='v7 RTL inspection CSV')
    parser.add_argument('--output-dir', default='spec_repair_v1_results')
    args = parser.parse_args()
    try:
        decisions = read_csv(args.decisions, DECISION_FIELDS)
        rtl = read_csv(args.rtl_results, RTL_FIELDS)
        groups, diagnostics = merge(decisions, rtl)
        summary = summarize(groups)
        out = Path(args.output_dir)
        out.mkdir(parents=True, exist_ok=True)
        payload = {'schema_version':1,'decision_source':str(args.decisions),'rtl_source':str(args.rtl_results),'benchmarks':groups,'diagnostics':diagnostics}
        (out/'grouped_repairs.json').write_text(json.dumps(payload, indent=2, ensure_ascii=False)+'\n', encoding='utf-8')
        fields = ['problem','findings','rtl_resolved_proposals','direct_fix','python_fix','human_review','unclassified','blocked','dependencies_need_verification','repairs_applied']
        with (out/'repair_summary.csv').open('w', newline='', encoding='utf-8') as f:
            writer = csv.DictWriter(f, fieldnames=fields)
            writer.writeheader(); writer.writerows(summary)
        print(f'Decisions: {len(decisions)} | RTL rows: {len(rtl)} | Benchmarks: {len(groups)}')
        for r in summary:
            print(f"{r['problem']}: {r['findings']} findings, {r['rtl_resolved_proposals']} RTL proposals, {r['human_review']} human review, {r['blocked']} blocked")
        for name, items in diagnostics.items():
            print(f'{name}: {len(items)}')
        print('No repairs applied. Outputs:', out)
    except (ValueError, OSError) as exc:
        parser.error(str(exc))


if __name__ == '__main__':
    main()
