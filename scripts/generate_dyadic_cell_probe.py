#!/usr/bin/env python3
"""Emit a one-cell fixed-point kernel probe for the dyadic 1D certificates.

For one tube cell this generator emits the `DyadicPayload` slice and one
`DExpr.dCenteredFitsB ... = true` theorem per observable, proven by `rfl`.
The Lean kernel then recomputes, by plain reduction over accelerated `Int`
arithmetic, the five fixed-point interval evaluations of the observable and
its folded formal derivatives, the dependency-aware delta composition, and
the dyadic budget comparison.  The probe's elaboration time is the per-cell
cost measurement for the mass generator.

Before emitting, the script mirrors the exact fixed-point computation in
Python (same trees, same `dCoord`/`simpZero`, same scale-`2^96` outward
arithmetic) and refuses to emit a probe whose Boolean would reduce to
`false`.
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
    d_coord, CONST, VARN, VARX, ADD, NEG, MUL, INV,
    DEFAULT_ATLAS, DEFAULT_SOURCE)
from estimate_fixed_dimension_tube_scope import load_paths, dyadic  # noqa: E402

PRECISION = 96
SCALE = 1 << PRECISION


def as_dyadic(q: Fraction) -> tuple[int, int]:
    exponent = q.denominator.bit_length() - 1
    if q.denominator != 1 << exponent:
        raise ValueError(f"not dyadic: {q}")
    if exponent > PRECISION:
        raise ValueError(f"exponent {exponent} exceeds precision: {q}")
    return q.numerator, exponent


# ---------------------------------------------------------------------------
# Python mirror of DExpr.simpZero and DExpr.fixedEval
# ---------------------------------------------------------------------------

ZERO = (CONST, Fraction(0))
ONE = (CONST, Fraction(1))


def simp_zero(e):
    tag = e[0]
    if tag in (CONST, VARN, VARX):
        return e
    if tag == ADD:
        left, right = simp_zero(e[1]), simp_zero(e[2])
        if left == ZERO:
            return right
        if right == ZERO:
            return left
        return (ADD, left, right)
    if tag == NEG:
        term = simp_zero(e[1])
        return ZERO if term == ZERO else (NEG, term)
    if tag == MUL:
        left, right = simp_zero(e[1]), simp_zero(e[2])
        if left == ZERO or right == ZERO:
            return ZERO
        if left == ONE:
            return right
        if right == ONE:
            return left
        return (MUL, left, right)
    if tag == INV:
        return (INV, simp_zero(e[1]))
    raise AssertionError(e)


def floor_div(numerator: int, denominator: int) -> int:
    return numerator // denominator


def ceil_div(numerator: int, denominator: int) -> int:
    return -((-numerator) // denominator)


class FixedFailure(Exception):
    pass


def fixed_eval(e, n_range, cell_range, counter):
    tag = e[0]
    counter[0] += 1
    if tag == CONST:
        mantissa, exponent = as_dyadic(e[1])
        return (mantissa * (1 << (PRECISION - exponent)),) * 2
    if tag == VARN:
        return n_range
    if tag == VARX:
        return cell_range
    if tag == ADD:
        a = fixed_eval(e[1], n_range, cell_range, counter)
        b = fixed_eval(e[2], n_range, cell_range, counter)
        return a[0] + b[0], a[1] + b[1]
    if tag == NEG:
        a = fixed_eval(e[1], n_range, cell_range, counter)
        return -a[1], -a[0]
    if tag == MUL:
        a = fixed_eval(e[1], n_range, cell_range, counter)
        b = fixed_eval(e[2], n_range, cell_range, counter)
        products = (a[0] * b[0], a[0] * b[1], a[1] * b[0], a[1] * b[1])
        return floor_div(min(products), SCALE), ceil_div(max(products), SCALE)
    if tag == INV:
        a = fixed_eval(e[1], n_range, cell_range, counter)
        if 0 < a[0]:
            return floor_div(SCALE * SCALE, a[1]), ceil_div(SCALE * SCALE, a[0])
        if a[1] < 0:
            return (floor_div(-(SCALE * SCALE), -a[1]),
                    ceil_div(-(SCALE * SCALE), -a[0]))
        raise FixedFailure("interval through zero under inv")
    raise AssertionError(e)


def sqr_interval(value):
    lower, upper = value
    lower_product = 0 if lower <= 0 <= upper else min(lower * lower,
                                                      upper * upper)
    upper_product = max(lower * lower, upper * upper)
    return floor_div(lower_product, SCALE), ceil_div(upper_product, SCALE)


def mul_interval(a, b):
    products = (a[0] * b[0], a[0] * b[1], a[1] * b[0], a[1] * b[1])
    return floor_div(min(products), SCALE), ceil_div(max(products), SCALE)


def centered_fits(e, n_range, cell_range, center, target, counter):
    center_interval = (center, center)
    e1 = simp_zero(d_coord(e))
    e2 = simp_zero(d_coord(e1))
    value = fixed_eval(e, n_range, center_interval, counter)
    first = fixed_eval(e1, n_range, center_interval, counter)
    fixed_eval(e, n_range, cell_range, counter)
    fixed_eval(e1, n_range, cell_range, counter)
    second = fixed_eval(e2, n_range, cell_range, counter)
    delta = (cell_range[0] - center, cell_range[1] - center)
    delta_sq = sqr_interval(delta)
    half_point = (SCALE // 2, SCALE // 2)
    rng = tuple(map(sum, zip(value, tuple(map(sum, zip(
        mul_interval(first, delta),
        mul_interval(half_point, mul_interval(second, delta_sq))))))))
    (lo_m, lo_e), (hi_m, hi_e) = target
    return (lo_m * SCALE <= rng[0] * (1 << lo_e) and
            rng[1] * (1 << hi_e) <= hi_m * SCALE), rng


# ---------------------------------------------------------------------------
# Emission
# ---------------------------------------------------------------------------


def pair(q: Fraction) -> str:
    mantissa, exponent = as_dyadic(q)
    return f"({mantissa}, {exponent})"


def coefficient_match(name: str, table) -> str:
    lines = [f"def {name} : Nat → Nat → Nat → Nat → Int × Nat"]
    for (alpha, k), value in sorted(table.items()):
        lines.append(f"  | {alpha}, _, {k}, _ => {pair(value)}")
    lines.append("  | _, _, _, _ => (0, 0)")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--dimension", type=int, default=3)
    parser.add_argument("--index", type=int, default=45)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()

    payload = Payload(DEFAULT_ATLAS)
    row = load_paths(DEFAULT_SOURCE)[args.dimension][args.index]
    raw = row["raw"]
    chart = row["chart"]
    n_cell = int(raw["n_index"])
    c_cell = int(raw["coord_index"])
    c_cell2 = int(raw["coord_index_2"])
    if chart == 0:
        exprs = tip_observables(payload, n_cell, c_cell)
        a, b = row["x_lo"], row["x_hi"]
        observables = f"dTipObservables probePayload {n_cell} {c_cell}"
    elif chart == 1:
        exprs = blend_observables(payload, n_cell, c_cell, c_cell2)
        a, b = row["x_lo"], row["x_hi"]
        observables = (f"dBlendObservables probePayload {n_cell} "
                       f"{c_cell} {c_cell2}")
    else:
        exprs = tail_observables(payload, n_cell, c_cell)
        a, b = 1 / row["x_hi"], 1 / row["x_lo"]
        observables = f"dTailObservables probePayload {n_cell} {c_cell}"

    n_fixed = args.dimension * SCALE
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
        fits, rng = centered_fits(e, (n_fixed, n_fixed), cell_range, center,
                                  targets[name], counter)
        if not fits:
            raise SystemExit(f"probe would be false for {name}: range {rng}")
    print(f"mirror fits confirmed, total fixed operations {counter[0]}")

    tip_table = {(alpha, k): payload.coefficient(False, alpha, n_cell, k,
                                                 c_cell)
                 for alpha in range(4) for k in range(6)}
    tail_cell = c_cell2 if chart == 1 else c_cell
    tail_table = {(alpha, k): payload.coefficient(True, alpha, n_cell, k,
                                                  tail_cell)
                  for alpha in range(4) for k in range(6)}

    text = f"""import BryantVerification.DyadicSplineSemantics

