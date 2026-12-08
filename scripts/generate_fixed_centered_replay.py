#!/usr/bin/env python3
"""Generate transparent fixed-dyadic centered-AD2 replay chunks.

The generated Lean input retains the existing `RawRow` by position and emits
the exact binary64 words for every spline coefficient used at that row's
recorded cell address.  The kernel then recomputes the centered range; no
precomputed centered endpoint is embedded in the generated theorem.

The first version deliberately keeps each row self-contained.  This makes a
representative chunk easy to audit and benchmark before choosing a deduped
all-atlas layout for the full 103016-row build.
"""
from __future__ import annotations

import argparse
import csv
import gzip
import math
import struct
import sys
from pathlib import Path

from audit_fixed_centered_boundaries import boundary_record, candidate_cases


EXPECTED_MAGIC = b"BMSPLN01"
EXPECTED_COUNTS = (409, 35, 51, 332_928, 489_600)
ROW_CHUNK_SIZE = 512


def bits(value: float) -> int:
    if not math.isfinite(value):
        raise ValueError("non-finite binary64")
    return struct.unpack("<Q", struct.pack("<d", value))[0]


def midpoint_bits(lower: str, upper: str) -> int:
    return bits(0.5 * (float.fromhex(lower) + float.fromhex(upper)))


class Atlas:
    def __init__(self, path: Path):
        payload = path.read_bytes()
        if payload[:8] != EXPECTED_MAGIC:
            raise ValueError("bad atlas magic")
        counts = struct.unpack_from("<5Q", payload, 8)
        if counts != EXPECTED_COUNTS:
            raise ValueError(f"bad atlas dimensions: {counts!r}")
        offset = 48
        arrays: list[tuple[int, ...]] = []
        for count in counts:
            arrays.append(struct.unpack_from(f"<{count}Q", payload, offset))
            offset += 8 * count
        if offset != len(payload):
            raise ValueError("trailing atlas bytes")
        self.n, self.x, self.z, self.ct, self.cq = arrays
        self.nk = tuple(struct.unpack("<d", struct.pack("<Q", word))[0]
                        for word in self.n)
        self.xk = tuple(struct.unpack("<d", struct.pack("<Q", word))[0]
                        for word in self.x)
        self.zk = tuple(struct.unpack("<d", struct.pack("<Q", word))[0]
                        for word in self.z)

    def coefficients(self, tail: bool, ni: int, ci: int) -> list[int]:
        stride = len(self.z) - 1 if tail else len(self.x) - 1
        table = self.cq if tail else self.ct
        return [
            table[((a * (len(self.n) - 1) + ni) * 6 + k) * stride + ci]
            for a in range(4) for k in range(6)
        ]

    def cell(self, tail: bool, ni: int, ci: int) -> str:
        knots = self.z if tail else self.x
        words = ", ".join(str(word) for word in self.coefficients(tail, ni, ci))
        return f"⟨{knots[ci]}, [{words}]⟩"


def load_rows(path: Path) -> list[dict[str, str]]:
    opener = gzip.open if path.suffix == ".gz" else open
    with opener(path, "rt", encoding="ascii", newline="") as handle:
        return list(csv.DictReader(handle))


def render_input(atlas: Atlas, index: int, row: dict[str, str]) -> str:
    chart = int(row["chart"])
    ni = int(row["n_index"])
    ci = int(row["coord_index"])
    ci2_raw = int(row["coord_index_2"])
    ci2 = None if ci2_raw < 0 else ci2_raw
    tip = atlas.cell(False, ni, ci) if chart in (0, 1) else None
    tail_index = ci if chart == 2 else ci2
    tail = atlas.cell(True, ni, tail_index) if tail_index is not None else None
    tip_text = "none" if tip is None else f"some {tip}"
    tail_text = "none" if tail is None else f"some {tail}"
    second_text = "none" if ci2 is None else f"some {ci2}"
    source_chunk, source_offset = divmod(index, ROW_CHUNK_SIZE)
    row_ref = (
        f"MPFIRowChunks.Chunk{source_chunk:03d}.rows.get "
        f"⟨{source_offset}, by decide⟩"
    )
    nm = midpoint_bits(row["n_lo"], row["n_hi"])
    cm = midpoint_bits(row["coord_lo"], row["coord_hi"])
    return f"""{{
    row := {row_ref}
    address := ⟨{ni}, {ci}, {second_text}⟩
    nMidpointBits := {nm}
    coordinateMidpointBits := {cm}
    atlas := ⟨{atlas.n[ni]}, {tip_text}, {tail_text}⟩
  }}"""


