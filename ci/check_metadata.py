#!/usr/bin/env python3
"""Cheap source/evidence consistency check; never a Lean or release verdict."""
from __future__ import annotations

import argparse
import datetime as dt
import json
from pathlib import Path
import re
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
import gate_evidence as evidence

EXECUTION_FILES = {
    'mpfi_box_certificate.csv.gz': 'results/mpfi_box_certificate.csv.gz',
    'atlas_data.bin': 'results/atlas_data.bin',
    'seed_boxes_original.bin': 'results/seed_boxes_original.bin',
    'seed_boxes.bin': 'results/seed_boxes.bin',
    'mpfi_spline_certificate.cpp': 'code/mpfi_spline_certificate.cpp',
    'mpfi_certificate_summary.json': 'results/mpfi_certificate_summary.json',
    'MPFI_FIXED_CERTIFICATE_AUDIT.json': 'results/MPFI_FIXED_CERTIFICATE_AUDIT.json',
}


def execution_problems(root: Path) -> list[str]:
    receipt = evidence.read_json(root / 'external/MPFI_EXECUTION_20260821.json')
    problems = []
    for flag in ('pass', 'exact_audit_checks_all_true', 'deterministic_reference_match'):
        if receipt['result'].get(flag) is not True:
            problems.append(f'MPFI execution result.{flag} is not true')
    for name, relative in EXECUTION_FILES.items():
        path = root / 'external/mpfi_reproducer/output/precision_256' / relative
        expected = receipt['artifacts'][name]
        if (not path.is_file() or path.stat().st_size != expected['bytes']
                or evidence.sha256(path) != expected['sha256']):
            problems.append(f'MPFI execution artifact mismatch: {name}')
    return problems


def source_problems(root: Path) -> list[str]:
    forbidden = re.compile(r'\b(sorry|admit)\b|^\s*axiom\b|\bby\s+native_decide\b|^\s*native_decide\b|\bLean\.ofReduceBool\b', re.M)
    return [f'Forbidden proof token in {p.relative_to(root).as_posix()}'
            for p in evidence.files_under(root)
            if p.suffix == '.lean' and forbidden.search(p.read_text(encoding='utf-8'))]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, default=ROOT / '.lake/metadata/RECEIPT.json')
    args = parser.parse_args()
    start = time.monotonic()
    before = evidence.identity(ROOT, evidence.files_under(ROOT))
    problems = []
    checks = []
    commands = [
        ['scripts/build_workspace.py', '--check-only'],
        ['scripts/generate_source_manifest.py', '.', 'SOURCE_MANIFEST.json', '--check'],
        ['scripts/generate_claims.py', '--check'],
        ['scripts/audit_module_coverage.py', '--check'],
        ['scripts/audit_axioms.py', '--receipt-only'],
        ['scripts/run_negative_controls.py', '--receipt-only'],
        ['-m', 'unittest', 'discover', '-s', 'tests', '-v'],
    ]
    for command in commands:
        result = subprocess.run([sys.executable, *command], cwd=ROOT)
        checks.append({'command': command, 'exit_code': result.returncode})
        if result.returncode:
            problems.append('Check failed: ' + command[0])
    try:
        problems.extend(execution_problems(ROOT))
        problems.extend(source_problems(ROOT))
    except (OSError, KeyError, ValueError) as error:
        problems.append(str(error))
    after = evidence.identity(ROOT, evidence.files_under(ROOT))
    if before != after:
        problems.append('Source files changed during the metadata check')
    receipt = {
        'schema': 'bryant-metadata-v1', 'kind': 'metadata',
        'pass': not problems, 'release_pass': False, 'lean_replayed': False,
        'finished_utc': dt.datetime.now(dt.timezone.utc).isoformat(),
        'elapsed_seconds': round(time.monotonic() - start, 3),
        'project': before, 'inputs_unchanged': before == after,
        'proof_inputs': evidence.proof_inputs(ROOT), 'checks': checks,
        'problems': problems,
    }
    evidence.write_json(args.output, receipt)
    for problem in problems:
        print('FAIL:', problem)
    print(('PASS' if not problems else 'FAIL') + ': metadata consistency (no Lean elaboration or certificate recomputation)')
    return int(bool(problems))


if __name__ == '__main__':
    raise SystemExit(main())
