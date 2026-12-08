#!/usr/bin/env python3
"""Generate kernel-replayed root/leaf coverage traces for the MPFI rows.

The source certificate is read only by this reproducible generator.  Every
emitted leaf contains just the seven input-geometry words; the generated Lean
module proves by `rfl` that this geometry is the position-by-position
projection of the already generated full `RawRow` chunks.

For each seed box we reconstruct the actual binary guillotine tree.  The Lean
kernel then independently checks common split boundaries, exact leaf
rectangles, tree depths, root metadata, and exhaustive use of every leaf.
"""
from __future__ import annotations

import argparse
import csv
import gzip
import math
import re
import struct
from collections import defaultdict
from dataclasses import dataclass
from pathlib import Path


EXPECTED_ROWS = 103_016
EXPECTED_ROOTS = 33_963
SOURCE_CHUNK_SIZE = 512
SEED_RECORD = struct.Struct("<5i4d")
HEX_BINARY64_RE = re.compile(
    r"^-?0x(?:0|1(?:\.[0-9a-f]{1,13})?)p[+-](?:0|[1-9][0-9]*)$"
)


def float_bits(text: str) -> int:
    if HEX_BINARY64_RE.fullmatch(text) is None:
        raise ValueError(f"not a normalized lowercase finite hex literal: {text!r}")
    value = float.fromhex(text)
    if not math.isfinite(value):
        raise ValueError(f"non-finite binary64 literal: {text!r}")
    return struct.unpack("<Q", struct.pack("<d", value))[0]


def double_bits(value: float) -> int:
    return struct.unpack("<Q", struct.pack("<d", value))[0]


def bits_double(bits: int) -> float:
    return struct.unpack("<d", struct.pack("<Q", bits))[0]


@dataclass(frozen=True)
class Cell:
    root_id: int
    chart: int
    depth: int
    n_lo: int
    n_hi: int
    c_lo: int
    c_hi: int

    @property
    def rectangle(self) -> tuple[int, int, int, int, int]:
        return (self.chart, self.n_lo, self.n_hi, self.c_lo, self.c_hi)


@dataclass(frozen=True)
class Trace:
    kind: str
    boundary: int | None = None
    left: "Trace | None" = None
    right: "Trace | None" = None

    @property
    def leaves(self) -> int:
        if self.kind == "leaf":
            return 1
        assert self.left is not None and self.right is not None
        return self.left.leaves + self.right.leaves


@dataclass(frozen=True)
class Group:
    root: Cell
    trace: Trace
    leaves: tuple[Cell, ...]
    start: int
    end: int


def read_rows(path: Path) -> list[Cell]:
    opener = gzip.open if path.suffix == ".gz" else open
    rows: list[Cell] = []
    with opener(path, "rt", encoding="ascii", newline="") as handle:
        reader = csv.DictReader(handle)
        required = {
            "root_id", "chart", "depth", "n_lo", "n_hi",
            "coord_lo", "coord_hi",
        }
        missing = required.difference(reader.fieldnames or ())
        if missing:
            raise ValueError(f"CSV lacks fields: {sorted(missing)}")
        for raw in reader:
            rows.append(Cell(
                int(raw["root_id"]), int(raw["chart"]), int(raw["depth"]),
                float_bits(raw["n_lo"]), float_bits(raw["n_hi"]),
                float_bits(raw["coord_lo"]), float_bits(raw["coord_hi"]),
            ))
    if len(rows) != EXPECTED_ROWS:
        raise ValueError(f"expected {EXPECTED_ROWS} rows, got {len(rows)}")
    return rows


def read_roots(path: Path) -> list[Cell]:
    roots: list[Cell] = []
    with path.open("rb") as handle:
        if handle.read(8) != b"BMBOX001":
            raise ValueError("unexpected seed-box magic")
        count = struct.unpack("<Q", handle.read(8))[0]
        if count != EXPECTED_ROOTS:
            raise ValueError(f"expected {EXPECTED_ROOTS} roots, got {count}")
        for root_id in range(count):
            chart, _ni, _ci, _ci2, depth, nlo, nhi, clo, chi = (
                SEED_RECORD.unpack(handle.read(SEED_RECORD.size))
            )
            roots.append(Cell(
                root_id, chart, depth,
                double_bits(nlo), double_bits(nhi),
                double_bits(clo), double_bits(chi),
            ))
        if handle.read(1):
            raise ValueError("trailing seed-box data")
    return roots


