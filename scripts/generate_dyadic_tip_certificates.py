#!/usr/bin/env python3
"""Generate the tip-gluing certificate module for the four starting cells.

For each dimension's starting tube cell (`xiLower = 0`, tip chart) this
generator emits, into one module `Generated/DyadicTipWitness.lean`:

* the `DyadicPayload` slice of the starting cell's spline piece;
* three `dCenteredFitsB ... = true` theorems (`h`, `hXi`, `invariantError`)
  on the hull `[0, xiUpper]`, proven by `rfl`;
* the assembled witness `tipScalarAtlasCellData_of_direct`, whose numeric
  bindings are discharged by `norm_num` and whose exact start value comes
  from the generic tip normalization `dTipObservables_h_eval_zero`;
* the previously deferred hjump theorem for the knot between the starting
  cell and cell 1, in the same exact elaborator route as the mass hjump
  family.

Every Boolean and budget inequality is verified by the exact Python mirror
before emission.
"""
from __future__ import annotations

import argparse
import json
import sys
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

from preflight_scalar_1d_certificates import (  # noqa: E402
    Payload, tip_observables, interval_eval, DEFAULT_ATLAS, DEFAULT_SOURCE)
from generate_dyadic_cell_probe import (  # noqa: E402
    SCALE, as_dyadic, centered_fits)
from generate_dyadic_tube_certificates import (  # noqa: E402
    NORM_DEFS, payload_name, emit_payload)
from generate_dyadic_jump_certificates import (  # noqa: E402
    q_real, piece_parts, WITNESS_PREFIX)
from estimate_fixed_dimension_tube_scope import (  # noqa: E402
    DIMENSIONS, load_paths, dyadic)

DEFAULT_OUTPUT = ROOT / "BryantVerification" / "Generated" / \
    "DyadicTipWitness.lean"
DEFAULT_AUDIT = ROOT / "external" / "INVARIANT_SHADOWING_TUBE_AUDIT.json"


