#!/usr/bin/env python3
"""Replay integrated geometry proofs; optionally rerun accepted mutation controls."""
from pathlib import Path
import argparse
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
import time

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT.parent / 'scripts'))
from build_workspace import available_memory


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def read(path):
    return json.loads(path.read_text(encoding='utf-8'))


def audit_directory(requested):
    base = (requested or ROOT / '.lake/audit').resolve()
    try:
        base.mkdir(parents=True, exist_ok=False)
    except FileExistsError:
        if requested is not None or not base.is_dir():
            raise
        return Path(tempfile.mkdtemp(prefix='run-', dir=base))
    return base


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--runtime', type=Path)
    parser.add_argument('--controls', action='store_true')
    parser.add_argument('--poincare', action='store_true',
                        help='also build the complete pinned Poincare import closure')
    parser.add_argument('--output', type=Path, help='an explicit new directory for the evidence')
    args = parser.parse_args()
    assert available_memory() >= 16 * 1024 ** 3, 'Defer verification or use another host: need 16 GiB available'
    out = audit_directory(args.output)
    print(f'Geometry verification evidence: {out}', flush=True)
    env = dict(os.environ, LEAN_NUM_THREADS='2')
    env.pop('LEAN_PATH', None)
    env.pop('LEAN_SYSROOT', None)
    if args.runtime:
        binary = args.runtime.resolve() / 'bin'
        env['PATH'] = str(binary) + os.pathsep + env.get('PATH', '')
        lake = [str(binary / ('lake.exe' if sys.platform == 'win32' else 'lake'))]
    else:
        lake = ['elan', 'run', (ROOT / 'lean-toolchain').read_text().strip(), 'lake']
    version = subprocess.check_output(lake + ['env', 'lean', '--version'], cwd=ROOT, env=env, text=True)
    assert 'version 4.33.1,' in version, version
    sources = list((ROOT / 'src').rglob('*.lean')) + list((ROOT / 'ci').glob('*'))
    sources += list((ROOT / 'controls').rglob('*'))
    sources += [ROOT / n for n in ('lean-toolchain', 'lakefile.lean', 'lake-manifest.json')]
    frozen = {p.relative_to(ROOT).as_posix(): sha(p) for p in sources if p.is_file()}
    (out / 'INPUTS.json').write_text(json.dumps(frozen, indent=2) + '\n')
    modules = [x['module'] for x in read(ROOT / 'provenance/SOURCES.json')['modules']]
    own = out / 'MODULES.txt'
    own.write_text('\n'.join(modules) + '\n', encoding='utf-8', newline='\n')
    env.update(GEOMETRY_MODULES_FILE=str(own), GEOMETRY_PROOF_OUTPUT=str(out / 'PROOF_AUDIT.json'))
    results = []

    def run(name, source, positive=True, expected=None):
        log = out / (name + '.log')
        tick = time.monotonic()
        with log.open('w') as stream:
            result = subprocess.run(lake + ['env', 'lean', '--trust=0', str(source)],
                cwd=ROOT, env=env, stdout=stream, stderr=subprocess.STDOUT)
        text = log.read_text(encoding='utf-8', errors='replace')
        bad = re.compile(r'unknown (?:module|constant|identifier)|unexpected token|unknown package|maximum (?:recursion|heartbeats)|failed to (?:synthesize|open)|object file .* does not exist|typeclass instance problem is stuck|must be contained in root directory', re.I)
        ok = (result.returncode == 0 and "declaration uses 'sorry'" not in text and 'sorryAx' not in text) if positive else (result.returncode > 0 and 'error:' in text and not bad.search(text))
        if expected:
            ok = ok and expected.get('required_error', '') in text and expected.get('required_log_fragment', '') in text
        results.append({'name': name, 'positive': positive, 'pass': bool(ok),
            'exit_code': result.returncode, 'seconds': round(time.monotonic() - tick, 3),
            'source_sha256': sha(source), 'log_sha256': sha(log)})
        (out / 'CONTROLS.json').write_text(json.dumps({'pass': False, 'results': results}, indent=2) + '\n')
        assert ok, name + '\n' + text[-8000:]
        print('PASS ' + name, flush=True)

    compatibilities = ['R24Imports'] + (['R24Poincare'] if args.poincare else [])
    for name in compatibilities:
        compatibility = ROOT / 'ci' / (name + '.lean')
        imports = re.findall(r'^import ([\w.]+)$',
                             compatibility.read_text(encoding='utf-8'), re.M)
        subprocess.run(lake + ['build', *('+' + module + ':olean' for module in imports)],
                       cwd=ROOT, env=env, check=True)
        run(name, compatibility)
    if args.controls:
        for item in read(ROOT / 'controls/mutations.json')['controls']:
            base = ROOT / 'src' / (item['module'].replace('.', '/') + '.lean')
            text = base.read_text(encoding='utf-8')
            assert text.count(item['old']) == 1, item['name']
            mutated = text.replace(item['old'], item['new'])
            dst = out / 'mutants' / item['name'] / (base.stem + '.lean')
            dst.parent.mkdir(parents=True, exist_ok=True)
            if 'truncate_before' in item:
                marker = item['truncate_before']
                assert text.count(marker) == mutated.count(marker) == 1
                baseline = dst.with_name('Baseline.lean')
                baseline.write_text(text.split(marker)[0] + '\nend BryantVerification.EternalFlow\n', encoding='utf-8')
                run(item['name'] + '-baseline', baseline)
                mutated = mutated.split(marker)[0] + '\nend BryantVerification.EternalFlow\n'
            dst.write_text(mutated, encoding='utf-8')
            run(item['name'], dst, False, item)
        for item in read(ROOT / 'controls/r13/R13_RECEIPT.json')['results']:
            src = ROOT / 'controls/r13' / (item['name'] + '.lean')
            assert sha(src) == item['source_sha256']
            run('r13-' + item['name'], src, item['positive'])
        for stage in range(17, 24):
            for kind in ('Inputs', 'Scope'):
                run(f'r{stage}-{kind}', ROOT / f'src/R{stage}{kind}.lean')
    (out / 'CONTROLS.json').write_text(json.dumps({'pass': True, 'results': results,
        'negative': sum(not x['positive'] for x in results),
        'positive': sum(x['positive'] for x in results)}, indent=2) + '\n', encoding='utf-8')
    log = out / 'proof-replay.log'
    with log.open('w') as stream:
        result = subprocess.run(lake + ['env', 'lean', '--trust=0', '--run', 'ci/ProofAudit.lean'],
            cwd=ROOT, env=env, stdout=stream, stderr=subprocess.STDOUT)
    assert result.returncode == 0, log.read_text(errors='replace')[-8000:]
    audit = read(out / 'PROOF_AUDIT.json')
    assert audit['pass'] and set(audit['axioms']) <= {'propext', 'Classical.choice', 'Quot.sound'}
    assert all(sha(ROOT / name) == value for name, value in frozen.items()), 'Inputs changed during verification'
    (out / 'RECEIPT.json').write_text(json.dumps({'schema': 'bryant-integrated-geometry-audit-v1',
        'pass': True, 'release_pass': False, 'version': version.strip(), 'inputs_unchanged': True,
        'inputs_sha256': sha(out / 'INPUTS.json'), 'proof_audit_sha256': sha(out / 'PROOF_AUDIT.json'),
        'roots': len(audit['roots']), 'replayed_declarations': audit['declarations'],
        'axioms': audit['axioms'], 'controls_run': args.controls,
        'import_checks': compatibilities, 'controls': len(results) - len(compatibilities)}, indent=2) + '\n')
    print('PASS: integrated geometry kernel replay', flush=True)


if __name__ == '__main__':
    main()
