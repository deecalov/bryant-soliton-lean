#!/usr/bin/env python3
"""Generate exact covers of the three intended frozen-atlas charts.

The chart-2 seed grid contains locally refined replacements, so source root
order is not geometric order.  This generator groups roots by their retained
native-cell metadata, reconstructs each local guillotine partition, and emits
explicit kernel-checked references to the already certified root groups.
"""
from __future__ import annotations

import argparse
import struct
from collections import defaultdict
from dataclasses import dataclass
from pathlib import Path

import generate_lean_mpfi_coverage as coverage


@dataclass(frozen=True)
class Seed:
    cell: coverage.Cell
    n_index: int
    coordinate_index: int
    coordinate_index_2: int


@dataclass(frozen=True)
class RectTree:
    chart: int
    n_lo: int
    n_hi: int
    c_lo: int
    c_hi: int
    trace: coverage.Trace
    root_ids: tuple[int, ...]


@dataclass(frozen=True)
class DomainChunk:
    index: int
    chart: int
    tree: RectTree


def read_seeds(path: Path) -> list[Seed]:
    result: list[Seed] = []
    with path.open("rb") as handle:
        if handle.read(8) != b"BMBOX001":
            raise ValueError("unexpected seed-box magic")
        count = struct.unpack("<Q", handle.read(8))[0]
        if count != coverage.EXPECTED_ROOTS:
            raise ValueError(f"expected {coverage.EXPECTED_ROOTS} roots, got {count}")
        for root_id in range(count):
            chart, ni, ci, ci2, depth, nlo, nhi, clo, chi = (
                coverage.SEED_RECORD.unpack(handle.read(coverage.SEED_RECORD.size))
            )
            cell = coverage.Cell(
                root_id, chart, depth,
                coverage.double_bits(nlo), coverage.double_bits(nhi),
                coverage.double_bits(clo), coverage.double_bits(chi),
            )
            result.append(Seed(cell, ni, ci, ci2))
        if handle.read(1):
            raise ValueError("trailing seed-box data")
    return result


def leaf_tree(seed: Seed) -> RectTree:
    cell = seed.cell
    return RectTree(
        cell.chart, cell.n_lo, cell.n_hi, cell.c_lo, cell.c_hi,
        coverage.Trace("leaf"), (cell.root_id,),
    )


def combine_adjacent(items: list[RectTree], dimension: str) -> RectTree:
    if not items:
        raise ValueError("cannot combine an empty partition")
    if len(items) == 1:
        return items[0]
    cut = len(items) // 2
    left = combine_adjacent(items[:cut], dimension)
    right = combine_adjacent(items[cut:], dimension)
    if left.chart != right.chart:
        raise ValueError("chart mismatch")
    if dimension == "n":
        if not (left.n_hi == right.n_lo and
                left.c_lo == right.c_lo and left.c_hi == right.c_hi):
            raise ValueError("non-adjacent n partitions")
        return RectTree(
            left.chart, left.n_lo, right.n_hi, left.c_lo, left.c_hi,
            coverage.Trace("splitN", left.n_hi, left.trace, right.trace),
            left.root_ids + right.root_ids,
        )
    if not (left.c_hi == right.c_lo and
            left.n_lo == right.n_lo and left.n_hi == right.n_hi):
        raise ValueError("non-adjacent coordinate partitions")
    return RectTree(
        left.chart, left.n_lo, left.n_hi, left.c_lo, right.c_hi,
        coverage.Trace(
            "splitCoordinate", left.c_hi, left.trace, right.trace,
        ),
        left.root_ids + right.root_ids,
    )


