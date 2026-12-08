#!/usr/bin/env python3
"""Run the complete fixed-centered primary/boundary audit and seal a report.

This is deliberately an external reproducibility checker, not a Lean proof.
It runs the two exact-integer mirrors on disjoint deterministic row slices,
rejects any failed or short slice, and writes a canonical JSON report whose
SHA-256 also commits to both checker sources and both binary inputs.
"""
from __future__ import annotations

import argparse
import concurrent.futures
import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parent.parent
PRIMARY = ROOT / "scripts" / "prototype_centered_fixed.py"
BOUNDARY = ROOT / "scripts" / "audit_fixed_centered_boundaries.py"
DEFAULT_SOURCE = ROOT / "external" / "mpfi_box_certificate.csv.gz"
DEFAULT_ATLAS = (ROOT / "external" / "mpfi_reproducer" / "results" /
                 "atlas_data.bin")
ROW_COUNT = 103_016

PRIMARY_RE = re.compile(
    r"precision=(\d+) rows=(\d+) failed=(\d+) ops=(\d+)")
BOUNDARY_RE = re.compile(
    r"precision=(\d+) rows=(\d+) boundary_cases=(\d+) "
    r"failed=(\d+) ops=(\d+)")


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for block in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest().upper()


def slices(workers: int) -> list[tuple[int, int]]:
    quotient, remainder = divmod(ROW_COUNT, workers)
    result: list[tuple[int, int]] = []
    start = 0
    for index in range(workers):
        count = quotient + (1 if index < remainder else 0)
        result.append((start, count))
        start += count
    assert start == ROW_COUNT
    return result


def run_slice(kind: str, script: Path, precision: int, source: Path,
              atlas: Path, start: int, count: int) -> dict[str, int | str]:
    command = [
        sys.executable, str(script),
        "--precision", str(precision),
        "--source", str(source),
        "--atlas", str(atlas),
        "--start", str(start),
        "--count", str(count),
    ]
    completed = subprocess.run(
        command, cwd=ROOT, check=False, text=True,
        stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
    )
    output = completed.stdout.strip()
    if completed.returncode != 0:
        raise RuntimeError(
            f"{kind} slice {start}:{start + count} failed "
            f"with exit {completed.returncode}:\n{output}")
    match = (PRIMARY_RE if kind == "primary" else BOUNDARY_RE).search(output)
    if match is None:
        raise RuntimeError(f"unrecognized {kind} output:\n{output}")
    values = tuple(map(int, match.groups()))
    if kind == "primary":
        found_precision, rows, failed, operations = values
        boundary_cases = 0
    else:
        found_precision, rows, boundary_cases, failed, operations = values
    if found_precision != precision or rows != count or failed != 0:
        raise RuntimeError(
            f"invalid {kind} summary for {start}:{start + count}: {output}")
    return {
        "kind": kind,
        "start": start,
        "rows": rows,
        "boundary_cases": boundary_cases,
        "failures": failed,
        "operations": operations,
    }


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--precision", type=int, default=96)
    parser.add_argument("--workers", type=int, default=4)
    parser.add_argument("--source", type=Path, default=DEFAULT_SOURCE)
    parser.add_argument("--atlas", type=Path, default=DEFAULT_ATLAS)
    parser.add_argument(
        "--output", type=Path,
        default=ROOT / "external" / "fixed_centered_audit_p96.json")
    parser.add_argument(
        "--check", action="store_true",
        help="rerun the audit and require the existing canonical report")
    args = parser.parse_args()
    if args.precision <= 0 or args.workers <= 0:
        raise ValueError("precision and workers must be positive")
    source = args.source.resolve()
    atlas = args.atlas.resolve()
    source_hash_before = sha256(source)
    atlas_hash_before = sha256(atlas)
    jobs = [
        (kind, script, start, count)
        for kind, script in (("primary", PRIMARY), ("boundary", BOUNDARY))
        for start, count in slices(args.workers)
    ]
    results: list[dict[str, int | str]] = []
    with concurrent.futures.ThreadPoolExecutor(
            max_workers=args.workers) as executor:
        futures = [
            executor.submit(run_slice, kind, script, args.precision,
                            source, atlas, start, count)
            for kind, script, start, count in jobs
        ]
        for future in concurrent.futures.as_completed(futures):
            results.append(future.result())
    source_hash_after = sha256(source)
    atlas_hash_after = sha256(atlas)
    if source_hash_after != source_hash_before:
        raise RuntimeError("CSV.GZ changed while the audit was running")
    if atlas_hash_after != atlas_hash_before:
        raise RuntimeError("atlas_data.bin changed while the audit was running")
    results.sort(key=lambda item: (str(item["kind"]), int(item["start"])))

    def aggregate(kind: str) -> dict[str, int]:
        chosen = [item for item in results if item["kind"] == kind]
        return {
            "rows": sum(int(item["rows"]) for item in chosen),
            "boundary_cases": sum(int(item["boundary_cases"])
                                  for item in chosen),
            "failures": sum(int(item["failures"]) for item in chosen),
            "operations": sum(int(item["operations"]) for item in chosen),
        }

    report = {
        "schema": "bryant-fixed-centered-audit-v1",
        "status": "PASS",
        "precision_bits": args.precision,
        "expected_rows": ROW_COUNT,
        "inputs": {
            "csv_gz": {
                "path": source.relative_to(ROOT).as_posix(),
                "bytes": source.stat().st_size,
                "sha256": source_hash_after,
            },
            "atlas_data": {
                "path": atlas.relative_to(ROOT).as_posix(),
                "bytes": atlas.stat().st_size,
                "sha256": atlas_hash_after,
            },
        },
        "checkers": {
            PRIMARY.name: sha256(PRIMARY),
            BOUNDARY.name: sha256(BOUNDARY),
        },
        "primary": aggregate("primary"),
        "boundary": aggregate("boundary"),
        "segments": results,
    }
    if report["primary"]["rows"] != ROW_COUNT:
        raise RuntimeError("primary audit did not cover every row")
    if report["boundary"]["rows"] != ROW_COUNT:
        raise RuntimeError("boundary audit did not visit every row")
    if report["primary"]["failures"] or report["boundary"]["failures"]:
        raise RuntimeError("audit has failures")
    encoded = (json.dumps(report, ensure_ascii=False, sort_keys=True,
                          indent=2) + "\n").encode("utf-8")
    if args.check:
        if not args.output.exists() or args.output.read_bytes() != encoded:
            raise SystemExit(f"stale or missing report: {args.output}")
    else:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_bytes(encoded)
    print(f"PASS: rows={ROW_COUNT} "
          f"boundary_cases={report['boundary']['boundary_cases']} "
          f"report={args.output}")
    print(f"report_sha256={hashlib.sha256(encoded).hexdigest().upper()}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