/-! One-cell fixed-point kernel probe: dimension {args.dimension}, path
index {args.index}, chart {chart}, source row {row["source_index"]}.
Generated by `scripts/generate_dyadic_cell_probe.py`. -/

namespace BryantVerification.DyadicCellProbe

open BryantVerification.MPFIKernel.MPFIFixedCentered
open BryantVerification.MPFIKernel.DyadicCentered
open BryantVerification.MPFIKernel.DyadicCentered.DExpr

{coefficient_match("probeTip", tip_table)}

{coefficient_match("probeTail", tail_table)}

def probePayload : DyadicPayload where
  nKnot := fun _ => {pair(payload.n_knot(n_cell))}
  tipKnot := fun _ => {pair(payload.coord_knot(False, c_cell if chart != 2 else 0))}
  tailKnot := fun _ => {pair(payload.coord_knot(True, tail_cell))}
  tipCoefficient := probeTip
  tailCoefficient := probeTail

def probeN : Interval := Interval.pointRaw {n_fixed}
def probeCell : Interval := ⟨{cell_range[0]}, {cell_range[1]}⟩
def probeCenter : Int := {center}
"""
    for name, ((lo_m, lo_e), (hi_m, hi_e)) in targets.items():
        text += f"""
set_option maxRecDepth 4000000 in
set_option maxHeartbeats 0 in
theorem probe_{name} :
    dCenteredFitsB probeN probeCell probeCenter
      ({observables}).{name}
      ({lo_m} : Int) {lo_e} ({hi_m} : Int) {hi_e} = true := by
  rfl
"""
    text += "\nend BryantVerification.DyadicCellProbe\n"
    args.output.write_text(text, encoding="utf-8", newline="\n")
    print(f"wrote {args.output} (chart {chart}, "
          f"cell [{float(a):.6g}, {float(b):.6g}])")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
