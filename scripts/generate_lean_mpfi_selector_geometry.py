#!/usr/bin/env python3
"""Generate canonical finite selector-geometry certificates for every MPFI row.

The output contains owner indices and the complete finite list of candidate
cell addresses.  Lean independently checks endpoint ownership from the exact
binary64 row/knot words and gives every boundary address its exact canonical
selector slice.  Attaching external replay-domain rectangles, spline
coefficients, and centered-AD2 arithmetic is intentionally a separate layer.
"""
from __future__ import annotations

import argparse
import math
from fractions import Fraction
from pathlib import Path

from audit_fixed_centered_boundaries import (
    candidate_cases,
    direct_owner,
    fraction_owner,
)
from generate_fixed_centered_replay import Atlas, ROW_CHUNK_SIZE, load_rows


EXPECTED_ROWS = 103_016
EXPECTED_CARTESIAN_CASES = 170_328
EXPECTED_CASES = 169_513
EXPECTED_FILTERED_CASES = EXPECTED_CARTESIAN_CASES - EXPECTED_CASES


def local_address(n_cell: int, coordinate_cell: int, second: int) -> str:
    second_text = "none" if second < 0 else f"some {second}"
    return f"⟨{n_cell}, {coordinate_cell}, {second_text}⟩"


def owner_indices(atlas: Atlas, row: dict[str, str]) -> tuple[int, ...]:
    chart = int(row["chart"])
    n_lower = float.fromhex(row["n_lo"])
    n_upper = float.fromhex(row["n_hi"])
    coordinate_lower = float.fromhex(row["coord_lo"])
    coordinate_upper = float.fromhex(row["coord_hi"])
    coordinate_knots = atlas.zk if chart == 2 else atlas.xk
    reciprocal_lower = reciprocal_upper = 0
    if chart == 1:
        reciprocal_lower = fraction_owner(
            atlas.zk, Fraction(1, 1) / Fraction.from_float(coordinate_upper)
        )
        reciprocal_upper = fraction_owner(
            atlas.zk, Fraction(1, 1) / Fraction.from_float(coordinate_lower)
        )
    return (
        direct_owner(atlas.nk, n_lower),
        direct_owner(atlas.nk, n_upper),
        direct_owner(coordinate_knots, coordinate_lower),
        direct_owner(coordinate_knots, coordinate_upper),
        reciprocal_lower,
        reciprocal_upper,
    )


def cartesian_owner_addresses(
    atlas: Atlas, row: dict[str, str]
) -> list[tuple[int, int, int]]:
    """Independently reconstruct Lean's unfiltered inclusive owner product."""
    chart = int(row["chart"])
    owners = owner_indices(atlas, row)
    n_cells = range(owners[0], owners[1] + 1)
    coordinate_cells = range(owners[2], owners[3] + 1)
    if chart == 1:
        reciprocal_cells = range(owners[4], owners[5] + 1)
        return [
            (n_cell, x_cell, z_cell)
            for n_cell in n_cells
            for x_cell in coordinate_cells
            for z_cell in reciprocal_cells
        ]
    return [
        (n_cell, coordinate_cell, -1)
        for n_cell in n_cells
        for coordinate_cell in coordinate_cells
    ]


def exact_direct_slice(
    knots: tuple[float, ...], lower: Fraction, upper: Fraction, cell: int
) -> tuple[Fraction, Fraction]:
    """Exact Fraction counterpart of Lean's right-owned `directSlice`."""
    cuts = tuple(Fraction.from_float(value) for value in knots[1:-1])
    slice_lower = lower if cell == 0 else max(lower, cuts[cell - 1])
    slice_upper = upper if cell == len(cuts) else min(upper, cuts[cell])
    return slice_lower, slice_upper


def exact_blend_pair_feasible(
    atlas: Atlas, row: dict[str, str], x_cell: int, z_cell: int
) -> bool:
    """Exact nonempty direct/reciprocal intersection, with no float halo."""
    lower = Fraction.from_float(float.fromhex(row["coord_lo"]))
    upper = Fraction.from_float(float.fromhex(row["coord_hi"]))
    x_lower, x_upper = exact_direct_slice(atlas.xk, lower, upper, x_cell)
    z_lower, z_upper = exact_direct_slice(
        atlas.zk, Fraction(1, 1) / upper, Fraction(1, 1) / lower, z_cell
    )
    return max(x_lower, Fraction(1, 1) / z_upper) <= min(
        x_upper, Fraction(1, 1) / z_lower
    )


