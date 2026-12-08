#!/usr/bin/env python3
"""Generate proof-producing evaluator metadata tied to concrete MPFI rows.

The CSV contains the spline indices omitted by the smaller extrema-oriented
`RawRow`.  The C++ evaluator also forms two host binary64 centers with
`.5 * (lo + hi)`.  This script preserves both pieces of information and emits
one metadata chunk for every existing row chunk.  Lean zips each metadata
item with the corresponding already-generated `RawRow` and kernel-reduces:

* chart-specific index bounds;
* containment in the selected binary64 atlas cell with an explicit one-ULP
  halo for independently rounded source endpoints;
* exact positive-dyadic reciprocal-tail-cell containment (with that same
  halo) for the blend chart;
* nearest/even semantics of the two stored midpoint words.

CSV parsing, gzip decompression, and reading `atlas_data.bin` remain an
external provenance step; the emitted finite claims are replayed by Lean.
"""
from __future__ import annotations

import argparse
import csv
import gzip
import math
import struct
from pathlib import Path

from generate_lean_mpfi_rows import EXPECTED_HEADER, float_bits


EXPECTED_MAGIC = b"BMSPLN01"
EXPECTED_COUNTS = (409, 35, 51, 332_928, 489_600)


def bits_of_float(value: float) -> int:
    if not math.isfinite(value):
        raise ValueError("non-finite binary64 value")
    return struct.unpack("<Q", struct.pack("<d", value))[0]


def host_midpoint_bits(lower_text: str, upper_text: str) -> int:
    """Mirror C++ `.5 * (lower + upper)` with binary64 operations."""
    lower = float.fromhex(lower_text)
    upper = float.fromhex(upper_text)
    return bits_of_float(0.5 * (lower + upper))


def load_knots(path: Path) -> tuple[list[int], list[int], list[int]]:
    payload = path.read_bytes()
    if len(payload) < 48 or payload[:8] != EXPECTED_MAGIC:
        raise ValueError("unexpected atlas_data.bin magic/header")
    counts = struct.unpack_from("<5Q", payload, 8)
    if counts != EXPECTED_COUNTS:
        raise ValueError(f"unexpected atlas dimensions: {counts!r}")
    offset = 48
    arrays: list[list[int]] = []
    for count in counts:
        size = 8 * count
        if offset + size > len(payload):
            raise ValueError("truncated atlas_data.bin")
        arrays.append(list(struct.unpack_from(f"<{count}Q", payload, offset)))
        offset += size
    if offset != len(payload):
        raise ValueError("trailing atlas_data.bin bytes")
    # Only knot vectors are needed by the row/cell checker.
    return arrays[0], arrays[1], arrays[2]


MidpointRecord = tuple[int, int, int]
MetadataRecord = tuple[
    int, int, int | None, MidpointRecord, MidpointRecord
]


def load_metadata(source: Path) -> tuple[list[MetadataRecord], list[MidpointRecord]]:
    opener = gzip.open if source.suffix == ".gz" else open
    output: list[MetadataRecord] = []
    midpoint_records: list[MidpointRecord] = []
    midpoint_seen: set[MidpointRecord] = set()
    with opener(source, "rt", encoding="ascii", newline="") as handle:
        reader = csv.DictReader(handle)
        if tuple(reader.fieldnames or ()) != EXPECTED_HEADER:
            raise ValueError("unexpected MPFI CSV schema")
        for row in reader:
            n_index = int(row["n_index"])
            coordinate_index = int(row["coord_index"])
            coordinate_index_2_raw = int(row["coord_index_2"])
            if coordinate_index_2_raw == -1:
                coordinate_index_2 = None
            elif coordinate_index_2_raw >= 0:
                coordinate_index_2 = coordinate_index_2_raw
            else:
                raise ValueError("coord_index_2 has unsupported negative sentinel")
            # Validate the source spellings through the same strict parser as
            # the RawRow generator before forming the two centers.
            source_bits = {
                field: float_bits(row[field])
                for field in ("n_lo", "n_hi", "coord_lo", "coord_hi")
            }
            n_midpoint = (
                source_bits["n_lo"], source_bits["n_hi"],
                host_midpoint_bits(row["n_lo"], row["n_hi"]),
            )
            coordinate_midpoint = (
                source_bits["coord_lo"], source_bits["coord_hi"],
                host_midpoint_bits(row["coord_lo"], row["coord_hi"]),
            )
            for record in (n_midpoint, coordinate_midpoint):
                if record not in midpoint_seen:
                    midpoint_seen.add(record)
                    midpoint_records.append(record)
            output.append((n_index, coordinate_index, coordinate_index_2,
                           n_midpoint, coordinate_midpoint))
    return output, midpoint_records


