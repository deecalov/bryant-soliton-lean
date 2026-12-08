#!/usr/bin/env python3
"""Cold-check quantitative potential estimates and replay integrated proof dependencies.

Reuses byte-matched parent modules and pinned dependency objects. This is an
incremental checkpoint; global approximate rotations and R24 remain open.
Only the new output directory is written; the parent cache is read-only.
"""
from pathlib import Path
import argparse
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT.parent / 'scripts'))
from build_workspace import available_memory, validate

NEW = [
    'BryantSymmetry.FlowComparison', 'BryantSymmetry.ScalarPotentialComparison',
    'BryantSymmetry.CurvaturePotentialBounds', 'BryantSymmetry.PotentialDifferentialBounds',
    'BryantSymmetry.LevelPotentialBounds', 'BryantSymmetry.NeckPotentialBounds',
    'BryantSymmetry.TangentialRicciPotentialBounds',
]
MUTATIONS = [
    (NEW[0], 'outward-exhaustion',
     '(-e (phi t x)) t)', '(e (phi t x)) t)'),
    (NEW[1], 'excessive-scalar-slope',
     'metricScalarAt g x ^ 2 / 3 ≤', '3 * metricScalarAt g x ^ 2 ≤'),
    (NEW[6], 'nonorthogonal-tangent',
     '(hXv : g.inner x X v = 0)', '(hXv : g.inner x X v = 1)'),
]
EXPECTED_ROOTS = [
    'steady_scalar_potential_comparison', 'steady_mixed_curvature_potential_bounds',
    'steady_finite_curvature_potential_bounds', 'steady_scalar_differential_potential_bound',
    'steady_gradient_length_potential_bound', 'steady_potential_hessian_bound',
    'steady_level_potential_curvature_bounds', 'steady_cylindrical_gradient_potential_estimate',
    'steady_tangential_ricci_potential_bound',
]