def render_module(atlas: Atlas, rows: list[dict[str, str]], start: int,
                  count: int, namespace: str) -> str:
    chosen = rows[start:start + count]
    chunks = sorted({index // ROW_CHUNK_SIZE
                     for index in range(start, start + len(chosen))})
    imports = ["import BryantVerification.MPFIFixedCenteredCore"] + [
        f"import BryantVerification.Generated.MPFIRowChunks.Chunk{i:03d}"
        for i in chunks
    ]
    entries = ",\n  ".join(
        render_input(atlas, start + offset, row)
        for offset, row in enumerate(chosen)
    )
    return f"""{chr(10).join(imports)}

/-! Generated fixed-dyadic centered replay, source rows {start}..{start + len(chosen) - 1}. -/

namespace BryantVerification.Generated.MPFIFixedCentered.{namespace}

open BryantVerification.MPFIKernel.MPFIFixedCentered

set_option maxRecDepth 100000 in
abbrev inputs : List ReplayInput := [
  {entries}
]

def allFitB : Bool := inputs.all replayFitsB

set_option maxRecDepth 1000000 in
set_option maxHeartbeats 0 in
theorem all_fit : allFitB = true := by rfl

end BryantVerification.Generated.MPFIFixedCentered.{namespace}
"""


def render_atlas_slice(atlas: Atlas, ni: int) -> str:
    tip_cells = "\n\n".join(
        f"def tip{ci:03d} : SplineCellBits := {atlas.cell(False, ni, ci)}"
        for ci in range(len(atlas.x) - 1)
    )
    tail_cells = "\n\n".join(
        f"def tail{ci:03d} : SplineCellBits := {atlas.cell(True, ni, ci)}"
        for ci in range(len(atlas.z) - 1)
    )
    return f"""import BryantVerification.MPFIFixedCenteredCore

/-! Generated complete coefficient slice for n-cell {ni}. -/

namespace BryantVerification.Generated.MPFIFixedAtlas.NSlice{ni:03d}

open BryantVerification.MPFIKernel.MPFIFixedCentered

abbrev nKnotBits : Nat := {atlas.n[ni]}

{tip_cells}

{tail_cells}

end BryantVerification.Generated.MPFIFixedAtlas.NSlice{ni:03d}
"""


def render_input_ref(index: int, row: dict[str, str]) -> str:
    chart = int(row["chart"])
    ni = int(row["n_index"])
    ci = int(row["coord_index"])
    ci2_raw = int(row["coord_index_2"])
    ci2 = None if ci2_raw < 0 else ci2_raw
    prefix = f"MPFIFixedAtlas.NSlice{ni:03d}"
    tip_text = f"some {prefix}.tip{ci:03d}" if chart in (0, 1) else "none"
    tail_index = ci if chart == 2 else ci2
    tail_text = (f"some {prefix}.tail{tail_index:03d}"
                 if tail_index is not None else "none")
    second_text = "none" if ci2 is None else f"some {ci2}"
    source_chunk, source_offset = divmod(index, ROW_CHUNK_SIZE)
    row_ref = (
        f"MPFIRowChunks.Chunk{source_chunk:03d}.rows.get "
        f"⟨{source_offset}, by decide⟩"
    )
    nm = midpoint_bits(row["n_lo"], row["n_hi"])
    cm = midpoint_bits(row["coord_lo"], row["coord_hi"])
    return f"""{{
    row := {row_ref}
    address := ⟨{ni}, {ci}, {second_text}⟩
    nMidpointBits := {nm}
    coordinateMidpointBits := {cm}
    atlas := ⟨{prefix}.nKnotBits, {tip_text}, {tail_text}⟩
  }}"""