def render_metadata(
    rows: list[MetadataRecord],
    midpoint_names: dict[MidpointRecord, str],
) -> list[str]:
    output: list[str] = []
    for n_index, coordinate_index, coordinate_index_2, n_mid, coord_mid in rows:
        second = "none" if coordinate_index_2 is None else f"some {coordinate_index_2}"
        output.append(
            f"⟨{n_index}, {coordinate_index}, {second}, "
            f"MPFIMidpointData.{midpoint_names[n_mid]}, "
            f"MPFIMidpointData.{midpoint_names[coord_mid]}⟩"
        )
    return output


def render_nat_list(values: list[int]) -> str:
    lines = []
    for start in range(0, len(values), 8):
        lines.append("  " + ", ".join(str(x) for x in values[start:start + 8]))
    return ",\n".join(lines)


def knot_module(n: list[int], tip: list[int], tail: list[int]) -> str:
    return f"""import BryantVerification.MPFIEvaluatorChunkCore

/-! Generated exact binary64 knot words from `atlas_data.bin`. -/

namespace BryantVerification.Generated.MPFIEvaluatorData

open BryantVerification.MPFIKernel.MPFIEvaluator

abbrev knots : AtlasKnotBits where
  nKnots := [
{render_nat_list(n)}
  ]
  tipKnots := [
{render_nat_list(tip)}
  ]
  tailKnots := [
{render_nat_list(tail)}
  ]

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem knots_audit : knots.validB = true := by rfl

end BryantVerification.Generated.MPFIEvaluatorData
"""


def midpoint_module(
    records: list[MidpointRecord],
) -> tuple[str, dict[MidpointRecord, str]]:
    names = {record: f"m{index:04d}" for index, record in enumerate(records)}
    definitions = "\n\n".join(
        f"""def {names[record]} : CertifiedMidpoint where
  lowerBits := {record[0]}
  upperBits := {record[1]}
  midpointBits := {record[2]}
  nearestEven := by rfl"""
        for record in records
    )
    source = f"""import BryantVerification.MPFIEvaluatorChunkCore

/-! Generated unique host-binary64 midpoint certificates. -/

namespace BryantVerification.Generated.MPFIMidpointData

open BryantVerification.MPFIKernel.MPFIEvaluator

{definitions}

end BryantVerification.Generated.MPFIMidpointData
"""
    return source, names


def chunk_module(index: int, metadata: list[str]) -> str:
    name = f"Chunk{index:03d}"
    entries = ",\n".join(f"  {item}" for item in metadata)
    return f"""import BryantVerification.MPFIEvaluatorChunkCore
import BryantVerification.Generated.MPFIEvaluatorData
import BryantVerification.Generated.MPFIMidpointData
import BryantVerification.Generated.MPFIRowChunks.{name}

/-! Generated by `scripts/generate_lean_mpfi_evaluator_rows.py`. -/

namespace BryantVerification.Generated.MPFIEvaluatorChunks.{name}

open BryantVerification.MPFIKernel.MPFIEvaluator

private abbrev knots := MPFIEvaluatorData.knots
private abbrev rawRows := MPFIRowChunks.{name}.rows

set_option maxRecDepth 100000 in
abbrev metadata : List EvaluatorMetadata := [
{entries}
]

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem audit : pairedAuditB knots rawRows metadata = true := by rfl

set_option maxRecDepth 100000 in
def certified : CertifiedEvaluatorRows knots :=
  CertifiedEvaluatorRows.ofBoolAudit knots audit

end BryantVerification.Generated.MPFIEvaluatorChunks.{name}
"""


