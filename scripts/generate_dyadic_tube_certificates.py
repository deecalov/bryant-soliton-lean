#!/usr/bin/env python3
"""Generate the chunked dyadic certificate family for all tube cells.

For every away-tip cell of the four invariant-tube paths this generator
emits, into 16-cell chunk modules aligned with the existing
`InvariantTubeRecurrenceChunks`, the complete kernel obligations of one
`ScalarAtlasCellData` witness:

* the `DyadicPayload` slice of the cell's spline piece (shared inside a
  chunk when consecutive cells reuse a piece);
* three `dCenteredFitsB ... = true` theorems (`h`, `hXi`, `invariantError`),
  proven by `rfl`, whose kernel reduction performs the fixed-point interval
  evaluations;
* the assembled witness `scalarAtlasCellData_of_direct`/`_of_tail`, whose
  numeric bindings are discharged by `norm_num`.

The four cells with `xiLower = 0` (one per dimension) are excluded: they
belong to the tip-gluing step, not to the away-tip chain.

Every Boolean is verified by the exact Python mirror before emission, so a
generated chunk cannot contain a certificate the kernel would reduce to
`false`.  The mirror, the trees, and the fixed-point arithmetic are shared
with `generate_dyadic_cell_probe.py`.
"""
from __future__ import annotations

import argparse
import sys
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

from preflight_scalar_1d_certificates import (  # noqa: E402
    Payload, tip_observables, blend_observables, tail_observables,
    DEFAULT_ATLAS, DEFAULT_SOURCE)
from generate_dyadic_cell_probe import (  # noqa: E402
    PRECISION, SCALE, as_dyadic, centered_fits, pair)
from estimate_fixed_dimension_tube_scope import (  # noqa: E402
    DIMENSIONS, load_paths, dyadic)

CHUNK_SIZE = 16
DEFAULT_OUTPUT = ROOT / "BryantVerification" / "Generated" / \
    "DyadicTubeWitnessChunks"

NORM_DEFS = ("DyadicCentered.scaledReal, DyadicCentered.dyadicReal, "
             "MPFICompactCertificate.denominator, MPFICompactCertificate.toRat, "
             "RatInterval.Contains, MPFIFixedCentered.scale, "
             "MPFIFixedCentered.scaleNat, MPFIFixedCentered.precision")


def payload_name(chart: int, n_cell: int, c_cell: int, c_cell2: int) -> str:
    if chart == 1:
        return f"payloadB{n_cell}c{c_cell}z{c_cell2}"
    return f"payload{'TZ'[chart == 2]}{n_cell}c{c_cell}"


def emit_payload(payload: Payload, chart: int, n_cell: int, c_cell: int,
                 c_cell2: int) -> str:
    name = payload_name(chart, n_cell, c_cell, c_cell2)
    tip_cell = c_cell if chart != 2 else 0
    tail_cell = c_cell2 if chart == 1 else c_cell
    lines = [f"def {name}Tip : Nat → Nat → Nat → Nat → Int × Nat"]
    for alpha in range(4):
        for k in range(6):
            value = payload.coefficient(False, alpha, n_cell, k, tip_cell)
            lines.append(f"  | {alpha}, _, {k}, _ => {pair(value)}")
    lines.append("  | _, _, _, _ => (0, 0)")
    lines.append(f"def {name}Tail : Nat → Nat → Nat → Nat → Int × Nat")
    for alpha in range(4):
        for k in range(6):
            value = payload.coefficient(True, alpha, n_cell, k, tail_cell)
            lines.append(f"  | {alpha}, _, {k}, _ => {pair(value)}")
    lines.append("  | _, _, _, _ => (0, 0)")
    lines.append(f"def {name} : DyadicPayload where")
    lines.append(f"  nKnot := fun _ => {pair(payload.n_knot(n_cell))}")
    lines.append(
        f"  tipKnot := fun _ => {pair(payload.coord_knot(False, tip_cell))}")
    lines.append(
        f"  tailKnot := fun _ => {pair(payload.coord_knot(True, tail_cell))}")
    lines.append(f"  tipCoefficient := {name}Tip")
    lines.append(f"  tailCoefficient := {name}Tail")
    return "\n".join(lines)