def render_replay_chunk(rows: list[dict[str, str]], chunk_index: int) -> str:
    start = chunk_index * ROW_CHUNK_SIZE
    chosen = rows[start:start + ROW_CHUNK_SIZE]
    n_indices = sorted({int(row["n_index"]) for row in chosen})
    imports = ["import BryantVerification.MPFIFixedCenteredCore",
               f"import BryantVerification.Generated.MPFIRowChunks.Chunk{chunk_index:03d}"]
    imports.extend(
        f"import BryantVerification.Generated.MPFIFixedAtlas.NSlice{ni:03d}"
        for ni in n_indices
    )
    entries = ",\n  ".join(
        render_input_ref(start + offset, row)
        for offset, row in enumerate(chosen)
    )
    return f"""{chr(10).join(imports)}

/-! Generated fixed-dyadic centered replay chunk {chunk_index:03d}. -/

namespace BryantVerification.Generated.MPFIFixedCenteredChunks.Chunk{chunk_index:03d}

open BryantVerification.MPFIKernel.MPFIFixedCentered
open BryantVerification.Generated

set_option maxRecDepth 100000 in
abbrev inputs : List ReplayInput := [
  {entries}
]

def allFitB : Bool := inputs.all replayFitsB

set_option maxRecDepth 1000000 in
set_option maxHeartbeats 0 in
theorem all_fit : allFitB = true := by rfl

end BryantVerification.Generated.MPFIFixedCenteredChunks.Chunk{chunk_index:03d}
"""


def render_boundary_input(index: int, row: dict[str, str],
                          target: tuple[int, int, int],
                          domain_words: tuple[int, int, int, int, int, int]) -> str:
    chart = int(row["chart"])
    ni, ci, ci2 = target
    prefix = f"MPFIFixedAtlas.NSlice{ni:03d}"
    tip_text = f"some {prefix}.tip{ci:03d}" if chart in (0, 1) else "none"
    tail_index = ci if chart == 2 else ci2
    tail_text = (f"some {prefix}.tail{tail_index:03d}"
                 if tail_index >= 0 else "none")
    second_text = "none" if ci2 < 0 else f"some {ci2}"
    source_chunk, source_offset = divmod(index, ROW_CHUNK_SIZE)
    row_ref = (
        f"MPFIRowChunks.Chunk{source_chunk:03d}.rows.get "
        f"⟨{source_offset}, by decide⟩"
    )
    original_nm = midpoint_bits(row["n_lo"], row["n_hi"])
    original_cm = midpoint_bits(row["coord_lo"], row["coord_hi"])
    domain = ", ".join(str(word) for word in domain_words)
    return f"""⟨{{
      row := {row_ref}
      address := ⟨{ni}, {ci}, {second_text}⟩
      nMidpointBits := {original_nm}
      coordinateMidpointBits := {original_cm}
      atlas := ⟨{prefix}.nKnotBits, {tip_text}, {tail_text}⟩
    }}, ⟨{domain}⟩⟩"""


def render_boundary_chunk(atlas: Atlas, rows: list[dict[str, str]],
                          chunk_index: int) -> str:
    start = chunk_index * ROW_CHUNK_SIZE
    chosen = rows[start:start + ROW_CHUNK_SIZE]
    records = []
    n_indices: set[int] = set()
    for offset, row in enumerate(chosen):
        index = start + offset
        for target, nbounds, cbounds in candidate_cases(atlas, row):
            _, _, words = boundary_record(index, target, nbounds, cbounds)
            records.append(render_boundary_input(index, row, target, words))
            n_indices.add(target[0])
    imports = ["import BryantVerification.MPFIFixedCenteredCore",
               f"import BryantVerification.Generated.MPFIRowChunks.Chunk{chunk_index:03d}"]
    imports.extend(
        f"import BryantVerification.Generated.MPFIFixedAtlas.NSlice{ni:03d}"
        for ni in sorted(n_indices)
    )
    entries = ",\n  ".join(records)
    return f"""{chr(10).join(imports)}

/-! Generated right-cell/halo boundary replay chunk {chunk_index:03d}. -/

namespace BryantVerification.Generated.MPFIFixedBoundaryChunks.Chunk{chunk_index:03d}

open BryantVerification.MPFIKernel.MPFIFixedCentered
open BryantVerification.Generated

set_option maxRecDepth 100000 in
abbrev inputs : List BoundaryReplayInput := [
  {entries}
]

def allFitB : Bool := inputs.all boundaryReplayFitsB

set_option maxRecDepth 1000000 in
set_option maxHeartbeats 0 in
theorem all_fit : allFitB = true := by rfl

end BryantVerification.Generated.MPFIFixedBoundaryChunks.Chunk{chunk_index:03d}
"""


