#!/usr/bin/env python3
"""Generate compact kernel certificates for all centered boundary domains.

The source rectangles are exactly the rectangles used by
``generate_fixed_centered_replay.py``.  Unlike those large arithmetic modules,
the output here retains only address and four endpoint words.  Lean checks
that the addresses are the canonical selector family and that every generated
rectangle contains the exact rational ``addressSlice``.
"""
from __future__ import annotations

import argparse
import math
from pathlib import Path

from audit_fixed_centered_boundaries import boundary_record, candidate_cases
from generate_fixed_centered_replay import Atlas, ROW_CHUNK_SIZE, load_rows
from generate_lean_mpfi_selector_geometry import (
    EXPECTED_CASES,
    EXPECTED_ROWS,
    preflight_candidate_geometry,
)


def local_address(target: tuple[int, int, int]) -> str:
    n_cell, coordinate_cell, second = target
    second_text = "none" if second < 0 else f"some {second}"
    return f"⟨{n_cell}, {coordinate_cell}, {second_text}⟩"


def render_case(
    row_index: int,
    target: tuple[int, int, int],
    n_bounds: tuple[float, float],
    coordinate_bounds: tuple[float, float],
) -> str:
    _, _, words = boundary_record(
        row_index, target, n_bounds, coordinate_bounds
    )
    n_lower, n_upper, coordinate_lower, coordinate_upper, _, _ = words
    return (
        f"⟨{local_address(target)}, "
        f"⟨{n_lower}, {n_upper}, {coordinate_lower}, {coordinate_upper}⟩⟩"
    )


def render_attachment(atlas: Atlas, row_index: int, row: dict[str, str]) -> tuple[str, int]:
    cases = [
        render_case(row_index, target, n_bounds, coordinate_bounds)
        for target, n_bounds, coordinate_bounds in candidate_cases(atlas, row)
    ]
    if not cases:
        return "⟨[]⟩", 0
    return "⟨[\n      " + ",\n      ".join(cases) + "\n    ]⟩", len(cases)


def render_chunk(
    atlas: Atlas, rows: list[dict[str, str]], chunk_index: int
) -> tuple[str, int, int]:
    start = chunk_index * ROW_CHUNK_SIZE
    chosen = rows[start : start + ROW_CHUNK_SIZE]
    rendered: list[str] = []
    case_count = 0
    for offset, row in enumerate(chosen):
        attachment, cases = render_attachment(atlas, start + offset, row)
        rendered.append(attachment)
        case_count += cases
    entries = ",\n  ".join(rendered)
    namespace = (
        "BryantVerification.Generated.MPFICenteredBoundaryCompatibilityChunks."
        f"Chunk{chunk_index:03d}"
    )
    geometry = (
        "BryantVerification.Generated.MPFISelectorGeometryChunks."
        f"Chunk{chunk_index:03d}"
    )
    text = f"""import BryantVerification.MPFICenteredBoundaryCompatibilityCore
import BryantVerification.Generated.MPFISelectorGeometryChunks.Chunk{chunk_index:03d}

/-! Generated fixed-boundary domain compatibility for source row chunk
{chunk_index:03d}.  This module contains no spline coefficients or AD2 output
intervals. -/

namespace {namespace}

open BryantVerification.MPFIKernel.MPFICenteredBoundaryCompatibility

set_option maxRecDepth 100000 in
abbrev attachments : List FixedBoundaryDomainRowBits := [
  {entries}
]

set_option maxRecDepth 1000000 in
set_option maxHeartbeats 0 in
theorem audit : fixedBoundaryRowsAuditB
    BryantVerification.Generated.MPFIEvaluatorData.knots
    {geometry}.certified.rows
    {geometry}.certified.geometries attachments = true := by rfl

set_option maxRecDepth 1000000 in
def certified : CertifiedFixedBoundaryDomains
    BryantVerification.Generated.MPFIEvaluatorData.knots where
  geometry := {geometry}.certified
  attachments := attachments
  audit := audit
  caseCount := {case_count}
  caseCount_eq := by rfl

end {namespace}
"""
    return text, len(chosen), case_count