def infer_partition(seeds: list[Seed]) -> RectTree:
    """Reorder and reconstruct one adaptively refined native cell."""
    if not seeds:
        raise ValueError("empty native cell")
    if len(seeds) == 1:
        return leaf_tree(seeds[0])
    chart = seeds[0].cell.chart
    n_lo = min(seed.cell.n_lo for seed in seeds)
    n_hi = max(seed.cell.n_hi for seed in seeds)
    c_lo = min(seed.cell.c_lo for seed in seeds)
    c_hi = max(seed.cell.c_hi for seed in seeds)

    candidates: list[tuple[int, str, int, list[Seed], list[Seed]]] = []
    for dimension in ("n", "c"):
        boundaries = sorted({
            value
            for seed in seeds
            for value in ((seed.cell.n_lo, seed.cell.n_hi)
                          if dimension == "n"
                          else (seed.cell.c_lo, seed.cell.c_hi))
        }, key=coverage.bits_double)
        for boundary in boundaries[1:-1]:
            value = coverage.bits_double(boundary)
            if dimension == "n":
                left = [s for s in seeds if coverage.bits_double(s.cell.n_hi) <= value]
                right = [s for s in seeds if coverage.bits_double(s.cell.n_lo) >= value]
            else:
                left = [s for s in seeds if coverage.bits_double(s.cell.c_hi) <= value]
                right = [s for s in seeds if coverage.bits_double(s.cell.c_lo) >= value]
            if left and right and len(left) + len(right) == len(seeds):
                candidates.append((abs(len(left) - len(right)), dimension,
                                   boundary, left, right))
    for _balance, dimension, boundary, left, right in sorted(candidates):
        try:
            left_tree = infer_partition(left)
            right_tree = infer_partition(right)
        except ValueError:
            continue
        if dimension == "n":
            if not (left_tree.n_lo == n_lo and left_tree.n_hi == boundary and
                    right_tree.n_lo == boundary and right_tree.n_hi == n_hi and
                    left_tree.c_lo == c_lo and left_tree.c_hi == c_hi and
                    right_tree.c_lo == c_lo and right_tree.c_hi == c_hi):
                continue
            trace = coverage.Trace(
                "splitN", boundary, left_tree.trace, right_tree.trace,
            )
        else:
            if not (left_tree.c_lo == c_lo and left_tree.c_hi == boundary and
                    right_tree.c_lo == boundary and right_tree.c_hi == c_hi and
                    left_tree.n_lo == n_lo and left_tree.n_hi == n_hi and
                    right_tree.n_lo == n_lo and right_tree.n_hi == n_hi):
                continue
            trace = coverage.Trace(
                "splitCoordinate", boundary,
                left_tree.trace, right_tree.trace,
            )
        return RectTree(
            chart, n_lo, n_hi, c_lo, c_hi, trace,
            left_tree.root_ids + right_tree.root_ids,
        )
    raise ValueError(
        f"not a guillotine partition: chart={chart}, roots={len(seeds)}"
    )


def build_charts(seeds: list[Seed], strips_per_chunk: int) -> list[DomainChunk]:
    by_native: dict[tuple[int, int, int, int], list[Seed]] = defaultdict(list)
    for seed in seeds:
        by_native[(seed.cell.chart, seed.n_index,
                   seed.coordinate_index, seed.coordinate_index_2)].append(seed)

    specifications = (
        (0, range(0, 25), -1),
        (1, range(24, 33), None),
        (2, range(1, 34), -1),
    )
    chunks: list[DomainChunk] = []
    next_index = 0
    for chart, coordinate_indices, fixed_ci2 in specifications:
        strip_trees: list[RectTree] = []
        for ni in range(408):
            cell_trees: list[RectTree] = []
            if chart != 1:
                for ci in coordinate_indices:
                    native = by_native.get((chart, ni, ci, fixed_ci2), [])
                    if not native:
                        raise ValueError(
                            f"missing native cell chart={chart}, n={ni}, c={ci}"
                        )
                    cell_trees.append(infer_partition(native))
            else:
                # Blend cells are indexed by an overlapping pair (ci, ci2),
                # and exactly 25 cells occur for each n strip.
                native_keys = sorted(
                    key for key in by_native
                    if key[0] == chart and key[1] == ni
                )
                if len(native_keys) != 25:
                    raise ValueError(f"expected 25 blend cells at n={ni}")
                cell_trees = [infer_partition(by_native[key]) for key in native_keys]
                cell_trees.sort(key=lambda tree: coverage.bits_double(tree.c_lo))
            strip_trees.append(combine_adjacent(cell_trees, "c"))

        for first in range(0, 408, strips_per_chunk):
            last = min(408, first + strips_per_chunk)
            tree = combine_adjacent(strip_trees[first:last], "n")
            chunks.append(DomainChunk(next_index, chart, tree))
            next_index += 1
    return chunks


