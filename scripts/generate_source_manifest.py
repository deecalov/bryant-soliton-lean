#!/usr/bin/env python3
"""Generate or verify a deterministic SHA-256 manifest of portable project files.

The walk prunes `.lake`, `.git`, `__pycache__` and the regenerable
`external/mpfi_reproducer/output` tree *before* descending into them, so the
build tree and the git object store are never listed; the earlier
`sorted(root.rglob("*"))` listed hundreds of thousands of `.lake` entries
first and once ran out of memory.  The output format and ordering are
unchanged: entries are sorted by relative path exactly as before.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
from pathlib import Path

PRUNED_DIRS = {".lake", ".git", "__pycache__"}
PRUNED_RELATIVE = (Path("external") / "mpfi_reproducer" / "output",)
SKIPPED_SUFFIXES = {".pyc", ".zip"}


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for block in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def portable_files(root: Path, output_resolved: Path) -> list[Path]:
    """Relative paths of every file that belongs to the manifest."""
    relative_paths: list[Path] = []
    for dirpath, dirnames, filenames in os.walk(root):
        current = Path(dirpath)
        relative_dir = current.relative_to(root)
        dirnames[:] = sorted(
            name for name in dirnames
            if name not in PRUNED_DIRS
            and (relative_dir / name) not in PRUNED_RELATIVE
        )
        for name in filenames:
            if name == '.git':
                continue
            path = current / name
            if not path.is_file() or path.suffix in SKIPPED_SUFFIXES:
                continue
            if path.resolve() == output_resolved:
                continue
            relative_paths.append(relative_dir / name)
    # Match the original Windows manifest order on every operating system.
    return sorted(relative_paths, key=lambda p: tuple(part.lower() for part in p.parts))


def generate(root: Path, output: Path) -> str:
    output_resolved = output.resolve()
    files: list[dict[str, object]] = []
    for relative in portable_files(root, output_resolved):
        path = root / relative
        files.append({
            "path": relative.as_posix(),
            "bytes": path.stat().st_size,
            "sha256": sha256(path),
        })
    return json.dumps({"files": files}, indent=2, ensure_ascii=False) + "\n"


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("root", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    expected = generate(args.root, args.output)
    if args.check:
        actual = args.output.read_text(encoding="utf-8") if args.output.exists() else ""
        if actual != expected:
            print(f"source manifest differs: {args.output}")
            return 1
        print(f"source manifest is current: {args.output}")
        return 0
    args.output.write_text(expected, encoding="utf-8", newline="\n")
    print(f"wrote {args.output}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
