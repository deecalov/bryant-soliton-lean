#!/usr/bin/env python3
"""Generate kernel-reduced correspondence from physical MPFI CSV records.

The trusted external boundary of this script is deliberately narrow and
visible: it reads and decompresses gzip bytes, checks SHA-256/CRC32/ISIZE, and
copies each exact ASCII record into a Lean string literal.  The generated Lean
modules do *not* trust this script to interpret fields.  A transparent Lean
parser independently decodes all 22 columns and kernel-compares them with the
existing RawRow and evaluator-index chunks using `rfl`.

No generated theorem uses native_decide, Lean.ofReduceBool, or unsafe code.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import re
import struct
import zlib
from collections.abc import Callable
from pathlib import Path

from generate_lean_mpfi_rows import float_bits


EXPECTED_ROWS = 103_016
EXPECTED_HEADER = (
    "root_id,chart,n_index,coord_index,coord_index_2,"
    "n_lo,n_hi,coord_lo,coord_hi,depth,"
    "res_lo,res_hi,invariant_lo,invariant_hi,"
    "h_lo,h_hi,hp_lo,hp_hi,k_rad_lo,k_rad_hi,k_orb_lo,k_orb_hi"
)
EXPECTED_GZIP_SHA256 = (
    "38b568dd8ceeb007883aa24d3a4b9a8f909c85679c8e92c4139d0ff5c62a5f41"
)
EXPECTED_UNCOMPRESSED_SHA256 = (
    "c1bcb578a790679621a70561cc0ed3b1eeedd2df368912a4d4d493665b58331e"
)
RECORD_ASCII_RE = re.compile(r"^[0-9a-fxp+,.\-]+$")


def read_physical_source(path: Path) -> tuple[list[str], dict[str, object]]:
    compressed = path.read_bytes()
    if len(compressed) < 18:
        raise ValueError("gzip artifact is shorter than header plus trailer")
    if compressed[:2] != b"\x1f\x8b":
        raise ValueError("bad gzip magic")
    if compressed[2] != 8:
        raise ValueError("gzip member is not DEFLATE")
    if compressed[3] != 0:
        raise ValueError("only the physical no-optional-fields gzip header is accepted")

    gzip_sha256 = hashlib.sha256(compressed).hexdigest()
    if gzip_sha256 != EXPECTED_GZIP_SHA256:
        raise ValueError(
            f"gzip SHA-256 mismatch: {gzip_sha256} != {EXPECTED_GZIP_SHA256}"
        )

    decompressor = zlib.decompressobj(16 + zlib.MAX_WBITS)
    uncompressed = decompressor.decompress(compressed) + decompressor.flush()
    if not decompressor.eof:
        raise ValueError("truncated gzip member")
    if decompressor.unused_data:
        raise ValueError("multiple gzip members or trailing bytes are not accepted")
    if decompressor.unconsumed_tail:
        raise ValueError("unconsumed compressed input")

    trailer_crc32, trailer_isize = struct.unpack("<II", compressed[-8:])
    actual_crc32 = zlib.crc32(uncompressed) & 0xFFFF_FFFF
    if actual_crc32 != trailer_crc32:
        raise ValueError(
            f"gzip CRC32 mismatch: {actual_crc32:08x} != {trailer_crc32:08x}"
        )
    if len(uncompressed) % 2**32 != trailer_isize:
        raise ValueError(
            f"gzip ISIZE mismatch: {len(uncompressed)} != {trailer_isize}"
        )

    uncompressed_sha256 = hashlib.sha256(uncompressed).hexdigest()
    if uncompressed_sha256 != EXPECTED_UNCOMPRESSED_SHA256:
        raise ValueError(
            "uncompressed SHA-256 mismatch: "
            f"{uncompressed_sha256} != {EXPECTED_UNCOMPRESSED_SHA256}"
        )
    if not uncompressed.endswith(b"\n"):
        raise ValueError("physical CSV must end with exactly a line terminator")
    if b"\r" in uncompressed:
        raise ValueError("physical CSV is required to use LF, not CRLF")
    text = uncompressed.decode("ascii", errors="strict")
    physical_lines = text[:-1].split("\n")
    if not physical_lines or physical_lines[0] != EXPECTED_HEADER:
        raise ValueError("unexpected exact MPFI CSV header")
    rows = physical_lines[1:]
    if len(rows) != EXPECTED_ROWS:
        raise ValueError(f"expected {EXPECTED_ROWS} records, got {len(rows)}")
    for line_number, line in enumerate(rows, start=2):
        if not line or RECORD_ASCII_RE.fullmatch(line) is None:
            raise ValueError(f"noncanonical ASCII at physical line {line_number}")

    metadata: dict[str, object] = {
        "gzip_sha256": gzip_sha256,
        "uncompressed_sha256": uncompressed_sha256,
        "compressed_bytes": len(compressed),
        "uncompressed_bytes": len(uncompressed),
        "gzip_header_bytes": list(compressed[:10]),
        "gzip_trailer_bytes": list(compressed[-8:]),
        "gzip_mtime": struct.unpack("<I", compressed[4:8])[0],
        "gzip_xfl": compressed[8],
        "gzip_os": compressed[9],
        "gzip_crc32": trailer_crc32,
        "gzip_isize": trailer_isize,
    }
    return rows, metadata


def lean_string(text: str) -> str:
    # JSON string escaping is a subset of the Lean string-literal escapes for
    # this validated printable-ASCII alphabet.
    return json.dumps(text, ensure_ascii=True)


def lean_fields(text: str) -> str:
    """Render all 22 physical CSV atoms as compact Lean string literals."""
    fields = text.split(",")
    if len(fields) != 22 or ",".join(fields) != text:
        raise ValueError("physical record does not have exactly 22 CSV atoms")
    return "[" + ", ".join(lean_string(field) for field in fields) + "]"


def lean_record(text: str) -> str:
    fields = text.split(",")
    if len(fields) != 22:
        raise ValueError(f"expected 22 fields, got {len(fields)}")
    root_id = int(fields[0])
    chart = int(fields[1])
    n_index = int(fields[2])
    coordinate_index = int(fields[3])
    coordinate_index_2_value = int(fields[4])
    if coordinate_index_2_value < -1:
        raise ValueError("secondary coordinate index is below the -1 sentinel")
    coordinate_index_2 = (
        "none" if coordinate_index_2_value == -1
        else f"some {coordinate_index_2_value}"
    )
    depth = int(fields[9])
    float_positions = [5, 6, 7, 8, *range(10, 22)]
    bits = [float_bits(fields[position]) for position in float_positions]
    raw_row = "⟨" + ", ".join(
        str(value) for value in [root_id, chart, depth, *bits]
    ) + "⟩"
    indices = f"⟨{n_index}, {coordinate_index}, {coordinate_index_2}⟩"
    return f"⟨{raw_row}, {indices}⟩"


def leaf_module(
    chunk_index: int,
    part_index: int,
    parent_offset: int,
    rows: list[str],
) -> str:
    chunk_name = f"Chunk{chunk_index:03d}"
    part_name = f"Part{part_index:02d}"
    declarations: list[str] = []
    parse_theorems: list[str] = []
    line_names: list[str] = []
    record_names: list[str] = []
    for offset, line in enumerate(rows):
        line_name = f"line{offset:03d}"
        record_name = f"record{offset:03d}"
        theorem_name = f"parse{offset:03d}"
        line_names.append(line_name)
        record_names.append(record_name)
        declarations.append(
            f"private def {line_name} : List String := {lean_fields(line)}\n"
            f"private def {record_name} : CSVRecord := {lean_record(line)}\n\n"
            "set_option maxRecDepth 100000 in\n"
            "set_option maxHeartbeats 0 in\n"
            f"private theorem {theorem_name} : "
            f"parseRecordTokens {line_name} = some {record_name} := by rfl"
        )
        parse_theorems.append(theorem_name)
    entries = "\n\n".join(declarations)
    lines_list = ",\n  ".join(line_names)
    records_list = ",\n  ".join(record_names)
    parse_rewrites = ", ".join(parse_theorems)
    expected_bytes = sum(len(line.encode("ascii")) + 1 for line in rows)
    return f"""import BryantVerification.MPFISourceParserCore