def midpoint_bits(lower: int, upper: int) -> int:
    # This exactly mirrors the C++ expression `.5 * (lower + upper)`.
    return double_bits(0.5 * (bits_double(lower) + bits_double(upper)))


def split_leaves(
    leaves: tuple[Cell, ...], dimension: str, boundary: int,
) -> tuple[tuple[Cell, ...], tuple[Cell, ...]] | None:
    boundary_value = bits_double(boundary)
    if dimension == "n":
        is_left = lambda leaf: bits_double(leaf.n_hi) <= boundary_value
        is_right = lambda leaf: bits_double(leaf.n_lo) >= boundary_value
    else:
        is_left = lambda leaf: bits_double(leaf.c_hi) <= boundary_value
        is_right = lambda leaf: bits_double(leaf.c_lo) >= boundary_value
    tags: list[int] = []
    for leaf in leaves:
        left = is_left(leaf)
        right = is_right(leaf)
        if left == right:  # crossing the boundary, or degenerate on it
            return None
        tags.append(0 if left else 1)
    try:
        cut = tags.index(1)
    except ValueError:
        return None
    if cut == 0 or any(tag == 0 for tag in tags[cut:]):
        return None
    return leaves[:cut], leaves[cut:]


def build_trace(root: Cell, leaves: tuple[Cell, ...]) -> Trace:
    if len(leaves) == 1 and leaves[0].rectangle == root.rectangle:
        if leaves[0].depth != root.depth:
            raise ValueError(f"root {root.root_id}: leaf depth mismatch")
        return Trace("leaf")
    # The production C++ always splits at its host-binary64 midpoint.  Try
    # both dimensions; exactly one succeeds at every internal node.
    attempts = (
        ("c", midpoint_bits(root.c_lo, root.c_hi)),
        ("n", midpoint_bits(root.n_lo, root.n_hi)),
    )
    successes: list[Trace] = []
    for dimension, boundary in attempts:
        parts = split_leaves(leaves, dimension, boundary)
        if parts is None:
            continue
        left_leaves, right_leaves = parts
        if dimension == "n":
            left_root = Cell(
                root.root_id, root.chart, root.depth + 1,
                root.n_lo, boundary, root.c_lo, root.c_hi,
            )
            right_root = Cell(
                root.root_id, root.chart, root.depth + 1,
                boundary, root.n_hi, root.c_lo, root.c_hi,
            )
        else:
            left_root = Cell(
                root.root_id, root.chart, root.depth + 1,
                root.n_lo, root.n_hi, root.c_lo, boundary,
            )
            right_root = Cell(
                root.root_id, root.chart, root.depth + 1,
                root.n_lo, root.n_hi, boundary, root.c_hi,
            )
        try:
            left_trace = build_trace(left_root, left_leaves)
            right_trace = build_trace(right_root, right_leaves)
        except ValueError:
            continue
        successes.append(Trace(
            "splitN" if dimension == "n" else "splitCoordinate",
            boundary, left_trace, right_trace,
        ))
    if len(successes) != 1:
        raise ValueError(
            f"root {root.root_id} depth {root.depth}: "
            f"expected one split reconstruction, got {len(successes)} "
            f"for {len(leaves)} leaves"
        )
    return successes[0]


def groups_from_sources(rows: list[Cell], roots: list[Cell]) -> list[Group]:
    grouped: dict[int, list[tuple[int, Cell]]] = defaultdict(list)
    for index, row in enumerate(rows):
        grouped[row.root_id].append((index, row))
    groups: list[Group] = []
    cursor = 0
    for root in roots:
        indexed = grouped.get(root.root_id, [])
        if not indexed:
            raise ValueError(f"root {root.root_id} has no leaves")
        indices = [item[0] for item in indexed]
        if indices != list(range(cursor, cursor + len(indices))):
            raise ValueError(f"root {root.root_id}: leaves are not contiguous")
        leaves = tuple(item[1] for item in indexed)
        if any(leaf.chart != root.chart for leaf in leaves):
            raise ValueError(f"root {root.root_id}: chart mismatch")
        trace = build_trace(root, leaves)
        groups.append(Group(root, trace, leaves, cursor, cursor + len(leaves)))
        cursor += len(leaves)
    if cursor != len(rows):
        raise ValueError("some certificate rows have no seed root")
    return groups


