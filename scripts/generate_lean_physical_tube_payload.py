#!/usr/bin/env python3
"""Generate compact CSV-payload attachments for all invariant-tube cells.

The script locates every one of the 1,281 records in the physical gzip CSV,
then emits Lean links to the existing canonical `RawRow`, evaluator metadata,
and recurrence-cell objects.  Lean checks the exact rational field relation.

Reading gzip bytes and comparing SHA-256 remain external operations.  The
generated theorem starts from the already materialized canonical Lean data;
it does not claim that Lean performed filesystem I/O or decompression.
"""

from __future__ import annotations

import argparse
import csv
import gzip
import hashlib
import json
import struct
from collections import defaultdict
from fractions import Fraction
from pathlib import Path
from typing import Any


DIMENSIONS = (3, 4, 5, 6)
ROW_CHUNK_SIZE = 512
RECURRENCE_CHUNK_SIZE = 16
EXPECTED_ROWS = 103_016
EXPECTED_CELLS = {3: 532, 4: 252, 5: 242, 6: 255}


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for block in iter(lambda: handle.read(1 << 20), b""):
            digest.update(block)
    return digest.hexdigest()


def dyadic(text: str) -> Fraction:
    return Fraction.from_float(float.fromhex(text))


def owns_dimension(lower: Fraction, upper: Fraction, n: int) -> bool:
    if n == DIMENSIONS[-1]:
        return lower < n <= upper
    return lower <= n < upper


def frac(value: object) -> Fraction:
    return Fraction(str(value))


def float_bits(text: str) -> int:
    return struct.unpack(">Q", struct.pack(">d", float.fromhex(text)))[0]


def lean_raw_row(raw: dict[str, str]) -> str:
    bit_fields = (
        "n_lo", "n_hi", "coord_lo", "coord_hi", "res_lo", "res_hi",
        "invariant_lo", "invariant_hi", "h_lo", "h_hi", "hp_lo",
        "hp_hi", "k_rad_lo", "k_rad_hi", "k_orb_lo", "k_orb_hi",
    )
    values = [int(raw["root_id"]), int(raw["chart"]), int(raw["depth"])]
    values.extend(float_bits(raw[name]) for name in bit_fields)
    return "⟨" + ", ".join(str(value) for value in values) + "⟩"


def lean_csv_indices(raw: dict[str, str]) -> str:
    second = int(raw["coord_index_2"])
    rendered_second = "none" if second == -1 else f"some {second}"
    return (
        f"⟨{int(raw['n_index'])}, {int(raw['coord_index'])}, "
        f"{rendered_second}⟩")


def physical_key_from_csv(raw: dict[str, str]) -> tuple[object, ...]:
    chart = int(raw["chart"])
    coordinate_lower = dyadic(raw["coord_lo"])
    coordinate_upper = dyadic(raw["coord_hi"])
    if chart in (0, 1):
        xi_lower, xi_upper = coordinate_lower, coordinate_upper
    elif chart == 2:
        xi_lower, xi_upper = 1 / coordinate_upper, 1 / coordinate_lower
    else:
        raise ValueError(f"unsupported chart {chart}")
    domain_lower = (Fraction(0), Fraction(8), Fraction(12))[chart]
    domain_upper = (Fraction(8), Fraction(12), Fraction(400))[chart]
    xi_lower = max(xi_lower, domain_lower)
    xi_upper = min(xi_upper, domain_upper)
    return (
        int(raw["root_id"]),
        (chart, int(raw["n_index"]), int(raw["coord_index"]),
         int(raw["coord_index_2"])),
        xi_lower,
        xi_upper,
        dyadic(raw["invariant_lo"]),
        dyadic(raw["invariant_hi"]),
        dyadic(raw["h_lo"]),
        dyadic(raw["h_hi"]),
        dyadic(raw["hp_hi"]),
    )


def physical_key_from_record(record: dict[str, Any]) -> tuple[object, ...]:
    invariant_radius = frac(record["invariant_radius"])
    # The recurrence stores max(abs(lo), abs(hi)), not both endpoints.  The
    # lookup below therefore first matches the other exact fields and then
    # checks the radius against the physical row.
    return (
        int(record["root_id"]),
        tuple(int(value) for value in record["piece"]),
        frac(record["x_lo"]),
        frac(record["x_hi"]),
        invariant_radius,
        frac(record["h_lo"]),
        frac(record["h_hi"]),
        frac(record["hp_hi"]),
    )