import BryantVerification.Generated.MPFIRowChunks.{chunk_name}
import BryantVerification.Generated.MPFIEvaluatorChunks.{chunk_name}

/-! Bounded exact physical-ASCII leaf generated by
`scripts/generate_lean_mpfi_source_correspondence.py`.  Every row contains all
22 literal atoms and has an independent transparent kernel parser theorem. -/

namespace BryantVerification.Generated.MPFISourceChunks.{chunk_name}.{part_name}

open BryantVerification.MPFIKernel.MPFISource
open BryantVerification.MPFIKernel.MPFIEvaluator

private def expectedRows :
    List BryantVerification.MPFIKernel.MPFIRowFormat.RawRow :=
  (MPFIRowChunks.{chunk_name}.rows.drop {parent_offset}).take {len(rows)}
private def expectedIndices : List CSVIndices :=
  ((MPFIEvaluatorChunks.{chunk_name}.metadata.map
    EvaluatorMetadata.csvIndices).drop {parent_offset}).take {len(rows)}

abbrev expectedRowCount : Nat := {len(rows)}
abbrev expectedBytes : Nat := {expected_bytes}

{entries}

set_option maxRecDepth 100000 in
noncomputable def lines : List (List String) := [
  {lines_list}
]

set_option maxRecDepth 100000 in
private noncomputable def records : List CSVRecord := [
  {records_list}
]

