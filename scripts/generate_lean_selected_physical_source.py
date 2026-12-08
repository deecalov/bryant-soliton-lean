#!/usr/bin/env python3
"""Generate exact CSV-token attachments for the 1,281 tube payload links.

The generator externally authenticates and decompresses the fixed gzip, then
copies the selected 22-column records into bounded Lean modules.  Every module
contains transparent parser, renderer, RawRow, evaluator-index, and source
address checks.  These Lean theorems begin at the embedded token literals:
filesystem I/O, gzip, CRC32, and SHA-256 remain outside the Lean kernel.

The routine kernel gate builds N3/Chunk000 (16 records). The separate
SelectedPhysicalSourceFamily target checks all 1,281 selected records.
"""

from __future__ import annotations

import argparse
import json
from collections import defaultdict
from pathlib import Path
from typing import Any

from generate_lean_mpfi_source_correspondence import (
    EXPECTED_GZIP_SHA256,
    append_expression,
    correspondence_expression,
    lean_fields,
    lean_record,
    lean_string,
    read_physical_source,
)
from generate_lean_physical_tube_payload import (
    DIMENSIONS,
    EXPECTED_CELLS,
    locate_records,
    module_name,
    sha256,
)


EXPECTED_LINKS = sum(EXPECTED_CELLS.values())


def render_chunk(n: int, chunk: int, items: list[dict[str, Any]],
                 rows: list[str]) -> str:
    qualified = (
        "BryantVerification.Generated.PhysicalTubePayloadChunks."
        f"{module_name(n, chunk)}")
    declarations: list[str] = []
    line_names: list[str] = []
    record_names: list[str] = []
    parse_names: list[str] = []
    render_names: list[str] = []
    rendered: list[str] = []
    source_indices: list[str] = []

    for offset, item in enumerate(items):
        source_index = int(item["source_index"])
        text = rows[source_index]
        line_name = f"line{offset:03d}"
        record_name = f"record{offset:03d}"
        parse_name = f"parse{offset:03d}"
        render_name = f"render{offset:03d}"
        line_names.append(line_name)
        record_names.append(record_name)
        parse_names.append(parse_name)
        render_names.append(render_name)
        rendered.append(lean_string(text))
        source_indices.append(str(source_index))
        declarations.append(f"""private def {line_name} : List String :=
  {lean_fields(text)}
private def {record_name} : CSVRecord := {lean_record(text)}

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
private theorem {parse_name} :
    parseRecordTokens {line_name} = some {record_name} := by
  rfl

set_option maxRecDepth 100000 in
private theorem {render_name} :
    renderRecordTokens {line_name} = {lean_string(text)} := by
  rfl""")

    line_list = ",\n  ".join(line_names)
    record_list = ",\n  ".join(record_names)
    rendered_list = ",\n  ".join(rendered)
    source_index_list = ", ".join(source_indices)
    parse_rewrites = ", ".join(parse_names)
    render_rewrites = ", ".join(render_names)
    expected_bytes = sum(len(rows[int(item["source_index"])].encode("ascii")) + 1
                         for item in items)

    return f"""import BryantVerification.MPFISourceParserCore
import BryantVerification.Generated.PhysicalTubePayloadChunks.{module_name(n, chunk)}

/-! Exact decompressed CSV-token attachment for the selected dimension-{n}
tube payload chunk {chunk:03d}.  The literal records and their source indices
are generator output.  Lean checks parsing, rendering, and payload projections;
it does not perform file I/O, gzip decompression, CRC32, or SHA-256. -/

namespace BryantVerification.Generated.SelectedPhysicalSourceChunks.{module_name(n, chunk)}

open BryantVerification.MPFIKernel
open BryantVerification.MPFIKernel.MPFISource

abbrev payloadLinks : List PhysicalTubePayloadLink := {qualified}.links

{chr(10).join(declarations)}

set_option maxRecDepth 100000 in
def lines : List (List String) := [
  {line_list}
]

set_option maxRecDepth 100000 in
private def records : List CSVRecord := [
  {record_list}
]

set_option maxRecDepth 100000 in
def renderedLines : List String := [
  {rendered_list}
]

def sourceIndices : List Nat := [{source_index_list}]

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem parsed_exact :
    lines.map parseRecordTokens = records.map (fun record => some record) := by
  simp only [lines, records, List.map_cons, List.map_nil, {parse_rewrites}]

set_option maxRecDepth 100000 in
theorem rendered_exact :
    lines.map renderRecordTokens = renderedLines := by
  simp only [lines, renderedLines, List.map_cons, List.map_nil,
    {render_rewrites}]

set_option maxRecDepth 100000 in
theorem raw_rows_canonical :
    records.map CSVRecord.rawRow =
      payloadLinks.map PhysicalTubePayloadLink.row := by
  rfl

set_option maxRecDepth 100000 in
theorem csv_indices_canonical :
    records.map CSVRecord.indices =
      payloadLinks.map PhysicalTubePayloadLink.indices := by
  rfl

set_option maxRecDepth 100000 in
theorem source_indices_canonical :
    payloadLinks.map PhysicalTubePayloadLink.sourceIndex = sourceIndices := by
  rfl

theorem correspondence :
    SourceRowsMatch lines
      (payloadLinks.map PhysicalTubePayloadLink.row)
      (payloadLinks.map PhysicalTubePayloadLink.indices) := by
  exact ⟨records, parsed_exact, raw_rows_canonical, csv_indices_canonical⟩

set_option maxRecDepth 100000 in
theorem exact_parse_render_projections :
    SourceRowsMatch lines
        (payloadLinks.map PhysicalTubePayloadLink.row)
        (payloadLinks.map PhysicalTubePayloadLink.indices) ∧
      lines.map renderRecordTokens = renderedLines ∧
      payloadLinks.map PhysicalTubePayloadLink.sourceIndex = sourceIndices := by
  exact ⟨correspondence, rendered_exact, source_indices_canonical⟩

theorem link_count : payloadLinks.length = {len(items)} := by
  rfl

set_option maxRecDepth 100000 in
theorem byte_count : recordBytes lines = {expected_bytes} := by
  rfl

end BryantVerification.Generated.SelectedPhysicalSourceChunks.{module_name(n, chunk)}
"""


