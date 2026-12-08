#!/usr/bin/env python3
"""Module coverage audit: every Lean source file of the project must be gated.

A file is *gated* if it is reachable from the umbrella `BryantVerification.lean`
through imports, is imported by one of the check files, is built or elaborated
explicitly by `run_verification.ps1` (as a `lake build` target, a
`lake env lean` file, or a member of an `Invoke-ChunkBatches` directory), or is
listed in `claims.json` under `coverage.not_gated` with a reason.  Anything
else is an orphan and fails the audit.

The receipt (`external/MODULE_COVERAGE.json`) records the counts per category
and the not-gated entries; `--check` requires it to be current.

    python scripts/audit_module_coverage.py --check
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

PROJECT = Path(__file__).resolve().parents[1]
IMPORT_RE = re.compile(r"^import\s+(BryantVerification(?:\.[\w']+)*)\s*$", re.M)


def read(path: Path) -> str:
    return path.read_text(encoding="utf-8").replace("\r\n", "\n")


def module_path(module: str) -> Path:
    return PROJECT / (module.replace(".", "/") + ".lean")


def import_closure(start: list[Path]) -> set[str]:
    seen: set[str] = set()
    stack = list(start)
    while stack:
        path = stack.pop()
        rel = path.relative_to(PROJECT).as_posix()
        if rel in seen or not path.exists():
            continue
        seen.add(rel)
        for module in IMPORT_RE.findall(read(path)):
            stack.append(module_path(module))
    return seen


def gate_targets(script: str) -> tuple[set[str], set[str]]:
    """Modules built and directories batch-built by run_verification.ps1."""
    files: set[str] = set()
    for module in re.findall(r"'(BryantVerification(?:\.[\w']+)+)'", script):
        files.add(module_path(module).relative_to(PROJECT).as_posix())
    for path in re.findall(r"'((?:BryantVerification\\)?[\w\\]+\.lean)'", script):
        files.add(path.replace("\\", "/"))
    dirs: set[str] = set()
    for directory in re.findall(r"Join-Path \$project '([^']+)'\)\s*\d+", script):
        dirs.add(directory.replace("\\", "/"))
    return files, dirs


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--claims", type=Path, default=PROJECT / "claims.json")
    parser.add_argument("--output", type=Path, default=PROJECT / "external" / "MODULE_COVERAGE.json")
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()

    registry = json.loads(read(args.claims))
    not_gated = registry.get("coverage", {}).get("not_gated", [])

    umbrella = import_closure([PROJECT / "BryantVerification.lean"])
    check_files = [PROJECT / c for c in registry["check_files"]]
    roots = [PROJECT / "Main.lean", PROJECT / "AXLE_CHECK.lean"] + check_files
    check_closure = import_closure(roots) - umbrella
    script = read(PROJECT / "run_verification.ps1")
    target_files, target_dirs = gate_targets(script)

    all_files = sorted(p.relative_to(PROJECT).as_posix()
                       for p in (PROJECT / "BryantVerification").rglob("*.lean"))
    all_files += [p.name for p in PROJECT.glob("*.lean") if p.name != "lakefile.lean"]
    categories: dict[str, str] = {}
    orphans: list[str] = []
    for rel in all_files:
        if rel in umbrella:
            categories[rel] = "umbrella"
        elif rel in check_closure or rel in {p.name for p in roots}:
            categories[rel] = "check_file"
        elif rel in target_files or any(rel.startswith(d + "/") for d in target_dirs):
            categories[rel] = "gate_target"
        else:
            reason = None
            for entry in not_gated:
                if entry.get("path") == rel or ("path_prefix" in entry and rel.startswith(entry["path_prefix"])):
                    reason = entry["reason"]
                    break
            if reason is not None:
                categories[rel] = "not_gated"
            else:
                categories[rel] = "orphan"
                orphans.append(rel)

    counts: dict[str, int] = {}
    for category in categories.values():
        counts[category] = counts.get(category, 0) + 1
    unused_not_gated = [e for e in not_gated
                        if not any(categories.get(r) == "not_gated" and
                                   (e.get("path") == r or ("path_prefix" in e and r.startswith(e["path_prefix"])))
                                   for r in categories)]
    problems = [f"orphan module: {rel}" for rel in orphans]
    problems += [f"not_gated entry matches nothing: {e.get('path') or e.get('path_prefix')}"
                 for e in unused_not_gated]
    receipt = {
        "receipt_version": 1,
        "generator": "scripts/audit_module_coverage.py",
        "pass": not problems,
        "counts": dict(sorted(counts.items())),
        "total_lean_files": len(all_files),
        "not_gated": not_gated,
        "not_gated_files": sorted(r for r, c in categories.items() if c == "not_gated").__len__(),
        "orphans": orphans,
    }
    text = json.dumps(receipt, indent=2, ensure_ascii=False) + "\n"
    status = ", ".join(f"{k}={v}" for k, v in sorted(counts.items()))
    for problem in problems:
        print("PROBLEM: " + problem)
    if args.check:
        recorded = args.output.read_text(encoding="utf-8") if args.output.exists() else ""
        if problems:
            print(f"FAIL: module coverage: {status}")
            return 1
        if recorded != text:
            print(f"FAIL: module coverage receipt differs from {args.output}; {status}")
            return 1
        print(f"PASS: module coverage is current: {len(all_files)} Lean files, {status}")
        return 0
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(text, encoding="utf-8", newline="\n")
    print(f"wrote {args.output}: {len(all_files)} Lean files, {status}")
    return 0 if not problems else 1


if __name__ == "__main__":
    sys.exit(main())