theorem parsedRows_eq_expected :
    records.map CSVRecord.rawRow = expectedRows := by rfl
theorem parsedIndices_eq_expected :
    records.map CSVRecord.indices = expectedIndices := by rfl

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem parsed_exact :
    lines.map parseRecordTokens = records.map (fun record => some record) := by
  simp only [lines, records, List.map_cons, List.map_nil, {parse_rewrites}]

set_option maxRecDepth 100000 in
theorem correspondence :
    SourceRowsMatch lines expectedRows expectedIndices := by
  exact ⟨records, parsed_exact, parsedRows_eq_expected,
    parsedIndices_eq_expected⟩

set_option maxRecDepth 100000 in
theorem byte_count : recordBytes lines = expectedBytes := by rfl

noncomputable def certified : CertifiedSourceChunk where
  lines := lines
  rawRows := expectedRows
  indices := expectedIndices
  expectedBytes := expectedBytes
  matched := correspondence
  byteCount_eq := byte_count

end BryantVerification.Generated.MPFISourceChunks.{chunk_name}.{part_name}
"""


def balanced_expression(
    terms: list[str], empty: str, combine: Callable[[str, str], str]
) -> str:
    """Preserve source order and use the same binary tree for data and proofs."""
    if not terms:
        return empty
    if len(terms) == 1:
        return terms[0]
    middle = len(terms) // 2
    left = balanced_expression(terms[:middle], empty, combine)
    right = balanced_expression(terms[middle:], empty, combine)
    return combine(left, right)


def append_expression(terms: list[str]) -> str:
    return balanced_expression(terms, "[]", lambda a, b: f"({a} ++\n  {b})")


def correspondence_expression(terms: list[str]) -> str:
    return balanced_expression(
        terms, "SourceRowsMatch.nil", lambda a, b: f"(SourceRowsMatch.append {a}\n  {b})"
    )


def chunk_module(index: int, rows: list[str], leaf_size: int) -> str:
    name = f"Chunk{index:03d}"
    leaves = [
        rows[start:start + leaf_size]
        for start in range(0, len(rows), leaf_size)
    ]
    imports = "\n".join(
        f"import BryantVerification.Generated.MPFISourceChunks.{name}.Part{i:02d}"
        for i in range(len(leaves))
    )
    aliases = "\n".join(
        f"private noncomputable def p{i:02d} := {name}.Part{i:02d}.certified"
        for i in range(len(leaves))
    )
    lines = append_expression([f"p{i:02d}.lines" for i in range(len(leaves))])
    raw_rows = append_expression(
        [f"p{i:02d}.rawRows" for i in range(len(leaves))]
    )
    indices = append_expression(
        [f"p{i:02d}.indices" for i in range(len(leaves))]
    )
    matched = correspondence_expression([f"p{i:02d}.matched" for i in range(len(leaves))])
    byte_facts = ", ".join(
        f"p{i:02d}.byteCount_eq" for i in range(len(leaves))
    )
    byte_sum = balanced_expression(
        [f"p{i:02d}.expectedBytes" for i in range(len(leaves))], "0", lambda a, b: f"({a} + {b})"
    )
    expected_bytes = sum(len(line.encode("ascii")) + 1 for line in rows)
    return f"""{imports}

/-! Bounded aggregation of physical-source leaves for one original 512-row
`RawRow`/evaluator chunk. -/

namespace BryantVerification.Generated.MPFISourceChunks.{name}

open BryantVerification.MPFIKernel.MPFISource
open BryantVerification.MPFIKernel.MPFIEvaluator

{aliases}

private def expectedRows := MPFIRowChunks.{name}.rows
private def expectedIndices : List CSVIndices :=
  MPFIEvaluatorChunks.{name}.metadata.map EvaluatorMetadata.csvIndices

abbrev expectedRowCount : Nat := {len(rows)}
abbrev expectedBytes : Nat := {expected_bytes}

noncomputable def lines : List (List String) :=
  {lines}

private noncomputable def assembledRows :
    List BryantVerification.MPFIKernel.MPFIRowFormat.RawRow :=
  {raw_rows}

private noncomputable def assembledIndices : List CSVIndices :=
  {indices}