def observables_term(chart: int, n_cell: int, c_cell: int,
                     c_cell2: int) -> str:
    name = payload_name(chart, n_cell, c_cell, c_cell2)
    if chart == 0:
        return f"dTipObservables {name} {n_cell} {c_cell}"
    if chart == 1:
        return f"dBlendObservables {name} {n_cell} {c_cell} {c_cell2}"
    return f"dTailObservables {name} {n_cell} {c_cell}"


def identity_terms(chart: int, n_cell: int, c_cell: int, c_cell2: int
                   ) -> tuple[str, str]:
    name = payload_name(chart, n_cell, c_cell, c_cell2)
    if chart == 0:
        deriv = f"fun x => dTipObservables_dCoord_h_eval {name} " \
            f"{n_cell} {c_cell} _ x"
        inv = f"fun x hx hh => dTipObservables_invariantError_eval {name} " \
            f"{n_cell} {c_cell} (by norm_num) hx hh"
    elif chart == 1:
        deriv = f"fun x => dBlendObservables_dCoord_h_eval {name} " \
            f"{n_cell} {c_cell} {c_cell2} _ x"
        inv = (f"fun x hx hh => dBlendObservables_invariantError_eval "
               f"{name} {n_cell} {c_cell} {c_cell2} (by norm_num) hx hh")
    else:
        deriv = f"fun z => dTailObservables_dCoord_h_eval {name} " \
            f"{n_cell} {c_cell} _ z"
        inv = f"fun z hz hh => dTailObservables_invariantError_eval {name} " \
            f"{n_cell} {c_cell} (by norm_num) hz hh"
    return deriv, inv