def render_dimension(dimension: int, rows, records, payload: Payload) -> str:
    row0, row1 = rows[0], rows[1]
    if row0["x_lo"] != 0:
        raise SystemExit(f"n={dimension}: cell 0 does not start at xi = 0")
    if Fraction(records[0]["radius_at_cell_entry"]) != 0:
        raise SystemExit(f"n={dimension}: cell 0 has a nonzero entry radius")
    raw = row0["raw"]
    if row0["chart"] != 0:
        raise SystemExit(f"n={dimension}: cell 0 is not in the tip chart")
    n_cell = int(raw["n_index"])
    c_cell = int(raw["coord_index"])
    exprs = tip_observables(payload, n_cell, c_cell)
    a, b = row0["x_lo"], row0["x_hi"]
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
                f"n={dimension} tip cell {name}: mirror range {rng} misses "
                "the printed budget")

    # The deferred knot pair (0, 1): exact budget inequality check.
    knot = row1["x_lo"]
    budget = Fraction(records[1]["entering_jump"])
    e_left = exprs[0]
    chart1, n1, c1, c2_1 = piece_parts(row1)
    if chart1 != 0:
        raise SystemExit(f"n={dimension}: cell 1 is not in the tip chart")
    from preflight_scalar_1d_certificates import tip_observables as tip_obs
    e_right = tip_obs(payload, n1, c1)[0]
    hl = interval_eval(e_left, Fraction(dimension), Fraction(dimension),
                       knot, knot, [0])
    hr = interval_eval(e_right, Fraction(dimension), Fraction(dimension),
                       knot, knot, [0])
    if hl[0] != hl[1] or hr[0] != hr[1]:
        raise SystemExit(f"n={dimension}: knot evaluation is not exact")
    if abs(hl[0] - hr[0]) > budget:
        raise SystemExit(
            f"n={dimension}: tip knot jump {abs(hl[0] - hr[0])} exceeds "
            f"the certified budget {budget}")

    name = payload_name(0, n_cell, c_cell, -1)
    tip_payload = emit_payload(payload, 0, n_cell, c_cell, -1)
    obs = f"dTipObservables {name} {n_cell} {c_cell}"
    chunk = f"InvariantTubeRecurrenceChunks.N{dimension}.Chunk000"
    right_payload = \
        f"{WITNESS_PREFIX}.N{dimension}.Chunk000." \
        f"{payload_name(0, n1, c1, -1)}"
    obs_right = f"dTipObservables {right_payload} {n1} {c1}"
    deriv_id = f"fun x => dTipObservables_dCoord_h_eval {name} " \
        f"{n_cell} {c_cell} _ x"
    inv_id = f"fun x hx hh => dTipObservables_invariantError_eval {name} " \
        f"{n_cell} {c_cell} (by norm_num) hx hh"
    start_id = f"dTipObservables_h_eval_zero {name} {n_cell} {c_cell} _"

    fits_lines = []
    fits_names = {}
    for oname, ((lo_m, lo_e), (hi_m, hi_e)) in targets.items():
        theorem = f"n{dimension}_fits_{oname}"
        fits_names[oname] = theorem
        fits_lines.append(f"""set_option maxRecDepth 4000000 in
set_option maxHeartbeats 0 in
theorem {theorem} :
    dCenteredFitsB n{dimension}R n{dimension}CellR {center}
      ({obs}).{oname}
      ({lo_m} : Int) {lo_e} ({hi_m} : Int) {hi_e} = true := by
  rfl""")

    return f"""
/-! ### Dimension {dimension}: starting cell and its exit knot -/

{tip_payload}

def n{dimension}Cell : InvariantTubeRecurrenceCellQ :=
  {chunk}.cells[0]

def n{dimension}R : Interval :=
  Interval.pointRaw ({dimension} * MPFIFixedCentered.scale)

def n{dimension}CellR : Interval := ⟨{cell_range[0]}, {cell_range[1]}⟩

{chr(10).join(fits_lines)}

set_option maxHeartbeats 1000000 in
noncomputable def n{dimension}_tip_data :
    TipScalarAtlasCellData ((({dimension} : ℚ)) : ℝ) n{dimension}Cell :=
  tipScalarAtlasCellData_of_direct ({obs})
    (InvariantTubeRecurrenceCellQ.valid_of_mem_of_all_validB
      {chunk}.all_validB
      (List.getElem_mem _))
    (by norm_num [n{dimension}Cell, {chunk}.cells])
    (by norm_num [n{dimension}Cell, {chunk}.cells])
    ({deriv_id})
    ({inv_id})
    ({start_id})
    {fits_names["h"]} {fits_names["hXi"]} {fits_names["invariantError"]}
    (by constructor <;> norm_num [n{dimension}R, {NORM_DEFS}])
    (by norm_num [n{dimension}CellR, n{dimension}Cell,
      {chunk}.cells,
      {NORM_DEFS}])
    (by norm_num [n{dimension}CellR, n{dimension}Cell,
      {chunk}.cells,
      {NORM_DEFS}])
    (by norm_num [n{dimension}Cell, {NORM_DEFS},
      {chunk}.cells])
    (by norm_num [n{dimension}Cell, {NORM_DEFS},
      {chunk}.cells])
    (by norm_num [n{dimension}Cell, DyadicCentered.dyadicReal,
      {chunk}.cells])
    (by norm_num [n{dimension}Cell, DyadicCentered.dyadicReal,
      {chunk}.cells])
    (by norm_num [n{dimension}Cell, DyadicCentered.dyadicReal,
      {chunk}.cells])
    (by norm_num [n{dimension}Cell, DyadicCentered.dyadicReal,
      {chunk}.cells])
    (by norm_num [n{dimension}Cell, DyadicCentered.dyadicReal,
      {chunk}.cells])

/- knot 0|1: pieces {row0["piece"]} → {row1["piece"]} -/

set_option maxRecDepth 1000000 in
set_option maxHeartbeats 10000000 in
theorem n{dimension}_jump000 :
    |({obs}).h.eval
        ((({dimension} : ℚ)) : ℝ) {q_real(row0["x_hi"])} -
      ({obs_right}).h.eval
        ((({dimension} : ℚ)) : ℝ) {q_real(row1["x_lo"])}| ≤
      {q_real(budget)} := by
  refine abs_le.mpr ⟨?_, ?_⟩ <;>
  · simp (maxSteps := 100000000) only [dTipObservables, dTailObservables,
      dBlendObservables, dSplineJet, dCubicCoefficient, dSigma, dB1,
      constOf, dSub, dDiv, dSqr, dScaleInt, intC, DExpr.eval, dyadicReal,
      {name}, {right_payload}]
    norm_num [{name}Tip,
      {right_payload}Tip]
"""


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT)
    parser.add_argument("--audit", type=Path, default=DEFAULT_AUDIT)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()

    payload = Payload(DEFAULT_ATLAS)
    paths = load_paths(DEFAULT_SOURCE)
    audit = json.loads(args.audit.read_text(encoding="utf-8"))

    sections = []
    imports = ["import BryantVerification.ScalarTipBootstrap"]
    for dimension in DIMENSIONS:
        rows = paths[dimension]
        records = next(item for item in audit["dimensions"]
                       if item["n"] == dimension)["records"]
        imports.append(
            f"import {WITNESS_PREFIX}.N{dimension}.Chunk000")
        sections.append(
            render_dimension(dimension, rows, records, payload))

    module = f"""{chr(10).join(imports)}

/-! Generated tip-gluing witnesses: the four starting cells (`xiLower = 0`)
and their deferred exit-knot hjump theorems.
Generated by `scripts/generate_dyadic_tip_certificates.py`; the exact
Python mirror confirms every Boolean and budget inequality before
emission. -/

namespace BryantVerification.Generated.DyadicTipWitness

open BryantVerification
open BryantVerification.MPFIKernel
open BryantVerification.MPFIKernel.MPFIFixedCentered
open BryantVerification.MPFIKernel.DyadicCentered
open BryantVerification.MPFIKernel.DyadicCentered.DExpr
open BryantVerification.Generated

{chr(10).join(sections)}

end BryantVerification.Generated.DyadicTipWitness
"""
    if args.check:
        if not args.output.is_file() or \
                args.output.read_text(encoding="utf-8") != module:
            raise SystemExit(f"stale generated module: {args.output}")
        print("PASS: tip witness module is current (4 cells, 4 knots)")
    else:
        args.output.write_text(module, encoding="utf-8", newline="\n")
        print(f"wrote {args.output} (4 cells, 4 knots)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