theorem assembledRows_eq_expected : assembledRows = expectedRows := by rfl
theorem assembledIndices_eq_expected : assembledIndices = expectedIndices := by rfl

set_option maxRecDepth 100000 in
private theorem assembled_correspondence :
    SourceRowsMatch lines assembledRows assembledIndices := by
  exact {matched}

set_option maxRecDepth 100000 in
theorem correspondence :
    SourceRowsMatch lines expectedRows expectedIndices := by
  rw [← assembledRows_eq_expected, ← assembledIndices_eq_expected]
  exact assembled_correspondence

set_option maxRecDepth 100000 in
theorem byte_count : recordBytes lines = expectedBytes := by
  calc
    recordBytes lines = {byte_sum} := by
      simp only [lines, recordBytes_append, {byte_facts}]
    _ = expectedBytes := by rfl

noncomputable def certified : CertifiedSourceChunk where
  lines := lines
  rawRows := expectedRows
  indices := expectedIndices
  expectedBytes := expectedBytes
  matched := correspondence
  byteCount_eq := byte_count

end BryantVerification.Generated.MPFISourceChunks.{name}
"""


def aggregate_module(chunk_rows: list[list[str]], metadata: dict[str, object]) -> str:
    chunk_count = len(chunk_rows)
    imports = "\n".join(
        f"import BryantVerification.Generated.MPFISourceChunks.Chunk{i:03d}"
        for i in range(chunk_count)
    )
    aliases = "\n".join(
        f"private noncomputable def c{i:03d} := "
        f"MPFISourceChunks.Chunk{i:03d}.certified"
        for i in range(chunk_count)
    )
    lines = append_expression(
        [f"MPFISourceChunks.Chunk{i:03d}.lines" for i in range(chunk_count)]
    )
    row_terms = [f"MPFIRowChunks.Chunk{i:03d}.rows" for i in range(chunk_count)]
    metadata_terms = [f"MPFIEvaluatorChunks.Chunk{i:03d}.metadata" for i in range(chunk_count)]
    rows = append_expression(row_terms)
    indices = append_expression([f"{term}.map EvaluatorMetadata.csvIndices" for term in metadata_terms])
    # The canonical numerical certificates fold their chunks from the left.
    ordered_rows = " ++\n  ".join(row_terms)
    ordered_metadata = " ++\n  ".join(metadata_terms)
    matched = correspondence_expression([f"c{i:03d}.matched" for i in range(chunk_count)])
    byte_terms = [f"MPFISourceChunks.Chunk{i:03d}.expectedBytes" for i in range(chunk_count)]
    byte_sum = balanced_expression(byte_terms, "0", lambda a, b: f"({a} + {b})")
    byte_facts = ",\n    ".join(f"MPFISourceChunks.Chunk{i:03d}.byte_count" for i in range(chunk_count))
    counts = ", ".join(str(len(rows_)) for rows_ in chunk_rows)
    byte_counts = ", ".join(
        str(sum(len(line.encode("ascii")) + 1 for line in rows_))
        for rows_ in chunk_rows
    )
    header_bytes = ", ".join(str(value) for value in metadata["gzip_header_bytes"])
    trailer_bytes = ", ".join(str(value) for value in metadata["gzip_trailer_bytes"])
    return f"""{imports}

/-! Generated aggregation of the physical MPFI CSV transcript. -/

namespace BryantVerification.Generated.MPFISourceChunks

open BryantVerification.MPFIKernel.MPFISource
open BryantVerification.MPFIKernel.MPFIEvaluator

set_option maxRecDepth 100000

abbrev header : String := {lean_string(EXPECTED_HEADER)}
abbrev gzipSHA256 : String := {lean_string(str(metadata['gzip_sha256']))}
abbrev uncompressedSHA256 : String := {lean_string(str(metadata['uncompressed_sha256']))}
abbrev compressedBytes : Nat := {metadata['compressed_bytes']}
abbrev uncompressedBytes : Nat := {metadata['uncompressed_bytes']}
abbrev gzipHeaderBytes : List Nat := [{header_bytes}]
abbrev gzipTrailerBytes : List Nat := [{trailer_bytes}]
abbrev gzipMTime : Nat := {metadata['gzip_mtime']}
abbrev gzipXFL : Nat := {metadata['gzip_xfl']}
abbrev gzipOS : Nat := {metadata['gzip_os']}
abbrev gzipCRC32 : Nat := {metadata['gzip_crc32']}
abbrev gzipISize : Nat := {metadata['gzip_isize']}
abbrev chunkRowCounts : List Nat := [{counts}]
abbrev chunkByteCounts : List Nat := [{byte_counts}]