def render_cell(cell: Cell) -> str:
    return (
        f"⟨{cell.root_id}, {cell.chart}, {cell.depth}, {cell.n_lo}, "
        f"{cell.n_hi}, {cell.c_lo}, {cell.c_hi}⟩"
    )


def render_trace(trace: Trace) -> str:
    if trace.kind == "leaf":
        return ".leaf"
    assert trace.boundary is not None
    assert trace.left is not None and trace.right is not None
    return (
        f"(.{trace.kind} {trace.boundary} "
        f"{render_trace(trace.left)} {render_trace(trace.right)})"
    )


def source_module(index: int) -> str:
    return f"BryantVerification.Generated.MPFIRowChunks.Chunk{index:03d}"


def source_alias(index: int) -> str:
    return (
        "BryantVerification.Generated.MPFIRowChunks."
        f"Chunk{index:03d}.rows"
    )


def source_piece_named(
    start: int, end: int, name_for_index,
) -> tuple[list[int], str]:
    if not (0 <= start < end <= EXPECTED_ROWS):
        raise ValueError("invalid source slice")
    first = start // SOURCE_CHUNK_SIZE
    last = (end - 1) // SOURCE_CHUNK_SIZE
    modules = list(range(first, last + 1))
    pieces: list[str] = []
    for index in modules:
        chunk_start = index * SOURCE_CHUNK_SIZE
        chunk_end = min(EXPECTED_ROWS, chunk_start + SOURCE_CHUNK_SIZE)
        local_start = max(start, chunk_start) - chunk_start
        local_end = min(end, chunk_end) - chunk_start
        name = name_for_index(index)
        if local_start == 0 and local_end == chunk_end - chunk_start:
            pieces.append(name)
        elif local_start == 0:
            pieces.append(f"{name}.take {local_end}")
        elif local_end == chunk_end - chunk_start:
            pieces.append(f"{name}.drop {local_start}")
        else:
            pieces.append(
                f"({name}.drop {local_start}).take {local_end - local_start}"
            )
    expression = pieces[0]
    for piece in pieces[1:]:
        expression = f"{expression} ++ {piece}"
    return modules, expression


def source_piece(start: int, end: int) -> tuple[list[int], str]:
    return source_piece_named(start, end, source_alias)


def render_group(group: Group) -> str:
    leaves = ",\n      ".join(render_cell(leaf) for leaf in group.leaves)
    return (
        "  ⟨" + render_cell(group.root) + ",\n    "
        + render_trace(group.trace) + ",\n    [\n      " + leaves + "\n    ]⟩"
    )


def coverage_chunk(index: int, groups: list[Group]) -> str:
    start, end = groups[0].start, groups[-1].end
    modules, source = source_piece(start, end)
    imports = "\n".join(
        f"import {source_module(module)}" for module in modules
    )
    entries = ",\n".join(render_group(group) for group in groups)
    name = f"Chunk{index:03d}"
    return f"""import BryantVerification.MPFIRowCoverageCore
{imports}

/-! Generated by `scripts/generate_lean_mpfi_coverage.py`. -/

namespace BryantVerification.Generated.MPFICoverageChunks.{name}

open BryantVerification.MPFIKernel.MPFIRowCoverage
open BryantVerification.MPFIKernel.MPFIRowFormat

set_option maxRecDepth 100000 in
abbrev groups : List RootGroup := [
{entries}
]

set_option maxRecDepth 100000 in
abbrev sourceRows : List RawRow := {source}

set_option maxRecDepth 100000 in
theorem sourceProjection :
    groups.flatMap RootGroup.leaves =
      sourceRows.map RawRow.coverageCell := by rfl

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem audit : coverageAuditB groups = true := by rfl

set_option maxRecDepth 100000 in
def certified : CertifiedCoverage :=
  CertifiedCoverage.ofBoolAudit groups sourceRows sourceProjection audit

end BryantVerification.Generated.MPFICoverageChunks.{name}
"""