def render_aggregate(chunk_count: int, row_count: int, case_count: int) -> str:
    imports = "\n".join(
        "import BryantVerification.Generated."
        f"MPFICenteredBoundaryCompatibilityChunks.Chunk{index:03d}"
        for index in range(chunk_count)
    )
    aliases = "\n".join(
        f"private abbrev c{index:03d} := "
        "MPFICenteredBoundaryCompatibilityChunks."
        f"Chunk{index:03d}.certified"
        for index in range(chunk_count)
    )
    expression = "c000"
    for index in range(1, chunk_count):
        expression = f"({expression}).append c{index:03d}"
    return f"""{imports}

/-! Generated aggregate for all fixed centered boundary replay domains. -/

namespace BryantVerification.Generated.MPFICenteredBoundaryCompatibilityChunks

open BryantVerification.MPFIKernel.MPFICenteredBoundaryCompatibility

{aliases}

set_option maxRecDepth 100000 in
def certified : CertifiedFixedBoundaryDomains
    BryantVerification.Generated.MPFIEvaluatorData.knots := {expression}

set_option maxRecDepth 100000 in
theorem row_count : certified.geometry.rowCount = {row_count} := by rfl

set_option maxRecDepth 100000 in
theorem boundary_case_count : certified.caseCount = {case_count} := by rfl

end BryantVerification.Generated.MPFICenteredBoundaryCompatibilityChunks
"""


def write_or_check(path: Path, content: str, check: bool) -> None:
    if check:
        if not path.exists():
            raise SystemExit(f"missing generated file: {path}")
        if path.read_text(encoding="utf-8") != content:
            raise SystemExit(f"stale generated file: {path}")
        return
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding="utf-8", newline="\n")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--source", type=Path,
        default=Path("external/mpfi_box_certificate.csv.gz")
    )
    parser.add_argument(
        "--atlas", type=Path,
        default=Path("external/mpfi_reproducer/results/atlas_data.bin")
    )
    parser.add_argument(
        "--output-dir", type=Path,
        default=Path(
            "BryantVerification/Generated/"
            "MPFICenteredBoundaryCompatibilityChunks"
        )
    )
    parser.add_argument(
        "--aggregate-output", type=Path,
        default=Path(
            "BryantVerification/Generated/"
            "MPFICenteredBoundaryCompatibilityChunks.lean"
        )
    )
    parser.add_argument("--chunk-index", type=int)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()

    rows = load_rows(args.source)
    if len(rows) != EXPECTED_ROWS:
        raise SystemExit(f"row count mismatch: {len(rows)} != {EXPECTED_ROWS}")
    atlas = Atlas(args.atlas)
    raw_cases, feasible_cases = preflight_candidate_geometry(atlas, rows)
    if feasible_cases != EXPECTED_CASES:
        raise SystemExit(
            f"boundary case mismatch: {feasible_cases} != {EXPECTED_CASES}"
        )
    chunk_count = math.ceil(len(rows) / ROW_CHUNK_SIZE)
    indices = (
        [args.chunk_index]
        if args.chunk_index is not None
        else list(range(chunk_count))
    )
    if any(index < 0 or index >= chunk_count for index in indices):
        raise SystemExit(f"chunk index must be in 0..{chunk_count - 1}")

    if args.check and args.chunk_index is None:
        expected_paths = {
            (args.output_dir / f"Chunk{index:03d}.lean").resolve()
            for index in range(chunk_count)
        }
        actual_paths = {
            path.resolve() for path in args.output_dir.glob("Chunk*.lean")
        }
        extras = sorted(actual_paths - expected_paths)
        missing = sorted(expected_paths - actual_paths)
        if extras or missing:
            raise SystemExit(
                "generated chunk inventory mismatch: "
                f"extras={extras[:10]!r} missing={missing[:10]!r}"
            )

    total_rows = 0
    total_cases = 0
    for index in indices:
        content, row_count, case_count = render_chunk(atlas, rows, index)
        write_or_check(args.output_dir / f"Chunk{index:03d}.lean", content, args.check)
        total_rows += row_count
        total_cases += case_count

    if args.chunk_index is None:
        if total_rows != EXPECTED_ROWS or total_cases != EXPECTED_CASES:
            raise SystemExit(
                f"aggregate mismatch: rows={total_rows}, cases={total_cases}"
            )
        aggregate = render_aggregate(chunk_count, total_rows, total_cases)
        write_or_check(args.aggregate_output, aggregate, args.check)

    print(
        f"chunks={len(indices)} rows={total_rows} boundary_cases={total_cases} "
        f"cartesian_cases={raw_cases} filtered_cases={raw_cases-feasible_cases} "
        f"mode={'check' if args.check else 'write'}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
