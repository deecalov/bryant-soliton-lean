#!/usr/bin/env python3
"""Generate rows that share one opaque n-dependent coefficient witness.

The selected primary rows must use the same tip/tail cell and the same n box.
One key module kernel-replays `loadCoefficients?` for the full and midpoint n
variables.  Every row module imports those two theorems, then independently
checks its coordinate-specific quintic jet, state, output, and centered range.
"""
from __future__ import annotations

import argparse
from pathlib import Path

import generate_shared_ssa_centered_prototype as prototype
import generate_shared_ssa_mass_primary as mass


def lean_coefficients(values) -> str:
    return "⟨" + ",\n    ".join(prototype.lean_ad2(value)
                              for value in values) + "⟩"


def reuse_key(row: dict[str, str]) -> tuple[str, ...]:
    chart = int(row["chart"])
    if chart == 0:
        side = "tip"
        coordinate_cell = row["coord_index"]
    elif chart == 2:
        side = "tail"
        coordinate_cell = row["coord_index"]
    else:
        raise ValueError("chart 1 needs a separate opaque blend continuation")
    return (side, row["n_index"], coordinate_cell,
            row["n_lo"], row["n_hi"])


def render_key_module(row: dict[str, str], evaluator, fixed,
                      key_namespace: str) -> tuple[str, object, object]:
    chart = int(row["chart"])
    tail = chart == 2
    ni = int(row["n_index"])
    ci = int(row["coord_index"])
    nlo = float.fromhex(row["n_lo"])
    nhi = float.fromhex(row["n_hi"])
    nm = 0.5 * (nlo + nhi)
    full_n = evaluator.Var(nlo, nhi, 0)
    midpoint_n = evaluator.Var(nm, nm, 0)
    full_coefficients = evaluator.coefficients(tail, ni, ci, full_n)
    midpoint_coefficients = evaluator.coefficients(tail, ni, ci, midpoint_n)
    prefix = f"MPFIFixedAtlas.NSlice{ni:03d}"
    side = "tail" if tail else "tip"
    cell_ref = f"{prefix}.{side}{ci:03d}"
    atlas_value = (f"⟨{prefix}.nKnotBits, none, some {cell_ref}⟩" if tail
                   else f"⟨{prefix}.nKnotBits, some {cell_ref}, none⟩")
    text = f"""import BryantVerification.MPFISharedSSACoefficientStage
import BryantVerification.Generated.MPFIFixedAtlas.NSlice{ni:03d}

/-!
# Shared coefficient witness `{reuse_key(row)}`

Both coefficient tuples are exact outputs of `loadCoefficients?`; coordinate
rows import these opaque theorems and never replay this stage themselves.
-/

namespace BryantVerification.Generated.MPFISharedSSACoefficientReuse.{key_namespace}

open BryantVerification.MPFIKernel.MPFIFixedCentered
open BryantVerification.Generated

set_option maxRecDepth 100000

def cell : SplineCellBits := {cell_ref}
def atlas : LocalAtlasBits := {atlas_value}
def fullN : AD2 := {prototype.lean_ad2(full_n)}
def midpointN : AD2 := {prototype.lean_ad2(midpoint_n)}

def fullCoefficients : QuinticCoefficients :=
  {lean_coefficients(full_coefficients)}

def midpointCoefficients : QuinticCoefficients :=
  {lean_coefficients(midpoint_coefficients)}

set_option maxRecDepth 1000000 in
set_option maxHeartbeats 0 in
theorem full_coefficients_fixed :
    loadCoefficients? atlas cell fullN = some fullCoefficients := by rfl

set_option maxRecDepth 1000000 in
set_option maxHeartbeats 0 in
theorem midpoint_coefficients_fixed :
    loadCoefficients? atlas cell midpointN = some midpointCoefficients := by rfl

end BryantVerification.Generated.MPFISharedSSACoefficientReuse.{key_namespace}
"""
    return text, full_coefficients, midpoint_coefficients


def state_replacement(alias: str, chart: int) -> str:
    state = "tailState" if chart == 2 else "tipState"
    return f"""theorem full_coefficients_fixed :
    loadCoefficients? input.atlas {alias}.cell fullN =
      some {alias}.fullCoefficients := by
  change loadCoefficients? {alias}.atlas {alias}.cell {alias}.fullN =
    some {alias}.fullCoefficients
  exact {alias}.full_coefficients_fixed

theorem midpoint_coefficients_fixed :
    loadCoefficients? input.atlas {alias}.cell midpointN =
      some {alias}.midpointCoefficients := by
  change loadCoefficients? {alias}.atlas {alias}.cell {alias}.midpointN =
    some {alias}.midpointCoefficients
  exact {alias}.midpoint_coefficients_fixed

theorem atlas_cell_fixed : input.atlas.{('tail' if chart == 2 else 'tip')} =
    some {alias}.cell := by rfl

set_option maxRecDepth 1000000 in
set_option maxHeartbeats 0 in
theorem full_state_continuation_fixed :
    {state}FromCoefficients? {alias}.cell {alias}.fullCoefficients
      fullN fullCoordinate = some fullState := by rfl

set_option maxRecDepth 1000000 in
set_option maxHeartbeats 0 in
theorem midpoint_state_continuation_fixed :
    {state}FromCoefficients? {alias}.cell {alias}.midpointCoefficients
      midpointN midpointCoordinate = some midpointState := by rfl

theorem full_state_fixed :
    {state}? input.atlas fullN fullCoordinate = some fullState := by
  rw [{state}_eq_from_coefficients atlas_cell_fixed full_coefficients_fixed]
  exact full_state_continuation_fixed

theorem midpoint_state_fixed :
    {state}? input.atlas midpointN midpointCoordinate = some midpointState := by
  rw [{state}_eq_from_coefficients atlas_cell_fixed midpoint_coefficients_fixed]
  exact midpoint_state_continuation_fixed

"""