def preflight_candidate_geometry(
    atlas: Atlas, rows: list[dict[str, str]]
) -> tuple[int, int]:
    """Catch candidate-order/filter drift before the bounded Lean build.

    This path deliberately does not reuse `candidate_cases` to construct its
    result: it rebuilds the Cartesian owner ranges and applies an exact
    Fraction nonempty-slice test.  Only then is its ordered result compared to
    the physical replay generator.
    """
    raw_total = 0
    feasible_total = 0
    for row_index, row in enumerate(rows):
        chart = int(row["chart"])
        primary = (
            int(row["n_index"]),
            int(row["coord_index"]),
            int(row["coord_index_2"]),
        )
        raw = [
            address
            for address in cartesian_owner_addresses(atlas, row)
            if address != primary
        ]
        feasible = [
            address
            for address in raw
            if chart != 1
            or exact_blend_pair_feasible(atlas, row, address[1], address[2])
        ]
        physical = [target for target, _, _ in candidate_cases(atlas, row)]
        if feasible != physical:
            raise SystemExit(
                "candidate preflight mismatch at row "
                f"{row_index}: cartesian={len(raw)} "
                f"feasible={len(feasible)} physical={len(physical)}"
            )
        raw_total += len(raw)
        feasible_total += len(feasible)
    filtered_total = raw_total - feasible_total
    if (
        raw_total != EXPECTED_CARTESIAN_CASES
        or feasible_total != EXPECTED_CASES
        or filtered_total != EXPECTED_FILTERED_CASES
    ):
        raise SystemExit(
            "candidate preflight totals mismatch: "
            f"raw={raw_total}/{EXPECTED_CARTESIAN_CASES} "
            f"feasible={feasible_total}/{EXPECTED_CASES} "
            f"filtered={filtered_total}/{EXPECTED_FILTERED_CASES}"
        )
    return raw_total, feasible_total


def render_geometry(atlas: Atlas, row: dict[str, str]) -> tuple[str, int]:
    owners = owner_indices(atlas, row)
    primary = (
        int(row["n_index"]),
        int(row["coord_index"]),
        int(row["coord_index_2"]),
    )
    boundaries: list[str] = []
    for target, _, _ in candidate_cases(atlas, row):
        boundaries.append(local_address(*target))
    cases = "[]" if not boundaries else "[\n      " + ",\n      ".join(boundaries) + "\n    ]"
    text = (
        "⟨⟨"
        + ", ".join(str(value) for value in owners)
        + "⟩, "
        + local_address(*primary)
        + ", "
        + cases
        + "⟩"
    )
    return text, len(boundaries)


def render_chunk(
    atlas: Atlas, rows: list[dict[str, str]], chunk_index: int,
    debug_count: int | None = None,
) -> tuple[str, int, int]:
    start = chunk_index * ROW_CHUNK_SIZE
    chosen = rows[start : start + ROW_CHUNK_SIZE]
    if debug_count is not None:
        chosen = chosen[:debug_count]
    rendered: list[str] = []
    case_count = 0
    for row in chosen:
        geometry, cases = render_geometry(atlas, row)
        rendered.append(geometry)
        case_count += cases
    entries = ",\n  ".join(rendered)
    suffix = "Debug" if debug_count is not None else ""
    namespace = (
        f"BryantVerification.Generated.MPFISelectorGeometryChunks."
        f"Chunk{chunk_index:03d}{suffix}"
    )
    source_namespace = f"BryantVerification.Generated.MPFIRowChunks.Chunk{chunk_index:03d}"
    source_rows = (
        f"{source_namespace}.rows"
        if debug_count is None
        else f"({source_namespace}.rows.take {len(chosen)})"
    )
    text = f"""import BryantVerification.MPFISelectorGeometryCore
import BryantVerification.ConcreteMPFISelector
import BryantVerification.Generated.MPFIRowChunks.Chunk{chunk_index:03d}

/-! Generated canonical selector geometry for source row chunk {chunk_index:03d}.
No external replay-domain bounds, spline coefficients, or centered-AD2 outputs
are embedded here. -/

namespace {namespace}

open BryantVerification.MPFIKernel.ConcreteSelector
open BryantVerification.MPFIKernel.MPFISelectorGeometry

set_option maxRecDepth 100000 in
abbrev geometries : List CanonicalGeometryRowBits := [
  {entries}
]

set_option maxRecDepth 1000000 in
set_option maxHeartbeats 0 in
theorem audit : canonicalGeometryRowsAuditB
    BryantVerification.Generated.MPFIEvaluatorData.knots
    {source_rows} geometries = true := by rfl

set_option maxRecDepth 1000000 in
def certified : CertifiedCanonicalGeometryRows
    BryantVerification.Generated.MPFIEvaluatorData.knots where
  rows := {source_rows}
  geometries := geometries
  audit := audit
  rowCount := {len(chosen)}
  rowCount_eq := by rfl
  caseCount := {case_count}
  caseCount_eq := by rfl

end {namespace}
"""
    return text, len(chosen), case_count