def root_locations(
    coverage_chunks: list[list[coverage.Group]],
) -> dict[int, tuple[int, int, int]]:
    result: dict[int, tuple[int, int, int]] = {}
    for chunk_index, chunk in enumerate(coverage_chunks):
        for local_index, group in enumerate(chunk):
            result[group.root.root_id] = (chunk_index, local_index, len(chunk))
    if len(result) != coverage.EXPECTED_ROOTS:
        raise ValueError("coverage root lookup is incomplete")
    return result


def group_ref(location: tuple[int, int, int]) -> str:
    chunk, local, _length = location
    return (
        "BryantVerification.Generated.MPFICoverageChunks."
        f"Chunk{chunk:03d}.groups[{local}]'(by decide)"
    )


def membership_proof(location: tuple[int, int, int]) -> str:
    chunk, _local, _length = location
    return (
        "BryantVerification.Generated.MPFICoverageChunks."
        f"mem_groups_of_mem_chunk{chunk:03d} "
        "(List.getElem_mem (by decide))"
    )


def forall_term(proofs: list[str]) -> str:
    # Lean 4.34 implements `List.Forall` as a recursive definition, without
    # `.nil`/`.cons` constructors.  Use small kernel-proved wrappers so the
    # generated term stays explicit and type-directed at every list suffix.
    result = "listForallNil"
    for proof in reversed(proofs):
        result = f"listForallCons ({proof}) ({result})"
    return result


def render_rectangle(tree: RectTree) -> str:
    return (
        f"⟨{tree.chart}, {tree.n_lo}, {tree.n_hi}, "
        f"{tree.c_lo}, {tree.c_hi}⟩"
    )


def chunk_module(
    chunk: DomainChunk, locations: dict[int, tuple[int, int, int]],
) -> str:
    refs = [group_ref(locations[root_id]) for root_id in chunk.tree.root_ids]
    proofs = [membership_proof(locations[root_id]) for root_id in chunk.tree.root_ids]
    name = f"Chunk{chunk.index:03d}"
    return f"""import BryantVerification.Generated.MPFICoverageChunks

/-! Generated by `scripts/generate_lean_mpfi_domain_coverage.py`. -/

namespace BryantVerification.Generated.MPFIDomainCoverageChunks.{name}

open BryantVerification.MPFIKernel.MPFIRowCoverage

set_option maxRecDepth 100000 in
abbrev groups : List RootGroup := [{", ".join(refs)}]

abbrev outer : RawRectangle := {render_rectangle(chunk.tree)}

set_option maxRecDepth 100000 in
abbrev trace : SplitTrace := {coverage.render_trace(chunk.tree.trace)}

noncomputable def data : DomainChunk := ⟨outer, trace, groups⟩

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem audit : data.validB = true := by rfl

noncomputable def certified : CertifiedDomainChunk :=
  CertifiedDomainChunk.ofBoolAudit data audit

set_option maxRecDepth 100000 in
theorem groups_subset_global :
    groups.Forall fun group =>
      group ∈ BryantVerification.Generated.MPFICoverageChunks.groups := by
  exact {forall_term(proofs)}

end BryantVerification.Generated.MPFIDomainCoverageChunks.{name}
"""


def chart_tree(chunks: list[DomainChunk]) -> RectTree:
    # At this level every `DomainChunk` is one leaf.  Reusing the chunk's
    # internal root-partition trace here would make the chart trace count
    # seed roots while `DomainChart.validB` compares it with the chunk list.
    leaves = [
        RectTree(
            chunk.tree.chart,
            chunk.tree.n_lo,
            chunk.tree.n_hi,
            chunk.tree.c_lo,
            chunk.tree.c_hi,
            coverage.Trace("leaf"),
            (chunk.index,),
        )
        for chunk in chunks
    ]
    tree = combine_adjacent(leaves, "n")
    expected_order = tuple(chunk.index for chunk in chunks)
    if tree.root_ids != expected_order:
        raise ValueError("chart trace does not preserve domain-chunk order")
    if tree.trace.leaves != len(chunks):
        raise ValueError("chart trace leaf count differs from domain chunks")
    return tree


