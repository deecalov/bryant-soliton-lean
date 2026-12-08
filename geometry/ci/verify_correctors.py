#!/usr/bin/env python3
"""Cold-check corrector normalization and exhaustion estimates and replay integrated proof dependencies.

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
    'BryantSymmetry.GradientNormalizationGauge', 'BryantSymmetry.SteadyGradientGauge',
    'BryantSymmetry.NormalizedSublevelBounds', 'BryantSymmetry.ScaleImprovementBound',
]
MUTATIONS = [
    (NEW[0], 'doubled-normalization-coefficient',
     '  g.inner q (V q) (potentialGradientSection g f q) /',
     '  2 * g.inner q (V q) (potentialGradientSection g f q) /'),
    (NEW[1], 'insufficient-gauge-constant',
     '            2 * metricFieldNorm g (V - a • potentialGradientSection g f) q',
     '            1 * metricFieldNorm g (V - a • potentialGradientSection g f) q'),
    (NEW[3], 'lost-scale-contraction',
     '2 * v r ≤ v (r / tau) + 1', 'v r ≤ v (r / tau) + 1'),
]
EXPECTED_ROOTS = [
    'gradientGaugeNormalize_orthogonal', 'gradientGaugeCoefficient_shift',
    'gradientGaugeNormalize_shift', 'vectorDrift_sub_potentialGradient',
    'gradientGaugeNormalize_preserves_source', 'gradientGaugeCoefficient_comparison',
    'gradientGaugeNormalize_comparison', 'steady_gradient_gauge_anchor',
    'steady_gradient_gauge_comparison', 'steady_vector_sublevel_estimate_with_exhaustion',
    'steady_normalized_sublevel_estimate', 'steady_normalized_bound_of_level_quotient_control',
    'bound_of_scale_feedback', 'power_bound_of_scale_improvement',
]
ROOT_NAMESPACE = 'BryantVerification.Killing.'
NATIVE_NEW = []  # Optional (module, exact pinned-source SHA256) cold-build overlay.



def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def read(path):
    return json.loads(path.read_text(encoding='utf-8'))


def populate_native_overlay(native_cache, overlay, cold_modules):
    """Link dependency objects, leaving every cold module's artifacts absent.

    Companion files may have several suffixes, such as .olean.private. Match
    the full module basename before the first suffix, in its exact directory;
    keep similarly named modules and nested submodules available.
    """
    cold_by_directory = {}
    for module in cold_modules:
        prefix, separator, tail = module.partition('.')
        assert prefix == 'DifferentialGeometry' and separator and tail, module
        stem = Path(tail.replace('.', '/'))
        cold_by_directory.setdefault(stem.parent, set()).add(stem.name)
    for cached in native_cache.rglob('*'):
        if not cached.is_file():
            continue
        relative = cached.relative_to(native_cache)
        basename = relative.name.partition('.')[0]
        if basename in cold_by_directory.get(relative.parent, set()):
            continue
        target = overlay / relative
        target.parent.mkdir(parents=True, exist_ok=True)
        assert not target.exists() and not target.is_symlink(), target
        target.symlink_to(cached)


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

    def run(name, source, obj=None, negative=False, cwd=None):
        log = out / (name + '.log')
        command = [str(lean), '--trust=0']
        if obj:
            obj.parent.mkdir(parents=True, exist_ok=True)
            command += ['-o', str(obj)]
        command.append(str(source))
        tick = time.monotonic()
        with log.open('w', encoding='utf-8') as stream:
            result = subprocess.run(command, cwd=cwd or ROOT / 'src', env=env,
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

    native_records = []
    native_input_artifacts = []
    native_input_populated_modules = []
    if NATIVE_NEW:
        native_package = packages / 'DifferentialGeometry'
        native_cache = native_package / '.lake/build/lib/lean/DifferentialGeometry'
        assert native_cache.is_dir(), native_cache
        native_pin = next(p['rev'] for p in read(ROOT / 'lake-manifest.json')['packages']
                          if p['name'] == 'DifferentialGeometry')
        for module, _ in NATIVE_NEW:
            relative = Path(module.removeprefix('DifferentialGeometry.').replace('.', '/'))
            for cached in sorted((native_cache / relative.parent).glob(relative.name + '.*')):
                if cached.is_file():
                    native_input_artifacts.append({'module': module,
                        'path': cached.relative_to(native_cache).as_posix(), 'sha256': sha(cached)})
            if (native_cache / relative.with_suffix('.olean')).is_file():
                native_input_populated_modules.append(module)
        (out / 'NATIVE_INPUT_OBJECTS.json').write_text(json.dumps(native_input_artifacts, indent=2) + '\n')
        # Lean resolves an entire namespace from its first search root. Populate
        # an overlay with read-only links, excluding ALL artifacts of cold
        # modules even when the input dependency cache is fully populated.
        populate_native_overlay(native_cache, lib / 'DifferentialGeometry',
                                [module for module, _ in NATIVE_NEW])
        for module, expected in NATIVE_NEW:
            stem = Path(module.replace('.', '/'))
            source = native_package / stem.with_suffix('.lean')
            target = lib / stem.with_suffix('.olean')
            assert sha(source) == expected, f'Pinned native source mismatch: {module}'
            assert not target.exists() and not target.is_symlink(), f'Native cold target must be absent: {target}'
            run(module, source, target, cwd=native_package)
            native_records.append({'module': module, 'source_sha256': expected,
                                   'olean_sha256': sha(target), 'pin': native_pin})
        (out / 'NATIVE_CHECKS.json').write_text(json.dumps(native_records, indent=2) + '\n')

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
    assert all(ROOT_NAMESPACE + n in audit['roots'] for n in EXPECTED_ROOTS)
    assert all(sha(ROOT / name) == value for name, value in frozen.items()), 'Inputs changed'
    for item in native_records:
        assert sha(native_package / (item['module'].replace('.', '/') + '.lean')) == item['source_sha256']
    for item in native_input_artifacts:
        assert sha(native_cache / item['path']) == item['sha256'], 'Input native cache changed'
    for item in reused:
        obj = parent_lib / (item['module'].replace('.', '/') + '.olean')
        assert sha(obj) == item['olean_sha256'], 'Parent object changed'
    report = {'schema': 'r24-corrector-normalization-checkpoint-v1', 'pass': True,
              'r24_complete': False, 'global_approximate_rotations_proved': False,
              'global_correctors_proved': False, 'actual_uniform_quotient_estimate_proved': False, 'general_intertwiner_proved': False,
              'compact_vector_dirichlet_existence_proved': False, 'whole_stage_cold_build': False,
              'new_cold_modules': len(NEW), 'byte_matched_parent_modules': len(reused),
              'additional_pinned_native_cold_modules': native_records,
              'native_input_populated_modules': native_input_populated_modules,
              'native_input_artifact_count': len(native_input_artifacts),
              'native_input_artifacts_unchanged': True,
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