def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def read(path):
    return json.loads(path.read_text(encoding='utf-8'))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--runtime', required=True, type=Path)
    parser.add_argument('--parent', required=True, type=Path,
                        help='Previously built geometry workspace with matching sources and pins')
    parser.add_argument('--output', required=True, type=Path)
    parser.add_argument('--parent-lib', type=Path, help='Accepted parent objects, kept read-only')
    parser.add_argument('--packages', type=Path, help='Matching pinned dependency packages')
    args = parser.parse_args()
    assert available_memory() >= 16 * 1024**3, 'Defer or use another host: need 16 GiB available'
    validate(ROOT.parent)
    parent = args.parent.resolve()
    out = args.output.resolve()
    assert not out.exists(), 'Use a fresh output directory'
    assert not out.is_relative_to(parent), 'Never write into the accepted parent'
    for name in ('lean-toolchain', 'lake-manifest.json', 'lakefile.lean'):
        assert sha(ROOT / name) == sha(parent / name), f'Parent pin/config mismatch: {name}'
    out.mkdir(parents=True)
    lib = out / 'lib/lean'
    lib.mkdir(parents=True)
    runtime = args.runtime.resolve()
    lean = runtime / 'bin' / ('lean.exe' if sys.platform == 'win32' else 'lean')
    packages = (args.packages or parent / '.lake/packages').resolve()
    paths = [lib] + [p / '.lake/build/lib/lean' for p in packages.iterdir() if p.is_dir()]
    env = dict(os.environ, LEAN_NUM_THREADS='2', LEAN_PATH=os.pathsep.join(map(str, paths)),
               PATH=str(runtime / 'bin') + os.pathsep + os.environ.get('PATH', ''))
    env.pop('LEAN_SYSROOT', None)
    version = subprocess.check_output([str(lean), '--version'], text=True, env=env).strip()
    assert 'version 4.33.1,' in version, version
    files = list((ROOT / 'src').rglob('*.lean')) + list((ROOT / 'ci').glob('*'))
    files += [ROOT / n for n in ('lean-toolchain', 'lakefile.lean', 'lake-manifest.json',
                                'provenance/SOURCES.json')]
    frozen = {p.relative_to(ROOT).as_posix(): sha(p) for p in files if p.is_file()}
    (out / 'INPUTS.json').write_text(json.dumps(frozen, indent=2) + '\n')
    origins = read(ROOT / 'provenance/SOURCES.json')['modules']
    parent_lib = (args.parent_lib or parent / '.lake/build/lib/lean').resolve()
    reused = []
    for item in origins:
        if item['module'] in NEW:
            continue
        source = Path(item['path'])
        assert sha(ROOT / source) == sha(parent / source), f'Changed parent source: {source}'
        stem = Path(item['module'].replace('.', '/'))
        obj = parent_lib / stem.with_suffix('.olean')
        assert obj.is_file(), f'Missing parent object: {obj}'
        # Copy each companion object; no writable links to accepted artifacts.
        for companion in obj.parent.glob(obj.stem + '.*'):
            target = lib / companion.relative_to(parent_lib)
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(companion, target)
            assert sha(companion) == sha(target)
        reused.append({'module': item['module'], 'source_sha256': sha(ROOT / source),
                       'olean_sha256': sha(obj)})
    (out / 'PARENT_OBJECTS.json').write_text(json.dumps(reused, indent=2) + '\n')
    results = []
    bad = re.compile(r'unknown (?:module|constant|identifier)|unexpected token|unknown package|'
                     r'maximum (?:recursion|heartbeats)|failed to (?:synthesize|open)|'
                     r'object file .* does not exist|timeout|must be contained in root directory', re.I)

    def run(name, source, obj=None, negative=False):
        log = out / (name + '.log')
        command = [str(lean), '--trust=0']
        if obj:
            obj.parent.mkdir(parents=True, exist_ok=True)
            command += ['-o', str(obj)]
        command.append(str(source))
        tick = time.monotonic()
        with log.open('w', encoding='utf-8') as stream:
            result = subprocess.run(command, cwd=ROOT / 'src', env=env,
                                    stdout=stream, stderr=subprocess.STDOUT)
        text = log.read_text(encoding='utf-8', errors='replace')
        ok = (result.returncode > 0 and 'error:' in text and not bad.search(text)) if negative else (
            result.returncode == 0 and not re.search(r'warning:|sorryAx|\bsorry\b', text))
        results.append({'name': name, 'negative': negative, 'pass': bool(ok),
                        'exit_code': result.returncode, 'source_sha256': sha(source),
                        'log_sha256': sha(log), 'seconds': round(time.monotonic() - tick, 3)})
        (out / 'CHECKS.json').write_text(json.dumps(results, indent=2) + '\n')
        assert ok, name + '\n' + text[-6000:]
        print('PASS ' + name, flush=True)

    for module in NEW + ['BryantWorkspace']:
        stem = Path(module.replace('.', '/'))
        run(module, ROOT / 'src' / stem.with_suffix('.lean'), lib / stem.with_suffix('.olean'))
    for module, name, old, new in MUTATIONS:
        source = ROOT / 'src' / (module.replace('.', '/') + '.lean')
        text = source.read_text(encoding='utf-8')
        assert text.count(old) >= 1
        mutant = out / 'mutants' / (name + '.lean')
        mutant.parent.mkdir(parents=True, exist_ok=True)
        mutant.write_text(text.replace(old, new, 1), encoding='utf-8')
        run(name, mutant, negative=True)
    modules = out / 'MODULES.txt'
    modules.write_text('\n'.join(x['module'] for x in origins) + '\n')
    env.update(GEOMETRY_MODULES_FILE=str(modules), GEOMETRY_PROOF_OUTPUT=str(out / 'PROOF_AUDIT.json'))
    with (out / 'proof-replay.log').open('w', encoding='utf-8') as stream:
        result = subprocess.run([str(lean), '--trust=0', '--run', str(ROOT / 'ci/ProofAudit.lean')],
                                cwd=ROOT / 'src', env=env, stdout=stream, stderr=subprocess.STDOUT)
    assert result.returncode == 0, (out / 'proof-replay.log').read_text()[-6000:]
    audit = read(out / 'PROOF_AUDIT.json')
    assert audit['pass'] and set(audit['axioms']) <= {'propext', 'Classical.choice', 'Quot.sound'}
    assert all('BryantVerification.Symmetry.' + n in audit['roots'] for n in EXPECTED_ROOTS)
    assert all(sha(ROOT / name) == value for name, value in frozen.items()), 'Inputs changed'
    for item in reused:
        obj = parent_lib / (item['module'].replace('.', '/') + '.olean')
        assert sha(obj) == item['olean_sha256'], 'Parent object changed'
    report = {'schema': 'r24-potential-asymptotics-checkpoint-v1', 'pass': True,
              'r24_complete': False, 'global_approximate_rotations_proved': False,
              'asymptotics_objective_complete': False, 'general_intertwiner_proved': False,
              'compact_vector_dirichlet_existence_proved': False, 'whole_stage_cold_build': False,
              'new_cold_modules': len(NEW), 'byte_matched_parent_modules': len(reused),
              'integrated_modules': len(origins), 'negative_controls': len(MUTATIONS),
              'official_empty_environment_replay': True, 'independent_kernel': False,
              'kernel_roots': len(audit['roots']), 'replayed_declarations': audit['declarations'],
              'axioms': audit['axioms'], 'inputs_sha256': sha(out / 'INPUTS.json'),
              'proof_audit_sha256': sha(out / 'PROOF_AUDIT.json'),
              'checks_sha256': sha(out / 'CHECKS.json'), 'parent_unchanged': True,
              'version': version, 'lean_sha256': sha(lean)}
    (out / 'RECEIPT.json').write_text(json.dumps(report, indent=2) + '\n')
    print(json.dumps(report), flush=True)


if __name__ == '__main__':
    main()