def left_append(terms: list[str]) -> str:
    if not terms:
        return "[]"
    expression = terms[0]
    for term in terms[1:]:
        expression = f"({expression} ++ {term})"
    return expression


def raw_prefix_expression(end: int, name_for_index) -> str:
    if not (0 < end <= EXPECTED_ROWS):
        raise ValueError("invalid raw prefix")
    terms: list[str] = []
    row_chunk_count = (EXPECTED_ROWS + SOURCE_CHUNK_SIZE - 1) // SOURCE_CHUNK_SIZE
    for index in range(row_chunk_count):
        chunk_start = index * SOURCE_CHUNK_SIZE
        chunk_end = min(EXPECTED_ROWS, chunk_start + SOURCE_CHUNK_SIZE)
        if end >= chunk_end:
            terms.append(name_for_index(index))
        elif end > chunk_start:
            terms.append(f"{name_for_index(index)}.take {end - chunk_start}")
            break
        else:
            break
    return left_append(terms)


def aggregate_module(chunks: list[list[Group]]) -> str:
    chunk_count = len(chunks)
    intervals = [(chunk[0].start, chunk[-1].end) for chunk in chunks]
    if intervals[0][0] != 0 or intervals[-1][1] != EXPECTED_ROWS:
        raise ValueError("coverage chunks do not span every source row")
    if any(left[1] != right[0] for left, right in zip(intervals, intervals[1:])):
        raise ValueError("coverage chunks are not consecutive")
    imports = "import BryantVerification.ConcreteMPFIRows\n" + "\n".join(
        f"import BryantVerification.Generated.MPFICoverageChunks.Chunk{i:03d}"
        for i in range(chunk_count)
    )
    group_terms = [
        f"MPFICoverageChunks.Chunk{i:03d}.groups"
        for i in range(chunk_count)
    ]
    groups_expression = group_terms[-1]
    for term in reversed(group_terms[:-1]):
        groups_expression = f"{term} ++ ({groups_expression})"
    group_membership_theorems: list[str] = []
    for index in range(chunk_count):
        proof = "h"
        if index < chunk_count - 1:
            proof = f"List.mem_append_left _ ({proof})"
        for previous in reversed(range(index)):
            proof = f"List.mem_append_right {group_terms[previous]} ({proof})"
        group_membership_theorems.append(f"""theorem mem_groups_of_mem_chunk{index:03d}
    {{group : RootGroup}}
    (h : group ∈ MPFICoverageChunks.Chunk{index:03d}.groups) :
    group ∈ groups := by
  rw [groups]
  exact {proof}""")
    rendered_group_membership = "\n\n".join(group_membership_theorems)
    row_chunk_count = (EXPECTED_ROWS + SOURCE_CHUNK_SIZE - 1) // SOURCE_CHUNK_SIZE
    row_expression = raw_prefix_expression(EXPECTED_ROWS, source_alias)
    wrapped_row_expression = raw_prefix_expression(
        EXPECTED_ROWS, lambda index: f"r{index:03d}",
    )
    raw_wrappers = "\n".join(
        f"private def r{i:03d} : List RawRow := {source_alias(i)}\n"
        f"private theorem r{i:03d}_eq : r{i:03d} = {source_alias(i)} := by rfl"
        for i in range(row_chunk_count)
    )
    raw_certified_projections = "\n".join(
        f"private theorem rawChunk{i:03d}_rows :\n"
        f"    BryantVerification.Generated.MPFIRowChunks.Chunk{i:03d}.certified.rows = "
        f"r{i:03d} := by rfl"
        for i in range(row_chunk_count)
    )
    source_wrappers: list[str] = []
    source_wrapper_equalities: list[str] = []
    chunk_projections: list[str] = []
    chunk_validities: list[str] = []
    for index, (start, end) in enumerate(intervals):
        _, wrapped_piece = source_piece_named(
            start, end, lambda raw_index: f"r{raw_index:03d}",
        )
        source_wrappers.append(
            f"private def s{index:03d} : List RawRow := "
            f"MPFICoverageChunks.Chunk{index:03d}.sourceRows"
        )
        source_wrapper_equalities.append(
            f"private theorem s{index:03d}_eq :\n"
            f"    s{index:03d} = {wrapped_piece} := by rfl"
        )
        chunk_projections.append(
            f"private theorem chunk{index:03d}_projection :\n"
            f"    MPFICoverageChunks.Chunk{index:03d}.groups.flatMap "
            f"RootGroup.leaves =\n      s{index:03d}.map "
            f"RawRow.coverageCell := by\n"
            f"  rw [s{index:03d}]\n"
            f"  exact MPFICoverageChunks.Chunk{index:03d}.sourceProjection"
        )
        chunk_validities.append(
            f"private theorem chunk{index:03d}_valid :\n"
            f"    MPFICoverageChunks.Chunk{index:03d}.groups.Forall "
            f"RootGroup.Valid := by\n"
            f"  exact MPFICoverageChunks.Chunk{index:03d}.certified.valid"
        )

    prefixes: list[str] = []
    prefix_names: list[str] = []
    for index, (start, end) in enumerate(intervals):
        prefix = f"p{index:03d}"
        prefix_names.append(prefix)
        expected = raw_prefix_expression(end, lambda raw_index: f"r{raw_index:03d}")
        if index == 0:
            prefixes.append(f"""private def {prefix} : List RawRow := s000
private theorem {prefix}_eq : {prefix} = {expected} := by
  rw [{prefix}, s000_eq]""")
            continue
        previous = prefix_names[index - 1]
        first = start // SOURCE_CHUNK_SIZE
        last = (end - 1) // SOURCE_CHUNK_SIZE
        start_offset = start - first * SOURCE_CHUNK_SIZE
        count = end - start
        if last == first:
            if start_offset == 0:
                closing = "rfl"
            elif first == 0:
                closing = (
                    f"exact take_append_take_drop r{first:03d} "
                    f"{start_offset} {count}"
                )
            else:
                before = raw_prefix_expression(
                    first * SOURCE_CHUNK_SIZE,
                    lambda raw_index: f"r{raw_index:03d}",
                )
                closing = (
                    f"exact append_take_append_take_drop ({before}) "
                    f"r{first:03d} {start_offset} {count}"
                )
        elif last == first + 1:
            next_start = last * SOURCE_CHUNK_SIZE
            next_end = min(EXPECTED_ROWS, next_start + SOURCE_CHUNK_SIZE)
            next_used = end - next_start
            tail = (
                f"r{last:03d}" if end == next_end
                else f"r{last:03d}.take {next_used}"
            )
            if start_offset == 0:
                closing = "simpa only [List.append_assoc]"
            elif first == 0:
                closing = (
                    f"exact take_append_drop_append r{first:03d} "
                    f"({tail}) {start_offset}"
                )
            else:
                before = raw_prefix_expression(
                    first * SOURCE_CHUNK_SIZE,
                    lambda raw_index: f"r{raw_index:03d}",
                )
                closing = (
                    f"exact append_take_append_drop_append ({before}) "
                    f"r{first:03d} ({tail}) {start_offset}"
                )
        else:
            raise ValueError(
                f"coverage chunk {index} crosses more than one raw boundary"
            )
        prefixes.append(f"""private def {prefix} : List RawRow :=
  {previous} ++ s{index:03d}
private theorem {prefix}_eq : {prefix} = {expected} := by
  rw [{prefix}, {previous}_eq, s{index:03d}_eq]
  {closing}""")
    rendered_prefixes = "\n\n".join(prefixes)
    prefix_def_names = ", ".join(prefix_names)
    raw_chunk_projection_names = ", ".join(
        f"rawChunk{i:03d}_rows" for i in range(row_chunk_count)
    )
    coverage_source_terms = [f"s{i:03d}" for i in range(chunk_count)]
    coverage_sources_expression = coverage_source_terms[-1]
    for term in reversed(coverage_source_terms[:-1]):
        coverage_sources_expression = f"{term} ++ ({coverage_sources_expression})"
    chunk_projection_names = ", ".join(
        f"chunk{i:03d}_projection" for i in range(chunk_count)
    )
    valid_expression = f"chunk{chunk_count - 1:03d}_valid"
    for index in reversed(range(chunk_count - 1)):
        valid_expression = (
            "List.forall_append.mpr ⟨"
            f"chunk{index:03d}_valid, {valid_expression}⟩"
        )
    return f"""{imports}

/-! Generated aggregation of kernel-replayed MPFI coverage chunks. -/

namespace BryantVerification.Generated.MPFICoverageChunks

open BryantVerification.MPFIKernel.MPFIRowCoverage
open BryantVerification.MPFIKernel.MPFIRowFormat

{raw_wrappers}

{raw_certified_projections}

{chr(10).join(source_wrappers)}

{chr(10).join(source_wrapper_equalities)}

{chr(10).join(chunk_projections)}

{chr(10).join(chunk_validities)}

def groups : List RootGroup := {groups_expression}

private def coverageSources : List RawRow := {coverage_sources_expression}

{rendered_prefixes}

private theorem coverageSources_prefix :
    coverageSources = {prefix_names[-1]} := by
  simp (config := {{ maxSteps := 1000000 }}) only
    [coverageSources, {prefix_def_names}, List.append_assoc]

private theorem wrappedRows_eq_concrete :
    {wrapped_row_expression} =
      BryantVerification.MPFIKernel.ConcreteRows.rows := by
  simp (config := {{ maxSteps := 1000000 }}) only
    [BryantVerification.MPFIKernel.ConcreteRows.rows,
    BryantVerification.MPFIKernel.ConcreteRows.certifiedRows,
    BryantVerification.Generated.MPFIRowChunks.certified,
    CertifiedRows.append, {raw_chunk_projection_names}]

private theorem coverageSources_eq_concrete :
    coverageSources = BryantVerification.MPFIKernel.ConcreteRows.rows := by
  calc
    coverageSources = {prefix_names[-1]} := coverageSources_prefix
    _ = {wrapped_row_expression} := {prefix_names[-1]}_eq
    _ = BryantVerification.MPFIKernel.ConcreteRows.rows :=
      wrappedRows_eq_concrete

private theorem groups_projection :
    groups.flatMap RootGroup.leaves =
      coverageSources.map RawRow.coverageCell := by
  simp (config := {{ maxSteps := 1000000 }}) only
    [groups, coverageSources, List.flatMap_append, List.map_append,
    {chunk_projection_names}]

private theorem groups_valid : groups.Forall RootGroup.Valid := by
  rw [groups]
  exact {valid_expression}

/-- Full generated coverage certificate.  Its source rows are definitionally
the already-audited `ConcreteRows.rows`; no second 103,016-row list is kept. -/
def certified : CertifiedCoverage where
  groups := groups
  sourceRows := BryantVerification.MPFIKernel.ConcreteRows.rows
  sourceProjection := by
    calc
      groups.flatMap RootGroup.leaves =
          coverageSources.map RawRow.coverageCell := groups_projection
      _ = BryantVerification.MPFIKernel.ConcreteRows.rows.map
          RawRow.coverageCell := congrArg (List.map RawRow.coverageCell)
            coverageSources_eq_concrete
  valid := groups_valid

theorem certified_groups : certified.groups = groups := by rfl

theorem certified_sourceRows :
    certified.sourceRows =
      BryantVerification.MPFIKernel.ConcreteRows.rows := by rfl

{rendered_group_membership}

end BryantVerification.Generated.MPFICoverageChunks
"""


