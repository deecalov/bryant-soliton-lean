#!/usr/bin/env python3
"""Content identities for gate inputs; generated evidence lives outside the source tree.

Proof receipts bind project Lean sources, registries, build configuration and
audit/generator code. A run additionally fingerprints all portable project
inputs, dependency sources/configuration and the actual Lean/Lake executables.
Build caches are deliberately excluded: independent .olean checking is R4.
"""
from __future__ import annotations

import argparse
import datetime as dt
import hashlib
import json
import os
import subprocess
import sys
import uuid
from pathlib import Path

PROJECT = Path(__file__).resolve().parents[1]
SECTION_ORDER = ['toolchain', 'external', 'receipts', 'registry', 'chunks', 'dyadic',
                 'boundary', 'payload', 'ssa-bounded', 'ssa-mass', 'build', 'axioms',
                 'smoke', 'negative']
LEAN_SECTIONS = set(SECTION_ORDER[4:])
CONFIG_NAMES = {'lean-toolchain', 'lakefile.lean', 'lakefile.toml', 'lake-manifest.json'}


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open('rb') as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b''):
            digest.update(block)
    return digest.hexdigest()


def read_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding='utf-8-sig'))


def write_json(path: Path, value: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    temporary = path.with_suffix(path.suffix + '.tmp')
    temporary.write_text(json.dumps(value, indent=2, ensure_ascii=False) + '\n', encoding='utf-8')
    temporary.replace(path)


def files_under(root: Path):
    for directory, dirs, files in os.walk(root):
        dirs[:] = sorted(d for d in dirs if d not in {'.git', '.lake', '__pycache__'})
        for name in sorted(files):
            if name == '.git':
                continue
            path = Path(directory) / name
            if path.suffix not in {'.pyc', '.zip'}:
                yield path


def identity(root: Path, paths) -> dict:
    digest = hashlib.sha256()
    count = 0
    # Preserve the established Windows ordering on Linux as well. Path's
    # native ordering depends on the host OS and is not a portable identity.
    for path in sorted(paths, key=lambda p: tuple(
            part.lower() for part in p.relative_to(root).parts)):
        record = [path.relative_to(root).as_posix(), sha256(path)]
        digest.update((json.dumps(record, ensure_ascii=True, separators=(',', ':')) + '\n').encode())
        count += 1
    return {'sha256': digest.hexdigest(), 'files': count}


def proof_inputs(root: Path = PROJECT) -> dict:
    paths = [p for p in files_under(root) if p.suffix == '.lean'
             or p.name in CONFIG_NAMES
             or p.relative_to(root).as_posix() in {'claims.json', 'negative/manifest.json', 'run_verification.ps1'}
             or (p.suffix == '.py' and p.relative_to(root).parts[0] == 'scripts')]
    return {'schema': 'project-proof-inputs-v1', **identity(root, paths)}


def binding_problems(receipt: dict, current: dict) -> list[str]:
    binding = receipt.get('source_binding')
    if binding is None:
        return ['legacy receipt has no source binding; rerun the audit on the current sources']
    if binding != current:
        return ['receipt source binding differs from current proof inputs; rerun the audit']
    return []


def git_identity(root: Path) -> dict:
    def git(*args):
        try:
            result = subprocess.run(['git', '-C', str(root), *args], capture_output=True, check=False)
            return result.stdout if result.returncode == 0 else None
        except OSError:
            return None
    head = git('rev-parse', 'HEAD')
    status = git('status', '--porcelain', '-z', '--untracked-files=all')
    return {'commit': head.decode().strip() if head else None,
            'dirty': bool(status) if status is not None else None}


def dependencies(root: Path, required: bool) -> dict:
    manifest = read_json(root / 'lake-manifest.json')
    result = {}
    for package in manifest.get('packages', []):
        if package['type'] == 'path':
            path = (root / package['dir']).resolve()
        else:
            path = root / manifest.get('packagesDir', '.lake/packages') / package['name']
        if not path.is_dir():
            if required:
                raise ValueError(f"missing dependency sources: {package['name']}")
            result[package['name']] = {'available': False, 'rev': package.get('rev')}
            continue
        paths = [p for p in files_under(path) if p.suffix == '.lean' or p.name in CONFIG_NAMES]
        if required and not paths:
            raise ValueError(f"empty dependency sources: {package['name']}")
        result[package['name']] = {'available': True, 'rev': package.get('rev'), **identity(path, paths)}
    return result


def runtime(root: Path, required: bool) -> dict:
    result = {'python': sys.version.split()[0]}
    binary_dir = root.parent / 'lean-4.34.0-rc1-windows' / 'bin'
    for name in ('lean', 'lake'):
        binary = binary_dir / (name + '.exe')
        if not binary.exists():
            if required:
                raise ValueError(f'missing executable: {binary}')
            result[name] = None
            continue
        version = subprocess.run([str(binary), '--version'], capture_output=True, text=True,
                                 check=True, timeout=30).stdout.strip()
        result[name] = {'sha256': sha256(binary), 'version': version}
    return result


def snapshot(root: Path, full: bool) -> dict:
    return {'project': identity(root, files_under(root)), 'proof_inputs': proof_inputs(root),
            'source_manifest_sha256': sha256(root / 'SOURCE_MANIFEST.json'),
            'git': git_identity(root), 'dependencies': dependencies(root, full),
            'runtime': runtime(root, full)}


def expected_sections(run: dict) -> dict[str, str]:
    profile = run.get('profile')
    if profile not in {'full', 'static'}:
        raise ValueError('unknown run profile')
    start = run.get('from', '')
    skip = run.get('skip', [])
    if start and start not in SECTION_ORDER or not isinstance(skip, list) or set(skip) - set(SECTION_ORDER):
        raise ValueError('invalid section selection')
    first = SECTION_ORDER.index(start) if start else 0
    return {key: ('skipped' if index < first or key in skip
                  or (profile == 'static' and key in LEAN_SECTIONS)
                  or (key == 'negative' and run.get('negative_controls') is not True)
                  else 'passed') for index, key in enumerate(SECTION_ORDER)}


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument('action', choices=['start', 'finish'])
    parser.add_argument('--root', type=Path, default=PROJECT)
    parser.add_argument('--output', type=Path, required=True)
    parser.add_argument('--start', type=Path)
    parser.add_argument('--profile', choices=['full', 'static'], default='full')
    args = parser.parse_args()
    try:
        current = snapshot(args.root.resolve(), args.profile == 'full')
        now = dt.datetime.now(dt.timezone.utc).isoformat()
        if args.action == 'start':
            value = {'version': 1, 'run_id': str(uuid.uuid4()), 'time': now, 'inputs': current}
        else:
            if args.start is None:
                parser.error('--start is required for finish')
            start = read_json(args.start)
            value = {'version': 1, 'run_id': start['run_id'], 'time': now,
                     'inputs': current, 'unchanged': current == start['inputs']}
        write_json(args.output, value)
        if args.action == 'finish' and not value['unchanged']:
            print('FAIL: gate inputs changed during the run')
            return 1
        print(f"PASS: gate evidence {args.action} {value['run_id']}")
        return 0
    except (OSError, ValueError, subprocess.SubprocessError) as error:
        print(f'FAIL: gate evidence: {error}')
        return 1


if __name__ == '__main__':
    raise SystemExit(main())