theorem header_exact : header = expectedHeader := by rfl
theorem row_count_exact : chunkRowCounts.sum = {EXPECTED_ROWS} := by decide
theorem transcript_byte_count_exact :
    header.length + 1 + chunkByteCounts.sum = uncompressedBytes := by decide

{aliases}

set_option maxRecDepth 100000 in
noncomputable def sourceLines : List (List String) :=
  {lines}

set_option maxRecDepth 100000 in
noncomputable def generatedRawRows :
    List BryantVerification.MPFIKernel.MPFIRowFormat.RawRow :=
  {rows}

set_option maxRecDepth 100000 in
noncomputable def generatedIndices : List CSVIndices :=
  {indices}

set_option maxHeartbeats 0 in
/-- Record bytes of the actual token lists, including every comma and line feed. -/
theorem source_record_bytes : recordBytes sourceLines = chunkByteCounts.sum := by
  calc
    recordBytes sourceLines = {byte_sum} := by
      simp only [sourceLines, recordBytes_append,
        {byte_facts}]
    _ = chunkByteCounts.sum := by decide

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem generatedRawRows_eq_chunk_order :
    generatedRawRows = ({ordered_rows}) := by
  simp only [generatedRawRows, List.append_assoc]

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem generatedIndices_eq_metadata :
    generatedIndices = ({ordered_metadata}).map EvaluatorMetadata.csvIndices := by
  simp only [generatedIndices, List.map_append, List.append_assoc]

set_option maxRecDepth 100000 in
theorem full_correspondence :
    SourceRowsMatch sourceLines generatedRawRows generatedIndices := by
  exact {matched}

end BryantVerification.Generated.MPFISourceChunks
"""


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path)
    parser.add_argument("target", type=Path)
    parser.add_argument("--aggregate", type=Path, required=True)
    parser.add_argument("--chunk-size", type=int, default=512)
    parser.add_argument("--leaf-size", type=int, default=64)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    if args.chunk_size <= 0:
        raise ValueError("chunk size must be positive")
    if args.leaf_size <= 0:
        raise ValueError("leaf size must be positive")
    if args.leaf_size > args.chunk_size:
        raise ValueError("leaf size cannot exceed chunk size")

    rows, metadata = read_physical_source(args.source)
    chunks = [
        rows[start:start + args.chunk_size]
        for start in range(0, len(rows), args.chunk_size)
    ]
    expected: dict[Path, str] = {}
    leaf_count = 0
    for chunk_index, chunk in enumerate(chunks):
        name = f"Chunk{chunk_index:03d}"
        leaves = [
            chunk[start:start + args.leaf_size]
            for start in range(0, len(chunk), args.leaf_size)
        ]
        expected[args.target / f"{name}.lean"] = chunk_module(
            chunk_index, chunk, args.leaf_size
        )
        for part_index, leaf in enumerate(leaves):
            expected[args.target / name / f"Part{part_index:02d}.lean"] = (
                leaf_module(
                    chunk_index,
                    part_index,
                    part_index * args.leaf_size,
                    leaf,
                )
            )
            leaf_count += 1
    expected[args.aggregate] = aggregate_module(chunks, metadata)

    if args.check:
        expected_chunk_paths = {
            path.resolve() for path in expected if path != args.aggregate
        }
        actual_chunk_paths = {
            path.resolve() for path in args.target.rglob("*.lean")
        }
        extras = sorted(actual_chunk_paths - expected_chunk_paths)
        if extras:
            rendered = "\n".join(f"  {path}" for path in extras[:20])
            raise SystemExit(f"stale generated source chunks:\n{rendered}")
        for path, content in expected.items():
            if not path.exists():
                raise SystemExit(f"missing generated file: {path}")
            if path.read_text(encoding="utf-8") != content:
                raise SystemExit(f"stale generated file: {path}")
        print(
            "PASS: physical gzip/source transcript "
            f"{len(rows)} rows, {metadata['uncompressed_bytes']} bytes, "
            f"{len(chunks)} generated chunks / {leaf_count} bounded leaves"
        )
        return 0

    args.target.mkdir(parents=True, exist_ok=True)
    args.aggregate.parent.mkdir(parents=True, exist_ok=True)
    for path, content in expected.items():
        if path.is_file() and path.read_text(encoding="utf-8") == content:
            continue
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8", newline="\n")
    print(
        f"wrote {len(chunks)} physical-source chunks / {leaf_count} bounded "
        f"leaves for {len(rows)} rows; "
        f"gzip sha256={metadata['gzip_sha256']}; "
        f"uncompressed sha256={metadata['uncompressed_sha256']}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