def aggregate_module_light(chunks: list[list[Group]]) -> str:
    """Assemble coverage without normalising the complete RawRow literal.

    Exact position is already checked by every chunk's `sourceProjection`.
    Globally we need only the much cheaper fact that each slice is a sublist
    of `ConcreteRows.rows`; `MPFIRowMembership` supplies structural lifts
    through the existing certified-row append spine.
    """
    chunk_count = len(chunks)
    intervals = [(chunk[0].start, chunk[-1].end) for chunk in chunks]
    if intervals[0][0] != 0 or intervals[-1][1] != EXPECTED_ROWS:
        raise ValueError("coverage chunks do not span every source row")
    if any(left[1] != right[0] for left, right in zip(intervals, intervals[1:])):
        raise ValueError("coverage chunks are not consecutive")

    imports = "import BryantVerification.MPFIRowMembership\n" + "\n".join(
        f"import BryantVerification.Generated.MPFICoverageChunks.Chunk{i:03d}"
        for i in range(chunk_count)
    )
    group_terms = [
        f"MPFICoverageChunks.Chunk{i:03d}.groups" for i in range(chunk_count)
    ]
    groups_expression = group_terms[-1]
    for term in reversed(group_terms[:-1]):
        groups_expression = f"{term} ++ ({groups_expression})"
    source_terms = [
        f"MPFICoverageChunks.Chunk{i:03d}.sourceRows"
        for i in range(chunk_count)
    ]
    sources_expression = source_terms[-1]
    for term in reversed(source_terms[:-1]):
        sources_expression = f"{term} ++ ({sources_expression})"

    membership_theorems: list[str] = []
    for index in range(chunk_count):
        proof = "h"
        if index < chunk_count - 1:
            proof = f"List.mem_append_left _ ({proof})"
        for previous in reversed(range(index)):
            proof = f"List.mem_append_right {group_terms[previous]} ({proof})"
        membership_theorems.append(f"""theorem mem_groups_of_mem_chunk{index:03d}
    {{group : RootGroup}}
    (h : group ∈ MPFICoverageChunks.Chunk{index:03d}.groups) :
    group ∈ groups := by
  rw [groups]
  exact {proof}""")

    def descriptors(start: int, end: int):
        result = []
        first = start // SOURCE_CHUNK_SIZE
        last = (end - 1) // SOURCE_CHUNK_SIZE
        for raw_index in range(first, last + 1):
            chunk_start = raw_index * SOURCE_CHUNK_SIZE
            chunk_end = min(EXPECTED_ROWS, chunk_start + SOURCE_CHUNK_SIZE)
            local_start = max(start, chunk_start) - chunk_start
            local_end = min(end, chunk_end) - chunk_start
            length = chunk_end - chunk_start
            if local_start == 0 and local_end == length:
                kind = "full"
            elif local_start == 0:
                kind = "take"
            elif local_end == length:
                kind = "drop"
            else:
                kind = "drop_take"
            result.append((raw_index, kind))
        return result

    def lift(raw_index: int, kind: str, hypothesis: str) -> str:
        if kind == "full":
            source_h = hypothesis
        elif kind == "take":
            source_h = f"List.mem_of_mem_take {hypothesis}"
        elif kind == "drop":
            source_h = f"List.mem_of_mem_drop {hypothesis}"
        elif kind == "drop_take":
            source_h = (
                "List.mem_of_mem_drop "
                f"(List.mem_of_mem_take {hypothesis})"
            )
        else:
            raise AssertionError(kind)
        return (
            f"MPFIRowMembership.mem_concrete_of_mem_chunk{raw_index:03d} "
            f"row ({source_h})"
        )

    source_subset_theorems: list[str] = []
    for index, (start, end) in enumerate(intervals):
        parts = descriptors(start, end)
        if len(parts) > 2:
            raise ValueError(f"coverage chunk {index} crosses too many row chunks")
        lines = [
            f"private theorem chunk{index:03d}_sourceSubset :",
            f"    MPFICoverageChunks.Chunk{index:03d}.sourceRows.Forall "
            "(fun row => row ∈ ConcreteRows.rows) := by",
            "  rw [List.forall_iff_forall_mem]",
            "  intro row h",
            f"  rw [MPFICoverageChunks.Chunk{index:03d}.sourceRows] at h",
        ]
        if len(parts) == 1:
            lines.append(f"  exact {lift(parts[0][0], parts[0][1], 'h')}")
        else:
            lines.extend([
                "  rcases List.mem_append.mp h with h | h",
                f"  · exact {lift(parts[0][0], parts[0][1], 'h')}",
                f"  · exact {lift(parts[1][0], parts[1][1], 'h')}",
            ])
        source_subset_theorems.append("\n".join(lines))

    projection_names = ", ".join(
        f"MPFICoverageChunks.Chunk{i:03d}.sourceProjection"
        for i in range(chunk_count)
    )
    valid_expression = (
        f"MPFICoverageChunks.Chunk{chunk_count - 1:03d}.certified.valid"
    )
    subset_expression = f"chunk{chunk_count - 1:03d}_sourceSubset"
    for index in reversed(range(chunk_count - 1)):
        valid_expression = (
            "List.forall_append.mpr ⟨"
            f"MPFICoverageChunks.Chunk{index:03d}.certified.valid, "
            f"{valid_expression}⟩"
        )
        subset_expression = (
            "List.forall_append.mpr ⟨"
            f"chunk{index:03d}_sourceSubset, {subset_expression}⟩"
        )

    return f"""{imports}

/-! Generated lightweight aggregation of kernel-replayed MPFI coverage. -/

namespace BryantVerification.Generated.MPFICoverageChunks

open BryantVerification.MPFIKernel.MPFIRowCoverage
open BryantVerification.MPFIKernel.MPFIRowFormat
open BryantVerification.MPFIKernel

set_option maxRecDepth 100000

noncomputable def groups : List RootGroup := {groups_expression}

noncomputable def sourceRows : List RawRow := {sources_expression}

{chr(10).join(source_subset_theorems)}

private theorem groups_projection :
    groups.flatMap RootGroup.leaves =
      sourceRows.map RawRow.coverageCell := by
  simp (config := {{ maxSteps := 1000000 }}) only
    [groups, sourceRows, List.flatMap_append, List.map_append,
    {projection_names}]

private theorem groups_valid : groups.Forall RootGroup.Valid := by
  rw [groups]
  exact {valid_expression}

theorem sourceRows_subset_concrete :
    sourceRows.Forall (fun row => row ∈ ConcreteRows.rows) := by
  rw [sourceRows]
  exact {subset_expression}

noncomputable def certified : CertifiedCoverage where
  groups := groups
  sourceRows := sourceRows
  sourceProjection := groups_projection
  valid := groups_valid

theorem certified_groups : certified.groups = groups := by rfl

theorem certified_sourceRows : certified.sourceRows = sourceRows := by rfl

theorem certified_sourceRows_subset_concrete :
    certified.sourceRows.Forall (fun row => row ∈ ConcreteRows.rows) := by
  rw [certified_sourceRows]
  exact sourceRows_subset_concrete

{chr(10).join(membership_theorems)}

end BryantVerification.Generated.MPFICoverageChunks
"""