def render_row(source: Path, atlas_path: Path, row: dict[str, str],
               index: int, key_module: str, key_namespace: str) -> str:
    namespace = f"CoefficientReuse.{mass.row_stem(index)}"
    content = prototype.render(source, atlas_path, index, namespace)
    content = f"import {key_module}\n" + content
    content = content.replace(
        "open BryantVerification.MPFIKernel.MPFISharedSSAReplay\n",
        "open BryantVerification.MPFIKernel.MPFISharedSSAReplay\n"
        "open BryantVerification.MPFIKernel.MPFISharedSSACoefficientStage\n",
        1,
    )
    content = content.replace(
        "# Shared-SSA centered replay prototype for global row",
        "# Shared-coefficient production replay for global row",
        1,
    )
    alias = ("BryantVerification.Generated."
             f"MPFISharedSSACoefficientReuse.{key_namespace}")
    replacement = state_replacement(alias, int(row["chart"]))
    start_marker = ("set_option maxRecDepth 1000000 in\n"
                    "set_option maxHeartbeats 0 in\n"
                    "theorem full_state_fixed :")
    end_marker = ("set_option maxRecDepth 1000000 in\n"
                  "set_option maxHeartbeats 0 in\n"
                  "theorem full_output_continuation_fixed :")
    start = content.index(start_marker)
    end = content.index(end_marker, start)
    return content[:start] + replacement + content[end:]


def render_aggregate(row_modules: list[str], indices: list[int],
                     namespace: str) -> str:
    imports = "\n".join(f"import {module}" for module in row_modules)
    aliases = [
        "BryantVerification.Generated.MPFISharedSSA.CoefficientReuse."
        + mass.row_stem(index) for index in indices
    ]
    terms = [f"replayFitsB {alias}.input = true" for alias in aliases]
    proofs = [f"{alias}.replay_fits" for alias in aliases]
    return f"""{imports}

namespace BryantVerification.Generated.MPFISharedSSACoefficientReuse.{namespace}

open BryantVerification.MPFIKernel.MPFIFixedCentered

def coveredRows : List Nat := [{', '.join(map(str, indices))}]
theorem covered_rows_count : coveredRows.length = {len(indices)} := by rfl

theorem all_primary_replays_fit :
    {mass.conjunction(terms)} := by
  exact {mass.conjunction_proof(proofs)}

end BryantVerification.Generated.MPFISharedSSACoefficientReuse.{namespace}
"""


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--source", type=Path,
                        default=Path("external/mpfi_box_certificate.csv.gz"))
    parser.add_argument("--atlas", type=Path, default=Path(
        "external/mpfi_reproducer/results/atlas_data.bin"))
    parser.add_argument("--indices", type=int, nargs="+", required=True)
    parser.add_argument("--key-output", type=Path, required=True)
    parser.add_argument("--key-module", required=True)
    parser.add_argument("--key-namespace", required=True)
    parser.add_argument("--row-output-dir", type=Path, required=True)
    parser.add_argument("--row-module-prefix", required=True)
    parser.add_argument("--aggregate", type=Path, required=True)
    parser.add_argument("--aggregate-namespace", default="Pair")
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()

    rows = mass.load_rows(args.source)
    chosen = [rows[index] for index in args.indices]
    keys = {reuse_key(row) for row in chosen}
    if len(keys) != 1:
        raise ValueError(f"selected rows do not share one coefficient key: {keys}")
    fixed = prototype.Fixed(96)
    evaluator = prototype.Evaluator(fixed, args.atlas)
    key_content, full_coefficients, midpoint_coefficients = render_key_module(
        chosen[0], evaluator, fixed, args.key_namespace)
    with mass.RenderCache(args.source, args.atlas, rows):
        row_contents = [
            render_row(args.source, args.atlas, row, index,
                       args.key_module, args.key_namespace)
            for index, row in zip(args.indices, chosen)
        ]
    row_modules = [
        f"{args.row_module_prefix}.{mass.row_stem(index)}"
        for index in args.indices
    ]
    generated = {args.key_output: key_content, args.aggregate:
                 render_aggregate(row_modules, args.indices,
                                  args.aggregate_namespace)}
    generated.update({
        args.row_output_dir / f"{mass.row_stem(index)}.lean": content
        for index, content in zip(args.indices, row_contents)
    })

    if args.check:
        expected_rows = {path.resolve() for path in generated
                         if path.parent.resolve() ==
                         args.row_output_dir.resolve()}
        actual_rows = {path.resolve()
                       for path in args.row_output_dir.glob("*.lean")}
        extras = sorted(actual_rows - expected_rows)
        if extras:
            raise SystemExit(f"stale generated row modules: {extras[:10]!r}")
        for path, expected in generated.items():
            if not path.exists() or path.read_text(encoding="utf-8") != expected:
                raise SystemExit(f"stale generated file: {path}")
        print(f"PASS: shared coefficient key {next(iter(keys))}; "
              f"rows={args.indices}")
        return 0

    for path, content in generated.items():
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8", newline="\n")
    print(f"wrote one coefficient key, {len(args.indices)} rows, one aggregate")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