def render_family(chunks: dict[int, list[tuple[int, int]]]) -> str:
    modules = [module_name(n, chunk)
               for n in DIMENSIONS for chunk, _count in chunks[n]]
    imports = "\n".join(
        "import BryantVerification.Generated.SelectedPhysicalSourceChunks."
        + name for name in modules)
    namespaces = [f"SelectedPhysicalSourceChunks.{name}" for name in modules]
    line_terms = [f"{ns}.lines" for ns in namespaces]
    link_terms = [f"{ns}.payloadLinks" for ns in namespaces]
    rendered_terms = [f"{ns}.renderedLines" for ns in namespaces]
    source_index_terms = [f"{ns}.sourceIndices" for ns in namespaces]

    matched = correspondence_expression([f"{ns}.correspondence" for ns in namespaces])

    correspondence_rows = append_expression([
        f"{ns}.payloadLinks.map PhysicalTubePayloadLink.row"
        for ns in namespaces])
    correspondence_indices = append_expression([
        f"{ns}.payloadLinks.map PhysicalTubePayloadLink.indices"
        for ns in namespaces])
    rendered_simp = ",\n    ".join(
        f"{ns}.rendered_exact" for ns in namespaces)
    source_simp = ",\n    ".join(
        f"{ns}.source_indices_canonical" for ns in namespaces)
    count_simp = ",\n    ".join(f"{ns}.link_count" for ns in namespaces)

    return f"""{imports}

/-! Exact CSV correspondences for all {EXPECTED_LINKS} selected physical records.
The routine gate builds `N3.Chunk000`. Building this module checks the full family. -/

namespace BryantVerification.Generated.SelectedPhysicalSourceFamily

open BryantVerification.MPFIKernel
open BryantVerification.MPFIKernel.MPFISource

set_option maxRecDepth 100000

def allLines : List (List String) :=
  {append_expression(line_terms)}

noncomputable def allPayloadLinks : List PhysicalTubePayloadLink :=
  {append_expression(link_terms)}

def allRenderedLines : List String :=
  {append_expression(rendered_terms)}

def allSourceIndices : List Nat :=
  {append_expression(source_index_terms)}

theorem all_correspondence :
    SourceRowsMatch allLines
      ({correspondence_rows})
      ({correspondence_indices}) := by
  exact {matched}

theorem all_rendered_exact :
    allLines.map renderRecordTokens = allRenderedLines := by
  simp only [allLines, allRenderedLines, List.map_append,
    {rendered_simp}]

theorem all_source_indices_canonical :
    allPayloadLinks.map PhysicalTubePayloadLink.sourceIndex =
      allSourceIndices := by
  simp only [allPayloadLinks, allSourceIndices, List.map_append,
    {source_simp}]

theorem total_link_count : allPayloadLinks.length = {EXPECTED_LINKS} := by
  simp only [allPayloadLinks, List.length_append,
    {count_simp}]

end BryantVerification.Generated.SelectedPhysicalSourceFamily
"""