def render_cell(dimension: int, chunk_index: int, offset: int,
                global_index: int, row, payload: Payload,
                counters: list[int]) -> tuple[str, str]:
    raw = row["raw"]
    chart = row["chart"]
    n_cell = int(raw["n_index"])
    c_cell = int(raw["coord_index"])
    c_cell2 = int(raw["coord_index_2"])
    if chart == 0:
        exprs = tip_observables(payload, n_cell, c_cell)
        a, b = row["x_lo"], row["x_hi"]
    elif chart == 1:
        exprs = blend_observables(payload, n_cell, c_cell, c_cell2)
        a, b = row["x_lo"], row["x_hi"]
    else:
        exprs = tail_observables(payload, n_cell, c_cell)
        a, b = 1 / row["x_hi"], 1 / row["x_lo"]
    cell_range = (a.numerator * SCALE // a.denominator,
                  -((-(b.numerator * SCALE)) // b.denominator))
    center = (cell_range[0] + cell_range[1]) // 2
    targets = {
        "h": (as_dyadic(dyadic(raw["h_lo"])), as_dyadic(dyadic(raw["h_hi"]))),
        "hXi": (as_dyadic(dyadic(raw["hp_lo"])),
                as_dyadic(dyadic(raw["hp_hi"]))),
        "invariantError": (as_dyadic(dyadic(raw["invariant_lo"])),
                           as_dyadic(dyadic(raw["invariant_hi"]))),
    }
    counter = [0]
    for name, e in zip(("h", "hXi", "invariantError"), exprs):
        fits, rng = centered_fits(e, (dimension * SCALE, dimension * SCALE),
                                  cell_range, center, targets[name], counter)
        if not fits:
            raise SystemExit(
                f"n={dimension} index={global_index} {name}: mirror range "
                f"{rng} misses the printed budget")
    counters[0] += counter[0]

    obs = observables_term(chart, n_cell, c_cell, c_cell2)
    deriv_id, inv_id = identity_terms(chart, n_cell, c_cell, c_cell2)
    assembler = ("scalarAtlasCellData_of_tail" if chart == 2
                 else "scalarAtlasCellData_of_direct")
    tag = f"c{offset:02d}"
    fits_lines = []
    fits_names = {}
    for name, ((lo_m, lo_e), (hi_m, hi_e)) in targets.items():
        theorem = f"{tag}_fits_{name}"
        fits_names[name] = theorem
        fits_lines.append(f"""set_option maxRecDepth 4000000 in
set_option maxHeartbeats 0 in
theorem {theorem} :
    dCenteredFitsB nR cell{tag}R {center}
      ({obs}).{name}
      ({lo_m} : Int) {lo_e} ({hi_m} : Int) {hi_e} = true := by
  rfl""")
    body = f"""
/- cell {global_index}: chart {chart}, source row {row["source_index"]} -/

def cell{tag} : InvariantTubeRecurrenceCellQ :=
  InvariantTubeRecurrenceChunks.N{dimension}.Chunk{chunk_index:03d}.cells[{offset}]

def cell{tag}R : Interval := ⟨{cell_range[0]}, {cell_range[1]}⟩

{chr(10).join(fits_lines)}

set_option maxHeartbeats 1000000 in
noncomputable def {tag}_data : ScalarAtlasCellData ((({dimension} : ℚ)) : ℝ) cell{tag} :=
  {assembler} ({obs})
    (InvariantTubeRecurrenceCellQ.valid_of_mem_of_all_validB
      InvariantTubeRecurrenceChunks.N{dimension}.Chunk{chunk_index:03d}.all_validB
      (List.getElem_mem _))
    (by norm_num [cell{tag},
      InvariantTubeRecurrenceChunks.N{dimension}.Chunk{chunk_index:03d}.cells])
    (by norm_num [cell{tag},
      InvariantTubeRecurrenceChunks.N{dimension}.Chunk{chunk_index:03d}.cells])
    ({deriv_id})
    ({inv_id})
    {fits_names["h"]} {fits_names["hXi"]} {fits_names["invariantError"]}
    (by constructor <;> norm_num [nR, {NORM_DEFS}])
    (by norm_num [cell{tag}R, cell{tag},
      InvariantTubeRecurrenceChunks.N{dimension}.Chunk{chunk_index:03d}.cells,
      {NORM_DEFS}])
    (by norm_num [cell{tag}R, cell{tag},
      InvariantTubeRecurrenceChunks.N{dimension}.Chunk{chunk_index:03d}.cells,
      {NORM_DEFS}])
    (by norm_num [cell{tag}, {NORM_DEFS},
      InvariantTubeRecurrenceChunks.N{dimension}.Chunk{chunk_index:03d}.cells])
    (by norm_num [cell{tag}, {NORM_DEFS},
      InvariantTubeRecurrenceChunks.N{dimension}.Chunk{chunk_index:03d}.cells])
    (by norm_num [cell{tag}, DyadicCentered.dyadicReal,
      InvariantTubeRecurrenceChunks.N{dimension}.Chunk{chunk_index:03d}.cells])
    (by norm_num [cell{tag}, DyadicCentered.dyadicReal,
      InvariantTubeRecurrenceChunks.N{dimension}.Chunk{chunk_index:03d}.cells])
    (by norm_num [cell{tag}, DyadicCentered.dyadicReal,
      InvariantTubeRecurrenceChunks.N{dimension}.Chunk{chunk_index:03d}.cells])
    (by norm_num [cell{tag}, DyadicCentered.dyadicReal,
      InvariantTubeRecurrenceChunks.N{dimension}.Chunk{chunk_index:03d}.cells])
    (by norm_num [cell{tag}, DyadicCentered.dyadicReal,
      InvariantTubeRecurrenceChunks.N{dimension}.Chunk{chunk_index:03d}.cells])
"""
    piece_key = (chart, n_cell, c_cell, c_cell2 if chart == 1 else -1)
    return body, piece_key


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output-dir", type=Path, default=DEFAULT_OUTPUT)
    parser.add_argument("--dimensions", type=int, nargs="*",
                        default=list(DIMENSIONS))
    parser.add_argument("--chunks", type=int, default=None,
                        help="limit chunks per dimension (for smoke tests)")
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()

    payload = Payload(DEFAULT_ATLAS)
    paths = load_paths(DEFAULT_SOURCE)
    counters = [0]
    written = checked = 0

    for dimension in args.dimensions:
        rows = paths[dimension]
        chunk_count = (len(rows) + CHUNK_SIZE - 1) // CHUNK_SIZE
        if args.chunks is not None:
            chunk_count = min(chunk_count, args.chunks)
        for chunk_index in range(chunk_count):
            start = chunk_index * CHUNK_SIZE
            cells = rows[start:start + CHUNK_SIZE]
            bodies = []
            pieces: dict[tuple, str] = {}
            for offset, row in enumerate(cells):
                global_index = start + offset
                if row["x_lo"] == 0:
                    bodies.append(f"\n/- cell {global_index}: xiLower = 0, "
                                  "deferred to the tip-gluing step -/\n")
                    continue
                body, piece_key = render_cell(dimension, chunk_index, offset,
                                              global_index, row, payload,
                                              counters)
                if piece_key not in pieces:
                    chart, n_cell, c_cell, c_cell2 = piece_key
                    pieces[piece_key] = emit_payload(
                        payload, chart, n_cell, c_cell, c_cell2)
                bodies.append(body)
            module = f"""import BryantVerification.DyadicCellWitness
import BryantVerification.Generated.InvariantTubeRecurrenceChunks.N{dimension}.Chunk{chunk_index:03d}

/-! Generated dyadic certificate witnesses: dimension {dimension},
chunk {chunk_index:03d} (cells {start}..{start + len(cells) - 1}).
Generated by `scripts/generate_dyadic_tube_certificates.py`; the exact
Python mirror confirms every Boolean before emission. -/

namespace BryantVerification.Generated.DyadicTubeWitnessChunks.N{dimension}.Chunk{chunk_index:03d}

open BryantVerification
open BryantVerification.MPFIKernel
open BryantVerification.MPFIKernel.MPFIFixedCentered
open BryantVerification.MPFIKernel.DyadicCentered
open BryantVerification.MPFIKernel.DyadicCentered.DExpr
open BryantVerification.Generated

def nR : Interval := Interval.pointRaw ({dimension} * MPFIFixedCentered.scale)

{chr(10).join(pieces.values())}

{chr(10).join(bodies)}

end BryantVerification.Generated.DyadicTubeWitnessChunks.N{dimension}.Chunk{chunk_index:03d}
"""
            target = (args.output_dir / f"N{dimension}"
                      / f"Chunk{chunk_index:03d}.lean")
            if args.check:
                if not target.is_file() or \
                        target.read_text(encoding="utf-8") != module:
                    raise SystemExit(f"stale generated chunk: {target}")
                checked += 1
            else:
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_text(module, encoding="utf-8", newline="\n")
                written += 1
    # Aggregate umbrella importing every generated chunk.
    imports = []
    for dimension in args.dimensions:
        rows = paths[dimension]
        chunk_count = (len(rows) + CHUNK_SIZE - 1) // CHUNK_SIZE
        if args.chunks is not None:
            chunk_count = min(chunk_count, args.chunks)
        for chunk_index in range(chunk_count):
            imports.append(
                "import BryantVerification.Generated.DyadicTubeWitnessChunks."
                f"N{dimension}.Chunk{chunk_index:03d}")
    newline = chr(10)
    aggregate = newline.join(imports) + (
        newline + newline +
        "/-! Generated aggregate of the dyadic certificate witness family." +
        newline +
        "Generated by `scripts/generate_dyadic_tube_certificates.py`. -/" +
        newline)
    aggregate_path = args.output_dir.parent / "DyadicTubeWitness.lean"
    if args.check:
        if not aggregate_path.is_file() or \
                aggregate_path.read_text(encoding="utf-8") != aggregate:
            raise SystemExit(f"stale aggregate: {aggregate_path}")
        print(f"PASS: {checked} dyadic witness chunks and aggregate are "
              "current")
    else:
        aggregate_path.write_text(aggregate, encoding="utf-8",
                                  newline=newline)
        print(f"wrote {written} chunks + aggregate, mirror fixed operations "
              f"{counters[0]}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