def aggregate_module(chunk_count: int) -> str:
    imports = "\n".join(
        f"import BryantVerification.Generated.MPFIEvaluatorChunks.Chunk{i:03d}"
        for i in range(chunk_count)
    )
    aliases = "\n".join(
        f"private abbrev c{i:03d} := MPFIEvaluatorChunks.Chunk{i:03d}.certified"
        for i in range(chunk_count)
    )
    expression = "c000"
    for index in range(1, chunk_count):
        expression = f"({expression}).append c{index:03d}"
    return f"""{imports}

/-! Generated aggregation of evaluator metadata chunks. -/

namespace BryantVerification.Generated.MPFIEvaluatorChunks

open BryantVerification.MPFIKernel.MPFIEvaluator

{aliases}

set_option maxRecDepth 100000 in
def certified : CertifiedEvaluatorRows MPFIEvaluatorData.knots := {expression}

end BryantVerification.Generated.MPFIEvaluatorChunks
"""


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path)
    parser.add_argument("atlas", type=Path)
    parser.add_argument("target", type=Path)
    parser.add_argument("--knot-module", type=Path, required=True)
    parser.add_argument("--midpoint-module", type=Path, required=True)
    parser.add_argument("--aggregate", type=Path, required=True)
    parser.add_argument("--chunk-size", type=int, default=512)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()

    raw_metadata, midpoint_records = load_metadata(args.source)
    if len(raw_metadata) != 103_016:
        raise ValueError(f"expected 103016 rows, got {len(raw_metadata)}")
    if args.chunk_size <= 0:
        raise ValueError("chunk size must be positive")
    knots = load_knots(args.atlas)
    rendered_midpoints, midpoint_names = midpoint_module(midpoint_records)
    metadata = render_metadata(raw_metadata, midpoint_names)

    expected: dict[Path, str] = {
        args.knot_module: knot_module(*knots),
        args.midpoint_module: rendered_midpoints,
    }
    for index, start in enumerate(range(0, len(metadata), args.chunk_size)):
        expected[args.target / f"Chunk{index:03d}.lean"] = chunk_module(
            index, metadata[start:start + args.chunk_size]
        )
    chunk_count = (len(metadata) + args.chunk_size - 1) // args.chunk_size
    expected[args.aggregate] = aggregate_module(chunk_count)

    if args.check:
        expected_chunk_paths = {
            path.resolve() for path in expected if path.parent == args.target
        }
        actual_chunk_paths = {
            path.resolve() for path in args.target.glob("Chunk*.lean")
        }
        extras = sorted(actual_chunk_paths - expected_chunk_paths)
        if extras:
            rendered = "\n".join(f"  {path}" for path in extras[:20])
            raise SystemExit(f"stale evaluator chunk files:\n{rendered}")
        for path, content in expected.items():
            if not path.exists():
                raise SystemExit(f"missing generated file: {path}")
            if path.read_text(encoding="utf-8") != content:
                raise SystemExit(f"stale generated file: {path}")
        print(f"PASS: {len(metadata)} evaluator rows in {chunk_count} chunks")
        return 0

    args.target.mkdir(parents=True, exist_ok=True)
    args.knot_module.parent.mkdir(parents=True, exist_ok=True)
    args.midpoint_module.parent.mkdir(parents=True, exist_ok=True)
    args.aggregate.parent.mkdir(parents=True, exist_ok=True)
    for path, content in expected.items():
        path.write_text(content, encoding="utf-8", newline="\n")
    print(f"wrote {chunk_count} evaluator chunks ({len(metadata)} rows)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
