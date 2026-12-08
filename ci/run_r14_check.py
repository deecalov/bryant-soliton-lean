#!/usr/bin/env python3
"""Native Linux verification of the direct-comparison R14 source snapshot.

Requires the pinned native build dependencies of accepted R11. Never shuts
down or modifies a service, WSL distribution, or an accepted baseline.
"""
from pathlib import Path
import argparse
import datetime as dt
import fcntl
import json
import os
import platform
import subprocess
import sys
import time
import uuid

PROJECT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(PROJECT / 'scripts'))
import gate_evidence as ev
import run_negative_controls as neg
sys.path.insert(0, str(PROJECT / 'ci'))
import check_metadata

MODULES = ['SmoothLocalExtension', 'ScalarTipGerm', 'ScalarDirectUniqueness',
           'ScalarSmoothTip', 'GeometricScalarTipGerm', 'GeometricDirectUniqueness',
           'GeometricDirectHomothety', 'RadialOrdinarySmoothRepresentative',
           'RadialOrdinaryDirectHomothety']


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--runtime', type=Path, required=True)
    parser.add_argument('--output', type=Path, default=PROJECT / '.lake/r14/integration')
    args = parser.parse_args()
    if platform.system() != 'Linux':
        raise RuntimeError('R14 proof verification requires native Linux')
    runtime, out = args.runtime.resolve(), args.output.resolve()
    out.mkdir(parents=True, exist_ok=False)
    lock = (PROJECT / '.lake/r14-compiler.lock').open('a')
    fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
    started = time.monotonic()
    binding = ev.proof_inputs(PROJECT)
    before = ev.identity(PROJECT, ev.files_under(PROJECT))
    run = str(uuid.uuid4())
    env = {**os.environ, 'PATH': str(runtime / 'bin') + ':' + os.environ['PATH'],
           'LEAN_PATH': str(PROJECT / '.lake/build/lib/lean'), 'LEAN_NUM_THREADS': '2',
           'R14_DEPENDENCY_OUTPUT': str(out / 'DEPENDENCY_AUDIT.json'),
           'R14_FRESH_OUTPUT': str(out / 'FRESH_PROOF_REPLAY.json')}
    lean = str(runtime / 'bin/lean')
    version = subprocess.check_output([lean, '--version'], env=env, text=True).strip()
    assert '4.34.0-rc1' in version and 'linux' in version, version
    assert not check_metadata.source_problems(PROJECT)
    commands = []

    def execute(name, command):
        log = out / (name + '.log')
        tick = time.monotonic()
        with log.open('w') as stream:
            result = subprocess.run(command, cwd=PROJECT, env=env, stdout=stream, stderr=subprocess.STDOUT)
        record = {'name': name, 'exit_code': result.returncode,
                  'elapsed_seconds': round(time.monotonic() - tick, 3), 'log_sha256': ev.sha256(log)}
        commands.append(record)
        print(json.dumps(record), flush=True)
        if result.returncode:
            raise RuntimeError(name + ':\n' + log.read_text()[-7000:])
        return log

    objects = []
    for name in MODULES + ['umbrella']:
        source = PROJECT / ('BryantVerification.lean' if name == 'umbrella'
                            else 'BryantVerification/' + name + '.lean')
        target = PROJECT / '.lake/build/lib/lean' / ('BryantVerification.olean'
                            if name == 'umbrella' else 'BryantVerification/' + name + '.olean')
        for suffix in ['.olean', '.olean.private', '.olean.server', '.ir', '.ir.sig']:
            artifact = target.with_suffix(suffix)
            if artifact.is_symlink():
                artifact.unlink()
        sha = ev.sha256(source)
        execute(name, [lean, '--trust=0', '-o', str(target), str(source)])
        assert sha == ev.sha256(source)
        objects.append({'module': name, 'source_sha256': sha, 'olean_sha256': ev.sha256(target)})
    execute('dependency-audit', [lean, '--trust=0', 'ci/R14_DEPENDENCY_AUDIT.lean'])
    deps = ev.read_json(out / 'DEPENDENCY_AUDIT.json')
    assert not deps['missing']
    assert not any('.Generated.' in name for name in deps['modules'])
    forbidden = ['BryantSolitonData', 'NormalizedBryantProfile', 'SupportedBryantDimension',
                 'GeometricSolitonCompetitor.scalar_unique', 'GeometricSolitonCompetitor.unique',
                 'UnscaledGeometricSoliton.homothetic']
    assert not any(fragment in name for name in deps['dependencies'] for fragment in forbidden)
    assert set(deps['axioms']) <= {'propext', 'Classical.choice', 'Quot.sound'}
    execute('fresh-proof-replay', [lean, '--trust=0', '--run', 'ci/R14_FRESH_REPLAY.lean'])
    assert ev.read_json(out / 'FRESH_PROOF_REPLAY.json')['pass']
    registry = ev.read_json(PROJECT / 'claims.json')
    axiom = out / 'axioms'
    axiom.mkdir()
    for check in registry['check_files']:
        raw = axiom / (Path(check).name + '.txt')
        with raw.open('w') as stream:
            result = subprocess.run([lean, '--trust=0', check], cwd=PROJECT, env=env,
                                    stdout=stream, stderr=subprocess.STDOUT)
        if result.returncode:
            raise RuntimeError(raw.read_text()[-7000:])
        ev.write_json(raw.with_suffix(raw.suffix + '.json'),
                      {'source_binding': binding, 'run_id': run, 'output_sha256': ev.sha256(raw)})
    execute('axiom-audit', [sys.executable, 'scripts/audit_axioms.py', '--outputs-dir', str(axiom),
                           '--output', str(out / 'AXIOM_AUDIT.json'), '--run-id', run])
    execute('smoke', [lean, '--trust=0', '--run', 'Main.lean'])
    (out / 'negative-logs').mkdir()

    def native_job(job, scratch, environment):
        if job.abort:
            return job
        target = scratch / (job.job_id + '.lean')
        target.write_text(job.source_text, encoding='utf-8', newline='\n')
        tick = time.monotonic()
        result = subprocess.run([lean, '--trust=0', str(target)], cwd=PROJECT, env=env,
                                capture_output=True, text=True, encoding='utf-8', errors='replace')
        job.elapsed_s = time.monotonic() - tick
        job.exit_code = result.returncode
        job.output = result.stdout + result.stderr
        (out / 'negative-logs' / (job.job_id + '.log')).write_text(job.output, encoding='utf-8')
        return job

    neg.run_job = native_job
    neg.toolchain_env = lambda: dict(env)
    sys.argv = ['run_negative_controls.py', '--workers', '2', '--lean-threads', '2',
                '--output', str(out / 'NEGATIVE_CONTROLS_RECEIPT.json'),
                '--timing-output', str(out / 'NEGATIVE_TIMING.json'),
                '--scratch', str(out / 'negative-scratch'), '--run-id', run]
    assert neg.main() == 0, 'Negative controls or baselines failed'
    for name, command in [
        ('claims', [sys.executable, 'scripts/generate_claims.py', '--check']),
        ('coverage', [sys.executable, 'scripts/audit_module_coverage.py', '--check']),
        ('source-manifest', [sys.executable, 'scripts/generate_source_manifest.py', '.', 'SOURCE_MANIFEST.json', '--check']),
        ('metadata-tests', [sys.executable, '-m', 'unittest', 'discover', '-s', 'tests', '-v'])]:
        execute(name, command)
    assert not check_metadata.source_problems(PROJECT)
    assert not check_metadata.execution_problems(PROJECT)
    assert before == ev.identity(PROJECT, ev.files_under(PROJECT))
    assert binding == ev.proof_inputs(PROJECT)
    axioms = ev.read_json(out / 'AXIOM_AUDIT.json')
    negative = ev.read_json(out / 'NEGATIVE_CONTROLS_RECEIPT.json')
    assert negative['toolchain'] == version, 'Negative controls did not record the pinned runtime'
    result = {'schema': 'r14-native-linux-integration-v1', 'pass': True, 'release_pass': False,
              'run_id': run, 'project': before, 'proof_inputs': binding, 'inputs_unchanged': True,
              'runtime': {'version': version, 'lean_sha256': ev.sha256(runtime / 'bin/lean')},
              'modules': objects, 'axiom_claims': len(axioms['claims']),
              'negative_summary': negative['summary'], 'commands': commands,
              'finished_utc': dt.datetime.now(dt.timezone.utc).isoformat(),
              'elapsed_seconds': round(time.monotonic() - started, 3)}
    ev.write_json(out / 'R14_INTEGRATION.json', result)
    print(json.dumps(result), flush=True)
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
