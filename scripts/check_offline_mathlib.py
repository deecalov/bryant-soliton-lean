#!/usr/bin/env python3
"""Bind a Git-free offline Mathlib bundle to the verified upstream source pin."""
import argparse
import hashlib
import json
import os
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def identity(root):
    records = []
    for directory, dirs, files in os.walk(root):
        dirs[:] = sorted(d for d in dirs if d not in {'.lake', '.git', '__pycache__'})
        for name in sorted(files):
            path = Path(directory) / name
            if path.suffix == '.lean' or path.relative_to(root).as_posix() in {
                    'lean-toolchain', 'lakefile.toml', 'lake-manifest.json'}:
                # The original Windows source archive uses CRLF. Compare the
                # same Lean/config text with the pinned Git checkout using LF.
                data = path.read_bytes().replace(b'\r\n', b'\n')
                records.append([path.relative_to(root).as_posix(), hashlib.sha256(data).hexdigest()])
    blob = ''.join(json.dumps(r, separators=(',', ':')) + '\n' for r in sorted(records)).encode()
    return {'files': len(records), 'sha256': hashlib.sha256(blob).hexdigest()}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('root', type=Path)
    parser.add_argument('--write-override', type=Path)
    args = parser.parse_args()
    expected = json.loads((ROOT / 'ci/legacy_mathlib_sources.json').read_text())
    assert identity(args.root.resolve()) == expected['sources'], 'Offline Mathlib sources differ from the pinned commit'
    if args.write_override:
        args.write_override.parent.mkdir(parents=True, exist_ok=True)
        args.write_override.write_text(json.dumps({'version': '1.2.0', 'packages': [{
            'type': 'path', 'scope': '', 'name': 'mathlib', 'dir': str(args.root.resolve()),
            'manifestFile': 'lake-manifest.json', 'configFile': 'lakefile.lean',
            'inherited': False}]}, indent=2) + '\n', encoding='utf-8', newline='\n')
    print('PASS: offline Mathlib source identity ' + expected['revision'])


if __name__ == '__main__':
    main()
