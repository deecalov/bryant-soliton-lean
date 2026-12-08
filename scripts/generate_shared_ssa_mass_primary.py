#!/usr/bin/env python3
"""Generate resource-bounded production chunks of shared-SSA primary replay.

Each row is emitted as its own Lean module.  A chunk module imports the row
modules and combines their already opaque ``replay_fits`` theorems, so neither
Lake nor the kernel has to normalize several fixed-AD2 evaluators in one proof
term.  This is the production scaling boundary: row modules can be built in
separate sequential processes and chunk modules are cheap.

For overlap rows, both chart states, interpolation weights, derivatives and
the six output intervals have separate kernel-checked stage equalities.
"""
from __future__ import annotations

import argparse
import csv
import gzip
from pathlib import Path

import generate_shared_ssa_centered_prototype as prototype


def load_rows(path: Path) -> list[dict[str, str]]:
    opener = gzip.open if path.suffix == ".gz" else open
    with opener(path, "rt", encoding="ascii", newline="") as handle:
        return list(csv.DictReader(handle))


class RenderCache:
    """Avoid re-reading the full CSV and atlas for every generated row."""

    def __init__(self, source: Path, atlas_path: Path,
                 rows: list[dict[str, str]]) -> None:
        self.source = source.resolve()
        self.atlas_path = atlas_path.resolve()
        self.rows = rows
        self.original_load_row = prototype.load_row
        self.original_atlas = prototype.Atlas
        self.original_evaluator = prototype.Evaluator
        self.atlas = self.original_atlas(atlas_path)
        self.evaluator_base = self.original_evaluator(
            prototype.Fixed(96), atlas_path)

    def load_row(self, path: Path, index: int) -> dict[str, str]:
        if path.resolve() != self.source:
            raise ValueError(f"unexpected row source: {path}")
        return self.rows[index]

    def atlas_factory(self, path: Path):
        if path.resolve() != self.atlas_path:
            raise ValueError(f"unexpected atlas source: {path}")
        return self.atlas

    def evaluator_factory(self, fixed, path: Path):
        if path.resolve() != self.atlas_path:
            raise ValueError(f"unexpected atlas source: {path}")
        # Evaluator's large tables are immutable tuples.  Reuse them while
        # retaining the per-render Fixed instance expected by the renderer.
        value = object.__new__(self.original_evaluator)
        value.f = fixed
        value.counts = self.evaluator_base.counts
        value.nk = self.evaluator_base.nk
        value.xk = self.evaluator_base.xk
        value.zk = self.evaluator_base.zk
        value.ct = self.evaluator_base.ct
        value.cq = self.evaluator_base.cq
        value.zero = fixed.point(0.0)
        value.one = fixed.point(1.0)
        return value

    def __enter__(self):
        prototype.load_row = self.load_row
        prototype.Atlas = self.atlas_factory
        prototype.Evaluator = self.evaluator_factory
        return self

    def __exit__(self, exc_type, exc_value, traceback) -> None:
        prototype.load_row = self.original_load_row
        prototype.Atlas = self.original_atlas
        prototype.Evaluator = self.original_evaluator


def row_stem(index: int) -> str:
    return f"Row{index:06d}"


def row_module(module_prefix: str, index: int) -> str:
    return f"{module_prefix}.{row_stem(index)}"


def row_namespace(index: int) -> str:
    return f"MassPrimary.{row_stem(index)}"


def render_row(source: Path, atlas: Path, index: int, check_atlas: bool = False,
               semantic: bool = False) -> str:
    content = prototype.render(
        source, atlas, index, row_namespace(index), check_atlas=check_atlas, semantic=semantic)
    return content.replace(
        "# Shared-SSA centered replay prototype for global row",
        "# Production shared-SSA centered replay for global row",
        1,
    )


def conjunction(terms: list[str]) -> str:
    if not terms:
        return "True"
    if len(terms) == 1:
        return terms[0]
    if len(terms) > 32:
        middle = len(terms) // 2
        return f"({conjunction(terms[:middle])}) ∧\n    ({conjunction(terms[middle:])})"
    return terms[0] + " ∧\n    " + conjunction(terms[1:])


def conjunction_proof(theorems: list[str]) -> str:
    if not theorems:
        return "True.intro"
    if len(theorems) == 1:
        return theorems[0]
    if len(theorems) > 32:
        middle = len(theorems) // 2
        return f"⟨{conjunction_proof(theorems[:middle])}, {conjunction_proof(theorems[middle:])}⟩"
    return f"⟨{theorems[0]}, {conjunction_proof(theorems[1:])}⟩"