def aggregate_module(chunks: list[DomainChunk]) -> str:
    imports = "\n".join(
        f"import BryantVerification.Generated.MPFIDomainCoverageChunks.Chunk{chunk.index:03d}"
        for chunk in chunks
    )
    blocks: list[str] = []
    for chart in range(3):
        selected = [chunk for chunk in chunks if chunk.chart == chart]
        tree = chart_tree(selected)
        values = ", ".join(
            f"MPFIDomainCoverageChunks.Chunk{chunk.index:03d}.certified"
            for chunk in selected
        )
        subset_proofs = [
            f"MPFIDomainCoverageChunks.Chunk{chunk.index:03d}.groups_subset_global"
            for chunk in selected
        ]
        audit_unfolds = ",\n    ".join(
            f"MPFIDomainCoverageChunks.Chunk{chunk.index:03d}.certified, "
            f"MPFIDomainCoverageChunks.Chunk{chunk.index:03d}.data"
            for chunk in selected
        )
        blocks.append(f"""
noncomputable abbrev chart{chart}Chunks : List CertifiedDomainChunk := [{values}]
abbrev chart{chart}Outer : RawRectangle := {render_rectangle(tree)}
set_option maxRecDepth 100000 in
abbrev chart{chart}Trace : SplitTrace := {coverage.render_trace(tree.trace)}
noncomputable def chart{chart}Data : DomainChart :=
  ⟨chart{chart}Outer, chart{chart}Trace, chart{chart}Chunks⟩

set_option maxRecDepth 100000 in
theorem chart{chart}Audit : chart{chart}Data.validB = true := by
  simp only [chart{chart}Data, chart{chart}Chunks,
    DomainChart.validB, CertifiedDomainChunk.ofBoolAudit,
    {audit_unfolds}]
  rfl

noncomputable def chart{chart} : CertifiedDomainChart :=
  CertifiedDomainChart.ofBoolAudit chart{chart}Data chart{chart}Audit

theorem chart{chart}GroupsSubset :
    chart{chart}.data.chunks.Forall fun chunk =>
      chunk.data.groups.Forall fun group =>
        group ∈ BryantVerification.Generated.MPFICoverageChunks.groups := by
  exact {forall_term(subset_proofs)}
""")
    return f"""{imports}

/-! Generated aggregation of exact intended-chart covers. -/

namespace BryantVerification.Generated.MPFIDomainCoverageChunks

open BryantVerification.MPFIKernel.MPFIRowCoverage

{"".join(blocks)}

end BryantVerification.Generated.MPFIDomainCoverageChunks
"""


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path)
    parser.add_argument("--seed", type=Path, required=True)
    parser.add_argument("--target", type=Path, required=True)
    parser.add_argument("--aggregate", type=Path, required=True)
    parser.add_argument("--strips-per-chunk", type=int, default=16)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    if args.strips_per_chunk <= 0:
        raise ValueError("strips per chunk must be positive")

    rows = coverage.read_rows(args.source)
    seeds = read_seeds(args.seed)
    roots = [seed.cell for seed in seeds]
    root_groups = coverage.groups_from_sources(rows, roots)
    coverage_chunks = coverage.partition_groups(root_groups, 512)
    locations = root_locations(coverage_chunks)
    chunks = build_charts(seeds, args.strips_per_chunk)

    expected: dict[Path, str] = {
        args.target / f"Chunk{chunk.index:03d}.lean":
            chunk_module(chunk, locations)
        for chunk in chunks
    }
    expected[args.aggregate] = aggregate_module(chunks)

    if args.check:
        expected_chunks = {
            path.resolve() for path in expected if path.parent == args.target
        }
        actual_chunks = {
            path.resolve() for path in args.target.glob("Chunk*.lean")
        }
        extras = sorted(actual_chunks - expected_chunks)
        if extras:
            raise SystemExit("stale domain chunks: " + ", ".join(map(str, extras)))
        for path, content in expected.items():
            if not path.exists() or path.read_text(encoding="utf-8") != content:
                raise SystemExit(f"stale generated file: {path}")
        print(f"PASS: {len(chunks)} domain chunks, 3 charts")
        return 0

    args.target.mkdir(parents=True, exist_ok=True)
    args.aggregate.parent.mkdir(parents=True, exist_ok=True)
    for path, content in expected.items():
        if not path.exists() or path.read_text(encoding="utf-8") != content:
            path.write_text(content, encoding="utf-8", newline="\n")
    print(f"wrote {len(chunks)} domain chunks for 3 charts")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
