#!/usr/bin/env python3
"""Replay the complete umbrella import closure using the pinned Linux kernel."""
from __future__ import annotations

import argparse
import datetime as dt
import hashlib
import json
import os
from pathlib import Path
import platform
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
import gate_evidence as evidence

LEAN_COMMIT = '3447a668783dbce1a8fdb97101dd067687b2b418'
CHECKER_SHA256 = '722790fcf5d0dd8f5ff033997267e40d354ff365131a7510c551f584673884a4'


def artifact_identity(snapshot: Path, manifest: dict) -> dict:
    records = []
    for record in manifest['files']:
        name = record['path']
        # Original project source bytes bind the caches to the exported Lean
        # statements. Runtime changes in CI/docs do not change an .olean.
        selected = (name.endswith(('.olean', '.olean.server', '.olean.private', '.lean'))
                    or Path(name).name in evidence.CONFIG_NAMES)
        if not selected:
            continue
        path = (snapshot / name).resolve()
        if not path.is_relative_to(snapshot) or not path.is_file():
            raise ValueError('Missing or escaping replay input: ' + name)
        if path.stat().st_size != record['bytes'] or evidence.sha256(path) != record['sha256']:
            raise ValueError('Changed replay input: ' + name)
        records.append([name, record['sha256']])
    if not records:
        raise ValueError('Empty replay artifact manifest')
    expected = {name for name, _ in records}
    actual = set()
    roots = [('project', snapshot/'project'), ('mathlib4', snapshot/'mathlib4')]
    roots += [('packages/'+p.name, p) for p in (snapshot/'packages').iterdir() if p.is_dir()]
    for prefix, folder in roots:
        for path in evidence.files_under(folder):
            if path.suffix == '.lean' or path.name in evidence.CONFIG_NAMES:
                actual.add(prefix+'/'+path.relative_to(folder).as_posix())
        library = folder / '.lake/build/lib/lean'
        for directory, _, files in os.walk(library):
            for name in files:
                if name.endswith(('.olean', '.olean.server', '.olean.private')):
                    actual.add(prefix+'/'+(Path(directory)/name).relative_to(folder).as_posix())
    if expected != actual:
        raise ValueError('Replay manifest does not cover the exact artifact/source inventory')
    blob = json.dumps(sorted(records), separators=(',', ':')).encode()
    return {'sha256':hashlib.sha256(blob).hexdigest(), 'files':len(records)}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--snapshot', type=Path, default=ROOT / '.lake/linux-replay/snapshot')
    parser.add_argument('--toolchain', type=Path, default=ROOT / '.lake/linux-replay/lean-4.34.0-rc1-linux')
    parser.add_argument('--output', type=Path, default=ROOT / '.lake/linux-check')
    args = parser.parse_args()
    snapshot, output = args.snapshot.resolve(), args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    receipt_path = output / 'LINUX_CHECK_RECEIPT.json'
    if receipt_path.exists() or (output / 'leanchecker.log').exists():
        raise ValueError('Use a fresh output directory for each replay')
    started = dt.datetime.now(dt.timezone.utc).isoformat()
    clock = time.monotonic()
    receipt = {'schema':'bryant-linux-replay-v1', 'kind':'linux-kernel-replay',
               'pass':False, 'release_pass':False, 'complete':False, 'started_utc':started,
               'host':platform.platform(), 'architecture':platform.machine(),
               'mode':'leanchecker --fresh', 'target':'BryantVerification',
               'scope':'All safe, non-partial declarations imported by the BryantVerification umbrella, replayed into an empty kernel environment; constructors and recursors are checked against regenerated ones',
               'standard_replay_exclusions':['unsafe definitions', 'partial definitions'],
               'independent_kernel_implementation':False, 'problems':[]}
    try:
        if platform.system() != 'Linux':
            raise ValueError('The independent replay requires Linux')
        import fcntl
        receipt['os_release'] = platform.freedesktop_os_release()
        project = snapshot / 'project'
        # Read-only checking processes may share the immutable bundle, but a
        # staging tool must take an exclusive lock before replacing any input.
        with (snapshot / 'replay.lock').open('rb') as lock:
            fcntl.flock(lock, fcntl.LOCK_SH | fcntl.LOCK_NB)
            requested = evidence.identity(ROOT, evidence.files_under(ROOT))
            staged = evidence.identity(project, evidence.files_under(project))
            if requested != staged:
                raise ValueError('The Linux snapshot differs from the requested sources; stage the matching verified bundle first')
            receipt['project'] = requested
            receipt['proof_inputs'] = evidence.proof_inputs(ROOT)
            manifest = evidence.read_json(snapshot / 'CHECKER_INPUTS.json')
            receipt['export_source_binding'] = manifest['source_binding']
            receipt['artifacts_before'] = artifact_identity(snapshot, manifest)
            binary = args.toolchain.resolve() / 'bin/leanchecker'
            if evidence.sha256(binary) != CHECKER_SHA256:
                raise ValueError('The Linux checker differs from the pinned official binary')
            env = dict(os.environ, PATH=str(binary.parent)+':'+os.environ['PATH'], LEAN_NUM_THREADS='2')
            paths = [project / '.lake/build/lib/lean', snapshot / 'mathlib4/.lake/build/lib/lean']
            paths += [p / '.lake/build/lib/lean' for p in sorted((snapshot / 'packages').iterdir())]
            env['LEAN_PATH'] = ':'.join(map(str, paths))
            version = subprocess.check_output([str(binary.parent / 'lean'), '--version'], env=env, text=True).strip()
            if LEAN_COMMIT not in version or 'linux' not in version:
                raise ValueError('Unexpected Lean toolchain: ' + version)
            receipt['runtime'] = {'lean_version':version, 'lean_sha256':evidence.sha256(binary.parent / 'lean'),
                                  'leanchecker_sha256':CHECKER_SHA256, 'python':platform.python_version()}
            runtime_root = args.toolchain.resolve() / 'lib/lean'
            runtime_before = evidence.identity(runtime_root, evidence.files_under(runtime_root))
            receipt['runtime']['library_inputs'] = runtime_before
            # --fresh checks imported dependencies too; plain prefix replay
            # would trust each target's imported environment.
            command = [str(binary), '--fresh', '-v', 'BryantVerification']
            print('Starting pinned Linux replay of the full umbrella closure', flush=True)
            with (output / 'leanchecker.log').open('w', encoding='utf-8') as log:
                result = subprocess.run(command, cwd=project, env=env, stdout=log, stderr=subprocess.STDOUT)
            receipt['exit_code'] = result.returncode
            receipt['log'] = {'path':'leanchecker.log', 'sha256':evidence.sha256(output / 'leanchecker.log')}
            if result.returncode:
                raise ValueError(f'Linux kernel replay failed with exit code {result.returncode}; inspect leanchecker.log')
            receipt['artifacts_after'] = artifact_identity(snapshot, manifest)
            if (receipt['artifacts_before'] != receipt['artifacts_after']
                    or runtime_before != evidence.identity(runtime_root, evidence.files_under(runtime_root))
                    or evidence.sha256(binary) != CHECKER_SHA256
                    or requested != evidence.identity(ROOT, evidence.files_under(ROOT))
                    or staged != evidence.identity(project, evidence.files_under(project))):
                raise ValueError('Replay inputs changed during checking')
            receipt.update({'inputs_unchanged':True, 'complete':True, 'pass':True})
    except (OSError, ValueError, subprocess.SubprocessError) as error:
        receipt['problems'].append(str(error))
        print('FAIL:', error, flush=True)
    receipt['finished_utc'] = dt.datetime.now(dt.timezone.utc).isoformat()
    receipt['elapsed_seconds'] = round(time.monotonic()-clock, 3)
    evidence.write_json(receipt_path, receipt)
    print(('PASS' if receipt['pass'] else 'FAIL') + ': Linux kernel replay', flush=True)
    return int(not receipt['pass'])


if __name__ == '__main__':
    raise SystemExit(main())