def render_aggregate(chunk_count: int, row_count: int, case_count: int) -> str:
    imports = "\n".join(
        f"import BryantVerification.Generated.MPFISelectorGeometryChunks.Chunk{i:03d}"
        for i in range(chunk_count)
    )
    aliases = "\n".join(
        f"private abbrev c{i:03d} := MPFISelectorGeometryChunks.Chunk{i:03d}.certified"
        for i in range(chunk_count)
    )
    expression = "c000"
    for i in range(1, chunk_count):
        expression = f"({expression}).append c{i:03d}"
    return f"""{imports}

/-! Generated aggregation of all finite selector-geometry chunks. -/

namespace BryantVerification.Generated.MPFISelectorGeometryChunks

open BryantVerification.MPFIKernel.MPFISelectorGeometry

{aliases}

set_option maxRecDepth 100000 in
def certified : CertifiedCanonicalGeometryRows
    BryantVerification.Generated.MPFIEvaluatorData.knots := {expression}

set_option maxRecDepth 100000 in
theorem row_count : certified.rowCount = {row_count} := by rfl

set_option maxRecDepth 100000 in
theorem boundary_case_count : certified.caseCount = {case_count} := by rfl

end BryantVerification.Generated.MPFISelectorGeometryChunks
"""


def write_or_check(path: Path, text: str, check: bool) -> None:
    if check:
        if not path.exists():
            raise SystemExit(f"missing generated file: {path}")
        if path.read_text(encoding="utf-8") != text:
            raise SystemExit(f"stale generated file: {path}")
    else:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8", newline="\n")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--source",
        type=Path,
        default=Path("external/mpfi_box_certificate.csv.gz"),
    )
    parser.add_argument(
        "--atlas",
        type=Path,
        default=Path("external/mpfi_reproducer/results/atlas_data.bin"),
    )
    parser.add_argument(
        "--output-dir",
        type=Path,
        default=Path("BryantVerification/Generated/MPFISelectorGeometryChunks"),
    )
    parser.add_argument(
        "--aggregate-output",
        type=Path,
        default=Path("BryantVerification/Generated/MPFISelectorGeometryChunks.lean"),
    )
    parser.add_argument("--chunk-index", type=int)
    parser.add_argument("--debug-count", type=int)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()

    rows = load_rows(args.source)
    if len(rows) != EXPECTED_ROWS:
        raise SystemExit(f"row count mismatch: {len(rows)} != {EXPECTED_ROWS}")
    atlas = Atlas(args.atlas)
    raw_cases, feasible_cases = preflight_candidate_geometry(atlas, rows)
    chunk_count = math.ceil(len(rows) / ROW_CHUNK_SIZE)
    indices = (
        [args.chunk_index]
        if args.chunk_index is not None
        else list(range(chunk_count))
    )
    if any(index < 0 or index >= chunk_count for index in indices):
        raise SystemExit(f"chunk index must be in 0..{chunk_count - 1}")

    total_rows = 0
    total_cases = 0
    for index in indices:
        text, row_count, case_count = render_chunk(
            atlas, rows, index, args.debug_count
        )
        output_name = (
            f"Chunk{index:03d}.lean"
            if args.debug_count is None
            else f"Chunk{index:03d}Debug.lean"
        )
        write_or_check(args.output_dir / output_name, text, args.check)
        total_rows += row_count
        total_cases += case_count

    if args.chunk_index is None and args.debug_count is None:
        if total_rows != EXPECTED_ROWS or total_cases != EXPECTED_CASES:
            raise SystemExit(
                f"aggregate mismatch: rows={total_rows}, cases={total_cases}"
            )
        aggregate = render_aggregate(chunk_count, total_rows, total_cases)
        write_or_check(args.aggregate_output, aggregate, args.check)

    print(
        f"chunks={len(indices)} rows={total_rows} boundary_cases={total_cases} "
        f"cartesian_cases={raw_cases} filtered_cases={raw_cases - feasible_cases} "
        f"mode={'check' if args.check else 'write'}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