def locate_records(csv_path: Path, audit: dict[str, Any]) -> dict[
        int, list[dict[str, int]]]:
    lookup: dict[tuple[object, ...], list[int]] = defaultdict(list)
    source_payloads: dict[int, tuple[str, str]] = {}
    row_count = 0
    with gzip.open(csv_path, "rt", newline="") as handle:
        reader = csv.DictReader(handle)
        for source_index, raw in enumerate(reader):
            row_count += 1
            source_payloads[source_index] = (
                lean_raw_row(raw), lean_csv_indices(raw))
            key = physical_key_from_csv(raw)
            (root_id, piece, xi_lower, xi_upper, invariant_lower,
             invariant_upper, h_lower, h_upper, p_upper) = key
            invariant_radius = max(abs(invariant_lower), abs(invariant_upper))
            n_lower = dyadic(raw["n_lo"])
            n_upper = dyadic(raw["n_hi"])
            for n in DIMENSIONS:
                if owns_dimension(n_lower, n_upper, n):
                    lookup[(n, root_id, piece, xi_lower, xi_upper,
                            invariant_radius, h_lower, h_upper,
                            p_upper)].append(source_index)
    if row_count != EXPECTED_ROWS:
        raise ValueError(f"expected {EXPECTED_ROWS} CSV rows, found {row_count}")

    result: dict[int, list[dict[str, int]]] = {}
    seen_source_indices: set[int] = set()
    dimensions = {int(item["n"]): item for item in audit["dimensions"]}
    if set(dimensions) != set(DIMENSIONS):
        raise ValueError("unexpected dimension set in invariant-tube audit")
    for n in DIMENSIONS:
        records = dimensions[n]["records"]
        if len(records) != EXPECTED_CELLS[n]:
            raise ValueError(
                f"n={n}: expected {EXPECTED_CELLS[n]} records, "
                f"found {len(records)}")
        located: list[dict[str, int]] = []
        for path_index, record in enumerate(records):
            if int(record["index"]) != path_index:
                raise ValueError(f"n={n}: noncanonical path index")
            key_record = physical_key_from_record(record)
            root_id, piece, xi_lower, xi_upper, invariant_radius, \
                h_lower, h_upper, p_upper = key_record
            key = (n, root_id, piece, xi_lower, xi_upper,
                   invariant_radius, h_lower, h_upper, p_upper)
            hits = lookup.get(key, [])
            if len(hits) != 1:
                raise ValueError(
                    f"n={n}, path={path_index}: expected one physical row, "
                    f"found {len(hits)}")
            source_index = hits[0]
            if source_index in seen_source_indices:
                raise ValueError(
                    f"physical row {source_index} selected more than once")
            seen_source_indices.add(source_index)
            raw_lean, indices_lean = source_payloads[source_index]
            located.append({
                "path_index": path_index,
                "source_index": source_index,
                "source_chunk": source_index // ROW_CHUNK_SIZE,
                "source_offset": source_index % ROW_CHUNK_SIZE,
                "recurrence_chunk": path_index // RECURRENCE_CHUNK_SIZE,
                "recurrence_offset": path_index % RECURRENCE_CHUNK_SIZE,
                "raw_lean": raw_lean,
                "indices_lean": indices_lean,
            })
        result[n] = located
    if len(seen_source_indices) != sum(EXPECTED_CELLS.values()):
        raise ValueError("unexpected number of distinct physical source rows")
    return result


def module_name(n: int, chunk: int) -> str:
    return f"N{n}.Chunk{chunk:03d}"


