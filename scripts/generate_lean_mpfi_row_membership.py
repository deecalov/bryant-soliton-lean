#!/usr/bin/env python3
"""Generate structural membership lifts from RawRow chunks to ConcreteRows.

The proof follows the same `CertifiedRows.append` spine as the existing
generated aggregate.  It never unfolds a 512-row literal and therefore is a
lightweight alternative to normalising the complete 103,016-element list.
"""
from __future__ import annotations

import argparse
from pathlib import Path


CHUNKS = 202


def chunk(index: int) -> str:
    return f"BryantVerification.Generated.MPFIRowChunks.Chunk{index:03d}"


def boundary(index: int) -> str:
    return (
        "BryantVerification.Generated.MPFIRowChunks."
        f"boundary{index:03d}_{index + 1:03d}"
    )


def module_text() -> str:
    prefixes = [f"private abbrev p000 := {chunk(0)}.certified"]
    for index in range(1, CHUNKS):
        prefixes.append(
            f"private abbrev p{index:03d} :=\n"
            f"  (p{index - 1:03d}).append {chunk(index)}.certified "
            f"{boundary(index - 1)}"
        )

    prefix_sublists = [
        "private theorem p201_sublist_final : p201.rows <+ p201.rows :=\n"
        "  List.Sublist.refl _"
    ]
    for index in reversed(range(CHUNKS - 1)):
        prefix_sublists.append(
            f"private theorem p{index:03d}_sublist_final :\n"
            f"    p{index:03d}.rows <+ p201.rows :=\n"
            f"  (List.sublist_append_left p{index:03d}.rows "
            f"{chunk(index + 1)}.certified.rows).trans "
            f"p{index + 1:03d}_sublist_final"
        )

    chunk_sublists: list[str] = []
    theorems: list[str] = []
    for source in range(CHUNKS):
        if source == 0:
            initial = "(List.Sublist.refl _).trans p000_sublist_final"
        else:
            initial = (
                f"(List.sublist_append_right p{source - 1:03d}.rows "
                f"{chunk(source)}.certified.rows).trans "
                f"p{source:03d}_sublist_final"
            )
        chunk_sublists.append(
            f"private theorem chunk{source:03d}_sublist_final :\n"
            f"    {chunk(source)}.rows <+ p201.rows :=\n"
            f"  {initial}"
        )
        theorems.append(f"""theorem mem_concrete_of_mem_chunk{source:03d}
    (row : RawRow) (h : row ∈ {chunk(source)}.rows) :
    row ∈ ConcreteRows.rows := by
  have hfull : row ∈ p201.rows := chunk{source:03d}_sublist_final.mem h
  rw [fullRows_eq] at hfull
  exact hfull""")

    return f"""import BryantVerification.ConcreteMPFIRows

/-! Structural membership lifts for the 202 generated RawRow chunks. -/

namespace BryantVerification.MPFIKernel.MPFIRowMembership

open MPFIRowFormat
open scoped List

set_option maxRecDepth 100000

theorem mem_rows_append_left {{left right : CertifiedRows}}
    (boundary : Boundary left right) {{row : RawRow}}
    (h : row ∈ left.rows) : row ∈ (left.append right boundary).rows :=
  List.mem_append_left right.rows h

theorem mem_rows_append_right {{left right : CertifiedRows}}
    (boundary : Boundary left right) {{row : RawRow}}
    (h : row ∈ right.rows) : row ∈ (left.append right boundary).rows :=
  List.mem_append_right left.rows h

{chr(10).join(prefixes)}

theorem fullRows_eq : p201.rows = ConcreteRows.rows := by rfl

{chr(10).join(prefix_sublists)}

{chr(10).join(chunk_sublists)}

{chr(10).join(theorems)}

end BryantVerification.MPFIKernel.MPFIRowMembership
"""


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--target", type=Path, required=True)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    expected = module_text()
    if args.check:
        if not args.target.exists() or args.target.read_text(encoding="utf-8") != expected:
            raise SystemExit(f"stale generated file: {args.target}")
        print(f"PASS: {CHUNKS} structural membership lifts")
        return 0
    args.target.parent.mkdir(parents=True, exist_ok=True)
    if not args.target.exists() or args.target.read_text(encoding="utf-8") != expected:
        args.target.write_text(expected, encoding="utf-8", newline="\n")
    print(f"wrote {CHUNKS} structural membership lifts")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