def write_or_check(path: Path, content: str, check: bool) -> None:
    rendered = content.replace("\r\n", "\n")
    if check:
        if not path.is_file():
            raise ValueError(f"missing generated file: {path}")
        if path.read_text(encoding="utf-8") != rendered:
            raise ValueError(f"generated file differs: {path}")
        return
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
    parser.add_argument(
        "--output", type=Path,
        default=Path("BryantVerification/Generated/SelectedPhysicalSourceChunks"))
    parser.add_argument(
        "--family", type=Path,
        default=Path("BryantVerification/Generated/SelectedPhysicalSourceFamily.lean"))
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()

    root = args.root.resolve()
    csv_path = (root / args.csv).resolve()
    audit_path = (root / args.audit).resolve()
    rows, source_metadata = read_physical_source(csv_path)
    if source_metadata["gzip_sha256"] != EXPECTED_GZIP_SHA256:
        raise ValueError("unexpected authenticated gzip digest")
    if sha256(csv_path) != EXPECTED_GZIP_SHA256:
        raise ValueError("physical payload digest changed during generation")

    audit = json.loads(audit_path.read_text(encoding="utf-8"))
    if audit.get("schema") != 1 or not audit.get("all_tubes_positive"):
        raise ValueError("invariant-tube audit is not a schema-1 PASS")
    if audit.get("csv_sha256", "").lower() != EXPECTED_GZIP_SHA256:
        raise ValueError("invariant-tube audit does not name the fixed gzip")
    located = locate_records(csv_path, audit)

    chunks: dict[int, list[tuple[int, int]]] = {}
    expected_paths: set[Path] = set()
    selected_indices: list[int] = []
    for n in DIMENSIONS:
        grouped: dict[int, list[dict[str, Any]]] = defaultdict(list)
        for item in located[n]:
            grouped[int(item["recurrence_chunk"])].append(item)
            selected_indices.append(int(item["source_index"]))
        chunks[n] = []
        for chunk in sorted(grouped):
            items = grouped[chunk]
            chunks[n].append((chunk, len(items)))
            path = root / args.output / f"N{n}" / f"Chunk{chunk:03d}.lean"
            expected_paths.add(path.resolve())
            write_or_check(path, render_chunk(n, chunk, items, rows), args.check)

    if len(selected_indices) != EXPECTED_LINKS:
        raise ValueError(f"expected {EXPECTED_LINKS} selected records")
    if len(set(selected_indices)) != EXPECTED_LINKS:
        raise ValueError("selected physical source indices are not unique")

    output_root = (root / args.output).resolve()
    if output_root.is_dir():
        actual_paths = {path.resolve() for path in output_root.rglob("*.lean")}
        extras = actual_paths - expected_paths
        if extras:
            raise ValueError(
                "unexpected generated selected-source modules: "
                + ", ".join(str(path) for path in sorted(extras)))

    write_or_check(root / args.family, render_family(chunks), args.check)
    print(
        f"PASS: {EXPECTED_LINKS} selected physical CSV records, "
        f"{sum(len(value) for value in chunks.values())} bounded Lean modules, "
        "16-record representative N3/Chunk000, "
        f"gzip {source_metadata['gzip_sha256']}, "
        f"uncompressed {source_metadata['uncompressed_sha256']}")


if __name__ == "__main__":
    main()