def render_chunk(n: int, chunk: int,
                 locations: list[dict[str, Any]]) -> str:
    rec_namespace = f"InvariantTubeRecurrenceChunks.{module_name(n, chunk)}"
    source_chunks = sorted({item["source_chunk"] for item in locations})
    imports = [
        "import BryantVerification.MPFIPhysicalTubePayload",
        f"import BryantVerification.Generated.{rec_namespace}",
    ]
    for source_chunk in source_chunks:
        imports.extend([
            "import BryantVerification.Generated."
            f"MPFIRowChunks.Chunk{source_chunk:03d}",
            "import BryantVerification.Generated."
            f"MPFIEvaluatorChunks.Chunk{source_chunk:03d}",
        ])
    entries: list[str] = []
    canonical_rows: list[str] = []
    canonical_indices: list[str] = []
    unfolding = [f"{rec_namespace}.cells"]
    for item in locations:
        source_chunk = item["source_chunk"]
        source_offset = item["source_offset"]
        recurrence_offset = item["recurrence_offset"]
        entries.append(f"""  {{
    dimension := {n}
    pathIndex := {item['path_index']}
    sourceIndex := {item['source_index']}
    cell := {rec_namespace}.cells[{recurrence_offset}]
    row := {item['raw_lean']}
    indices := {item['indices_lean']}
  }}""")
        canonical_rows.append(
            f"MPFIRowChunks.Chunk{source_chunk:03d}.rows[{source_offset}]")
        canonical_indices.append(
            "MPFISource.EvaluatorMetadata.csvIndices "
            f"(MPFIEvaluatorChunks.Chunk{source_chunk:03d}.metadata"
            f"[{source_offset}])")
    unfold_text = ",\n    ".join(unfolding)
    return f"""{chr(10).join(imports)}

/-! Generated compact physical-payload attachments for dimension {n},
recurrence chunk {chunk:03d}.  Source indices are audit addresses; gzip and
filesystem provenance are not asserted by this module. -/

namespace BryantVerification.Generated.PhysicalTubePayloadChunks.{module_name(n, chunk)}

open BryantVerification.MPFIKernel
open BryantVerification.MPFIKernel.MPFIRowFormat
open BryantVerification.MPFIKernel.MPFIEvaluator
open BryantVerification.MPFIKernel.MPFISource

set_option maxRecDepth 100000 in
abbrev links : List PhysicalTubePayloadLink := [
{',\n'.join(entries)}
]

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem all_validB : links.all PhysicalTubePayloadLink.validB = true := by
  norm_num [links, PhysicalTubePayloadLink.validB,
    PhysicalTubePayloadLink.Valid, PhysicalTubePayloadAttached,
    ownsDimension, physicalXiLower, physicalXiUpper,
    physicalInvariantRadius, optionalIndexInt, binary64Rat,
    binary64Scaled, ScaledDyadic.toRat, max_def, min_def,
    {unfold_text}]

set_option maxRecDepth 100000 in
theorem rows_canonical :
    links.map PhysicalTubePayloadLink.row = [
      {', '.join(canonical_rows)}
    ] := by rfl

set_option maxRecDepth 100000 in
theorem indices_canonical :
    links.map PhysicalTubePayloadLink.indices = [
      {', '.join(canonical_indices)}
    ] := by rfl

theorem count : links.length = {len(locations)} := by rfl

end BryantVerification.Generated.PhysicalTubePayloadChunks.{module_name(n, chunk)}
"""


def render_aggregate(chunks: dict[int, list[tuple[int, int]]]) -> str:
    imports: list[str] = [
        "import BryantVerification.Generated.InvariantTubeRecurrence"
    ]
    for n in DIMENSIONS:
        imports.extend(
            "import BryantVerification.Generated.PhysicalTubePayloadChunks."
            f"{module_name(n, chunk)}"
            for chunk, _count in chunks[n]
        )
    blocks: list[str] = []
    for n in DIMENSIONS:
        refs = [
            "PhysicalTubePayloadChunks."
            f"{module_name(n, chunk)}.links"
            for chunk, _count in chunks[n]
        ]
        expression = " ++\n  ".join(refs + ["[]"])
        valid_simp_items = []
        count_simp_items = []
        for chunk, _count in chunks[n]:
            ns = f"PhysicalTubePayloadChunks.{module_name(n, chunk)}"
            valid_simp_items.append(f"{ns}.all_validB")
            count_simp_items.append(f"{ns}.count")
        valid_simp_text = ",\n    ".join(valid_simp_items)
        count_simp_text = ",\n    ".join(count_simp_items)
        blocks.append(f"""abbrev linksN{n} : List PhysicalTubePayloadLink :=
  {expression}

set_option maxRecDepth 100000 in
theorem linksN{n}_all_validB :
    linksN{n}.all PhysicalTubePayloadLink.validB = true := by
  simp only [linksN{n}, List.all_append, List.all_nil, Bool.and_true,
    {valid_simp_text}]

set_option maxRecDepth 100000 in
theorem linksN{n}_count : linksN{n}.length = {EXPECTED_CELLS[n]} := by
  simp only [linksN{n}, List.length_append, List.length_nil, Nat.add_zero,
    {count_simp_text}]

set_option maxRecDepth 100000 in
theorem linksN{n}_cells_canonical :
    linksN{n}.map PhysicalTubePayloadLink.cell =
      InvariantTubeRecurrence.cellsN{n} := by
  rfl

theorem linksN{n}_cell_valid_of_mem
    {{link : PhysicalTubePayloadLink}} (hlink : link ∈ linksN{n}) :
    link.cell.Valid {n} := by
  apply InvariantTubeRecurrence.cellsN{n}_valid_of_mem
  rw [← linksN{n}_cells_canonical]
  exact List.mem_map.mpr ⟨link, hlink, rfl⟩
""")
    total = sum(EXPECTED_CELLS.values())
    return f"""{chr(10).join(imports)}

/-! Aggregate compact attachment of every invariant-tube segment to one
canonical physical-row payload.  The theorem covers exact generated data;
OS I/O, gzip, SHA-256, and transcript generation remain external. -/

namespace BryantVerification.Generated.PhysicalTubePayload

open BryantVerification.MPFIKernel

set_option maxRecDepth 100000

{chr(10).join(blocks)}

theorem total_link_count :
    linksN3.length + linksN4.length + linksN5.length + linksN6.length = {total} := by
  rw [linksN3_count, linksN4_count, linksN5_count, linksN6_count]

end BryantVerification.Generated.PhysicalTubePayload
"""