def partition_groups(groups: list[Group], target_rows: int) -> list[list[Group]]:
    chunks: list[list[Group]] = []
    current: list[Group] = []
    count = 0
    for group in groups:
        size = len(group.leaves)
        if current and count + size > target_rows:
            chunks.append(current)
            current = []
            count = 0
        current.append(group)
        count += size
    if current:
        chunks.append(current)
    return chunks


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path)
    parser.add_argument("--seed", type=Path, required=True)
    parser.add_argument("--target", type=Path, required=True)
    parser.add_argument("--aggregate", type=Path, required=True)
    parser.add_argument("--target-rows", type=int, default=512)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    if args.target_rows <= 0:
        raise ValueError("target row count must be positive")

    rows = read_rows(args.source)
    roots = read_roots(args.seed)
    groups = groups_from_sources(rows, roots)
    chunks = partition_groups(groups, args.target_rows)
    expected: dict[Path, str] = {
        args.target / f"Chunk{index:03d}.lean": coverage_chunk(index, chunk)
        for index, chunk in enumerate(chunks)
    }
    expected[args.aggregate] = aggregate_module_light(chunks)

    if args.check:
        expected_chunks = {
            path.resolve() for path in expected if path.parent == args.target
        }
        actual_chunks = {
            path.resolve() for path in args.target.glob("Chunk*.lean")
        }
        extras = sorted(actual_chunks - expected_chunks)
        if extras:
            raise SystemExit("stale coverage chunks: " + ", ".join(map(str, extras)))
        for path, content in expected.items():
            if not path.exists() or path.read_text(encoding="utf-8") != content:
                raise SystemExit(f"stale generated file: {path}")
        print(
            f"PASS: {len(rows)} leaves, {len(groups)} roots, "
            f"{len(chunks)} coverage chunks"
        )
        return 0

    args.target.mkdir(parents=True, exist_ok=True)
    args.aggregate.parent.mkdir(parents=True, exist_ok=True)
    for path, content in expected.items():
        if not path.exists() or path.read_text(encoding="utf-8") != content:
            path.write_text(content, encoding="utf-8", newline="\n")
    print(
        f"wrote {len(chunks)} chunks for {len(groups)} roots / "
        f"{len(rows)} leaves"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
