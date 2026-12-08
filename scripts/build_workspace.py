#!/usr/bin/env python3
"""Build both pinned Lean projects in separate processes and object directories.

No WSL/service management. Low memory is a failure to start, never permission
to stop another workload. This is an integration build, not the release gate.
"""
from __future__ import annotations

import argparse
import ctypes
import datetime as dt
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parents[1]


def read(path):
    return json.loads(path.read_text(encoding='utf-8'))


def validate(root=ROOT):
    config = read(root / 'workspace.json')
    for project in config['projects']:
        folder = root / project['path']
        assert (folder / 'lean-toolchain').read_text().strip() == project['toolchain']
        packages = read(folder / 'lake-manifest.json')['packages']
        for package in packages:
            assert package['type'] == 'git', f"Unpinned dependency: {package['name']}"
            assert re.fullmatch('[0-9a-f]{40}', package['rev']), package
        for name in ('mathlib', 'DifferentialGeometry'):
            if name in project:
                locked = next(p for p in packages if p['name'] == name)
                assert locked['rev'] == project[name], f'{name} lock mismatch'
                assert project[name] in (folder / 'lakefile.lean').read_text(), name
    geometry = root / 'geometry'
    origins = read(geometry / 'provenance/SOURCES.json')['modules']
    expected = {x['path'] for x in origins} | {'src/BryantWorkspace.lean'}
    actual = {p.relative_to(geometry).as_posix() for p in (geometry / 'src').rglob('*.lean')}
    assert actual == expected, f'Geometry source inventory changed: {actual ^ expected}'
    for item in origins:
        path = geometry / item['path']
        module = '.'.join(path.relative_to(geometry / 'src').with_suffix('').parts)
        assert module == item['module'], f'Geometry module name mismatch: {path}'
        assert hashlib.sha256(path.read_bytes()).hexdigest() == item['sha256'], f'Geometry source hash mismatch: {module}'
    imported = re.findall(r'^import (\S+)$', (geometry / 'src/BryantWorkspace.lean').read_text(), re.M)
    assert len(imported) == len(set(imported)) == len(origins)
    assert set(imported) == {x['module'] for x in origins}, 'Umbrella coverage mismatch'
    return config