def write_or_check(path: Path, content: str, check: bool) -> None:
    rendered = content.replace("\r\n", "\n")
    if check:
        if not path.is_file():
            raise ValueError(f"missing generated file: {path}")
        if path.read_text(encoding="utf-8") != rendered:
            raise ValueError(f"generated file differs: {path}")
    else:
        if path.is_file() and path.read_text(encoding="utf-8") == rendered:
            return
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(rendered, encoding="utf-8", newline="\n")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path("."))
    parser.add_argument("--csv", type=Path,
                        default=Path("external/mpfi_box_certificate.csv.gz"))
    parser.add_argument("--audit", type=Path,
                        default=Path("external/INVARIANT_SHADOWING_TUBE_AUDIT.json"))
    parser.add_argument("--output", type=Path,
                        default=Path("BryantVerification/Generated/PhysicalTubePayloadChunks"))
    parser.add_argument("--aggregate", type=Path,
                        default=Path("BryantVerification/Generated/PhysicalTubePayload.lean"))
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()

    root = args.root.resolve()
    csv_path = (root / args.csv).resolve()
    audit_path = (root / args.audit).resolve()
    audit = json.loads(audit_path.read_text(encoding="utf-8"))
    if audit.get("schema") != 1 or not audit.get("all_tubes_positive"):
        raise ValueError("invariant-tube audit is not a schema-1 PASS")
    csv_digest = sha256(csv_path)
    if audit.get("csv_sha256", "").lower() != csv_digest.lower():
        raise ValueError("invariant-tube audit CSV digest mismatch")
    located = locate_records(csv_path, audit)

    chunks: dict[int, list[tuple[int, int]]] = {}
    expected_paths: set[Path] = set()
    for n in DIMENSIONS:
        grouped: dict[int, list[dict[str, int]]] = defaultdict(list)
        for item in located[n]:
            grouped[item["recurrence_chunk"]].append(item)
        chunks[n] = []
        for chunk in sorted(grouped):
            items = grouped[chunk]
            chunks[n].append((chunk, len(items)))
            path = root / args.output / f"N{n}" / f"Chunk{chunk:03d}.lean"
            expected_paths.add(path.resolve())
            write_or_check(path, render_chunk(n, chunk, items), args.check)

    output_root = (root / args.output).resolve()
    if output_root.is_dir():
        actual_paths = {path.resolve() for path in output_root.rglob("*.lean")}
        extras = actual_paths - expected_paths
        if extras:
            raise ValueError(
                "unexpected generated physical-tube modules: "
                + ", ".join(str(path) for path in sorted(extras)))

    aggregate_path = root / args.aggregate
    write_or_check(aggregate_path, render_aggregate(chunks), args.check)
    source_chunks = len({item["source_chunk"]
                         for values in located.values() for item in values})
    print(
        f"PASS: {sum(EXPECTED_CELLS.values())} physical tube links, "
        f"{sum(len(value) for value in chunks.values())} Lean chunks, "
        f"{source_chunks} canonical source-row chunks, CSV {csv_digest}")


if __name__ == "__main__":
    main()