def all_generated(atlas: Atlas, rows: list[dict[str, str]], atlas_dir: Path,
                  chunk_dir: Path, boundary_dir: Path | None) -> dict[Path, str]:
    result = {
        atlas_dir / f"NSlice{ni:03d}.lean": render_atlas_slice(atlas, ni)
        for ni in range(len(atlas.n) - 1)
    }
    chunk_count = (len(rows) + ROW_CHUNK_SIZE - 1) // ROW_CHUNK_SIZE
    result.update({
        chunk_dir / f"Chunk{chunk_index:03d}.lean":
            render_replay_chunk(rows, chunk_index)
        for chunk_index in range(chunk_count)
    })
    if boundary_dir is not None:
        result.update({
            boundary_dir / f"Chunk{chunk_index:03d}.lean":
                render_boundary_chunk(atlas, rows, chunk_index)
            for chunk_index in range(chunk_count)
        })
    return result


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--source", type=Path,
                        default=Path("external/mpfi_box_certificate.csv.gz"))
    parser.add_argument("--atlas", type=Path,
                        default=Path("external/mpfi_reproducer/results/atlas_data.bin"))
    parser.add_argument("--start", type=int, default=0)
    parser.add_argument("--count", type=int, default=8)
    parser.add_argument("--namespace", default="Representative")
    parser.add_argument("--target", type=Path)
    parser.add_argument("--all-atlas-dir", type=Path)
    parser.add_argument("--all-chunk-dir", type=Path)
    parser.add_argument("--boundary-dir", type=Path)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    rows = load_rows(args.source)
    if args.start < 0 or args.count <= 0 or args.start + args.count > len(rows):
        raise ValueError("invalid row slice")
    atlas = Atlas(args.atlas)
    if (args.all_atlas_dir is None) != (args.all_chunk_dir is None):
        raise ValueError("both --all-atlas-dir and --all-chunk-dir are required")
    if args.all_atlas_dir is not None:
        generated = all_generated(atlas, rows, args.all_atlas_dir,
                                  args.all_chunk_dir, args.boundary_dir)
        if args.check:
            expected_paths = {path.resolve() for path in generated}
            actual_paths = {
                path.resolve()
                for directory in (args.all_atlas_dir, args.all_chunk_dir,
                                  args.boundary_dir)
                if directory is not None
                for path in directory.glob("*.lean")
            }
            extras = sorted(actual_paths - expected_paths)
            if extras:
                raise SystemExit(f"stale generated paths: {extras[:10]!r}")
            for path, expected in generated.items():
                if not path.exists() or path.read_text(encoding="utf-8") != expected:
                    raise SystemExit(f"stale generated file: {path}")
            print(f"PASS: {len(rows)} rows, {len(generated)} generated modules")
            return 0
        for path, content in generated.items():
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(content, encoding="utf-8", newline="\n")
        total_bytes = sum(len(content.encode("utf-8"))
                          for content in generated.values())
        print(f"wrote {len(generated)} modules for {len(rows)} rows "
              f"({total_bytes} bytes)")
        return 0
    content = render_module(atlas, rows, args.start, args.count, args.namespace)
    if args.target is None:
        if args.check:
            parser.error("--check requires --target or both full-output directories")
        # Do not let the Windows locale code page corrupt Lean Unicode.
        sys.stdout.buffer.write(content.encode("utf-8"))
    else:
        if args.check:
            if (not args.target.exists() or
                    args.target.read_text(encoding="utf-8") != content):
                raise SystemExit(f"stale generated file: {args.target}")
            print(f"PASS: generated file is current: {args.target}")
            return 0
        args.target.parent.mkdir(parents=True, exist_ok=True)
        args.target.write_text(content, encoding="utf-8", newline="\n")
        print(f"wrote {args.target} ({args.count} rows)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