def available_memory():
    if sys.platform == 'win32':
        class MemoryStatus(ctypes.Structure):
            _fields_ = [('length', ctypes.c_ulong), ('load', ctypes.c_ulong)] + [
                (n, ctypes.c_ulonglong) for n in ('total', 'available', 'page_total',
                    'page_available', 'virtual_total', 'virtual_available', 'extended')]
        status = MemoryStatus()
        status.length = ctypes.sizeof(status)
        if not ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(status)):
            raise OSError('Cannot read available physical memory')
        return status.available
    if sys.platform.startswith('linux'):
        lines = Path('/proc/meminfo').read_text().splitlines()
        return int(next(x.split()[1] for x in lines if x.startswith('MemAvailable:'))) * 1024
    raise RuntimeError('Memory measurement is implemented for Windows and Linux')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--project', choices=['all', 'legacy', 'geometry'], default='all')
    parser.add_argument('--check-only', action='store_true')
    parser.add_argument('--runtime-legacy', type=Path, help='Explicit pinned toolchain directory')
    parser.add_argument('--runtime-geometry', type=Path, help='Explicit pinned toolchain directory')
    parser.add_argument('--fetch-cache', action='store_true', help='Fetch matching Mathlib caches first')
    parser.add_argument('--offline-mathlib', type=Path, help='Verified Git-free legacy Mathlib bundle')
    parser.add_argument('--output', type=Path, default=ROOT / '.lake/workspace/BUILD.json')
    args = parser.parse_args()
    config = validate()
    if args.check_only:
        count = len(read(ROOT / 'geometry/provenance/SOURCES.json')['modules'])
        print(f'PASS: workspace pins and all {count} geometry modules covered by the umbrella')
        return 0
    started = time.monotonic()
    report = {'schema': 'bryant-workspace-build-v1', 'pass': False, 'release_pass': False,
              'kernel_replay_performed': False, 'projects': []}
    args.output.parent.mkdir(parents=True, exist_ok=True)
    try:
        for project in config['projects']:
            if args.project not in ('all', project['name']):
                continue
            free = available_memory()
            if free < 16 * 1024 ** 3:
                raise RuntimeError(f'{free / 1024 ** 3:.1f} GiB available; need 16 GiB. Defer or use another host.')
            folder = ROOT / project['path']
            lock_hash = hashlib.sha256((folder / 'lake-manifest.json').read_bytes()).hexdigest()
            runtime = getattr(args, 'runtime_' + project['name'])
            env = dict(os.environ, LEAN_NUM_THREADS='2')
            env.pop('LEAN_PATH', None)
            env.pop('LEAN_SYSROOT', None)
            if runtime:
                binary = runtime.resolve() / 'bin'
                env['PATH'] = str(binary) + os.pathsep + env.get('PATH', '')
                lake = [str(binary / ('lake.exe' if sys.platform == 'win32' else 'lake'))]
            else:
                lake = ['elan', 'run', project['toolchain'], 'lake']
            offline = args.offline_mathlib
            if project['name'] == 'legacy' and offline is None:
                bundled = ROOT.parent / 'mathlib4'
                if bundled.is_dir() and not (bundled / '.git').exists():
                    offline = bundled
            if project['name'] == 'legacy' and offline:
                override = args.output.resolve().parent / 'OFFLINE_PACKAGES.json'
                subprocess.run([sys.executable, str(ROOT / 'scripts/check_offline_mathlib.py'),
                    str(offline.resolve()), '--write-override', str(override)], check=True)
                lake += ['--packages=' + str(override)]
            record = {'name': project['name'], 'toolchain': project['toolchain'], 'commands': []}
            report['projects'].append(record)
            version = subprocess.check_output(lake + ['env', 'lean', '--version'], cwd=folder, env=env, text=True).strip()
            expected = project['toolchain'].split(':v')[1]
            if f'version {expected},' not in version:
                raise RuntimeError('Wrong compiler: ' + version)
            record['version'] = version
            # Lake must not silently move a checked-in lock while loading it.
            assert validate() == config
            assert hashlib.sha256((folder / 'lake-manifest.json').read_bytes()).hexdigest() == lock_hash, 'Lake changed the dependency lock'
            commands = ([['exe', 'cache', 'get']] if args.fetch_cache else []) + [['build', project['target']]]
            for command in commands:
                log = args.output.parent / (project['name'] + '-' + command[0] + '.log')
                tick = time.monotonic()
                print(project['name'] + ': ' + ' '.join(lake + command), flush=True)
                with log.open('w', encoding='utf-8') as stream:
                    result = subprocess.run(lake + command, cwd=folder, env=env, stdout=stream, stderr=subprocess.STDOUT)
                record['commands'].append({'args': command, 'exit_code': result.returncode,
                    'seconds': round(time.monotonic() - tick, 3),
                    'log_sha256': hashlib.sha256(log.read_bytes()).hexdigest()})
                if result.returncode:
                    print(log.read_text(encoding='utf-8', errors='replace')[-8000:])
                    raise RuntimeError(f'Build failed; see {log}')
            record['pass'] = True
            assert hashlib.sha256((folder / 'lake-manifest.json').read_bytes()).hexdigest() == lock_hash, 'Build changed the dependency lock'
        report['pass'] = True
        return 0
    finally:
        report['elapsed_seconds'] = round(time.monotonic() - started, 3)
        report['finished_utc'] = dt.datetime.now(dt.timezone.utc).isoformat()
        args.output.write_text(json.dumps(report, indent=2) + '\n', encoding='utf-8')


if __name__ == '__main__':
    raise SystemExit(main())