def render_aggregate(module_prefix: str, indices: list[int],
                     namespace: str) -> str:
    imports = "\n".join(
        f"import {row_module(module_prefix, index)}" for index in indices)
    aliases = [
        f"BryantVerification.Generated.MPFISharedSSA.MassPrimary.{row_stem(index)}"
        for index in indices
    ]
    terms = [f"replayFitsB {alias}.input = true" for alias in aliases]
    proofs = [f"{alias}.replay_fits" for alias in aliases]
    index_text = ", ".join(str(index) for index in indices)
    count = len(indices)
    return f"""{imports}

/-!
# Resource-bounded primary replay production chunk

Every conjunct below is the exact fixed-p96 `replay?`/fit theorem from one
independently compilable row module.  The aggregate performs no arithmetic
normalization and therefore preserves the per-row resource ceiling.
-/

namespace BryantVerification.Generated.MPFISharedSSAMassPrimary.{namespace}

open BryantVerification.MPFIKernel.MPFIFixedCentered

def coveredRows : List Nat := [{index_text}]

theorem covered_rows_count : coveredRows.length = {count} := by rfl

theorem all_primary_replays_fit :
    {conjunction(terms)} := by
  exact {conjunction_proof(proofs)}

end BryantVerification.Generated.MPFISharedSSAMassPrimary.{namespace}
"""


def expected_files(source: Path, atlas: Path, rows: list[dict[str, str]],
                   start: int, count: int, output_dir: Path,
                   aggregate: Path, module_prefix: str,
                   namespace: str, check_atlas: bool = False, semantic: bool = False) -> dict[Path, str]:
    indices = list(range(start, start + count))
    unsupported = [index for index in indices
                   if int(rows[index]["chart"]) not in (0, 1, 2)]
    if unsupported:
        first = unsupported[0]
        raise ValueError(
            f"chart {rows[first]['chart']} at row {first} is not supported; "
            "mass generator refuses to weaken the replay obligation")
    with RenderCache(source, atlas, rows):
        result = {
            output_dir / f"{row_stem(index)}.lean":
                render_row(source, atlas, index, check_atlas, semantic)
            for index in indices
        }
    result[aggregate] = render_aggregate(
        module_prefix, indices, namespace)
    return result


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--source", type=Path,
                        default=Path("external/mpfi_box_certificate.csv.gz"))
    parser.add_argument("--atlas", type=Path, default=Path(
        "external/mpfi_reproducer/results/atlas_data.bin"))
    parser.add_argument("--start", type=int, default=0)
    parser.add_argument("--count", type=int, default=4)
    parser.add_argument("--output-dir", type=Path, required=True)
    parser.add_argument("--aggregate", type=Path, required=True)
    parser.add_argument("--module-prefix", required=True)
    parser.add_argument("--namespace", default="Chunk000")
    parser.add_argument("--check-atlas", action="store_true",
                        help="include the exact frozen atlas attachment for each row")
    parser.add_argument("--semantic", action="store_true",
                        help="also prove all six real bounds on each primary rectangle")
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()

    rows = load_rows(args.source)
    if args.start < 0 or args.count <= 0 or args.start + args.count > len(rows):
        raise ValueError("invalid row slice")
    generated = expected_files(
        args.source, args.atlas, rows, args.start, args.count,
        args.output_dir, args.aggregate, args.module_prefix, args.namespace, args.check_atlas, args.semantic)

    if args.check:
        expected_paths = {path.resolve() for path in generated}
        actual_paths = {path.resolve() for path in args.output_dir.glob("*.lean")}
        extras = sorted(actual_paths - expected_paths)
        if extras:
            raise SystemExit(f"stale generated row modules: {extras[:10]!r}")
        for path, expected in generated.items():
            if not path.exists() or path.read_text(encoding="utf-8") != expected:
                raise SystemExit(f"stale generated file: {path}")
        charts = {int(rows[index]["chart"])
                  for index in range(args.start, args.start + args.count)}
        print(f"PASS: {args.count} primary rows are current; charts={sorted(charts)}")
        return 0

    for path, content in generated.items():
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8", newline="\n")
    total_bytes = sum(len(content.encode("utf-8"))
                      for content in generated.values())
    print(f"wrote {args.count} row modules plus aggregate "
          f"({total_bytes} bytes)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
