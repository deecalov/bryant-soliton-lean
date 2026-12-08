#!/usr/bin/env python3
"""Generate the chunked hjump certificate family for all tube-cell knots.

For every interior knot between two adjacent away-tip cells of the four
invariant-tube paths this generator emits, into 16-pair chunk modules aligned
with `DyadicTubeWitnessChunks`, one theorem bounding the atlas height jump:

    |atlasH_left(knot) - atlasH_right(knot)| <= enteringJump(right cell)

in the exact semantic form consumed by `scalarTubeChain`'s `hjump` premise:
each side is the `.h.eval` of the same chart observable program, over the
same payload constant, that the corresponding `ScalarAtlasCellData` witness
uses (tail-chart sides evaluate at the reciprocal knot).

The `enteringJump` budgets recorded in the recurrence cells are the *exact*
rational state jumps (`max(|dh|, |dp|)` at the knot), so outward-rounded
fixed-point interval arithmetic cannot certify the pairs where the maximum
is attained by `dh`.  All piece-change pairs therefore use the exact
elaborator route: `simp only` unfolds the observable tree, `norm_num` with
the payload tables computes both heights as exact rationals and compares.
Same-piece pairs have a zero budget and a syntactically identical
difference, closed by `sub_self`.

The four pairs whose left cell is a `xiLower = 0` tip start are excluded:
they belong to the tip-gluing step.

Every budget inequality is verified exactly in Python before emission, so a
generated chunk cannot contain a theorem whose statement is false.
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
    Payload, tip_observables, blend_observables, tail_observables,
    interval_eval, DEFAULT_ATLAS, DEFAULT_SOURCE)
from generate_dyadic_tube_certificates import payload_name  # noqa: E402
from estimate_fixed_dimension_tube_scope import (  # noqa: E402
    DIMENSIONS, load_paths)

CHUNK_SIZE = 16
DEFAULT_OUTPUT = ROOT / "BryantVerification" / "Generated" / \
    "DyadicJumpWitnessChunks"
DEFAULT_AUDIT = ROOT / "external" / "INVARIANT_SHADOWING_TUBE_AUDIT.json"

WITNESS_PREFIX = "BryantVerification.Generated.DyadicTubeWitnessChunks"


def q_real(q: Fraction) -> str:
    return f"((({q.numerator} / {q.denominator} : ℚ)) : ℝ)"


def piece_parts(row) -> tuple[int, int, int, int]:
    raw = row["raw"]
    return (row["chart"], int(raw["n_index"]), int(raw["coord_index"]),
            int(raw["coord_index_2"]))


def payload_const(dimension: int, chunk_index: int, row) -> str:
    chart, n_cell, c_cell, c_cell2 = piece_parts(row)
    name = payload_name(chart, n_cell, c_cell, c_cell2)
    return f"{WITNESS_PREFIX}.N{dimension}.Chunk{chunk_index:03d}.{name}"


def observable_term(dimension: int, chunk_index: int, row) -> str:
    chart, n_cell, c_cell, c_cell2 = piece_parts(row)
    payload = payload_const(dimension, chunk_index, row)
    if chart == 0:
        return f"dTipObservables {payload} {n_cell} {c_cell}"
    if chart == 1:
        return f"dBlendObservables {payload} {n_cell} {c_cell} {c_cell2}"
    return f"dTailObservables {payload} {n_cell} {c_cell}"


def side_terms(dimension: int, chunk_index: int, row,
               knot: Fraction) -> tuple[str, str, str]:
    """Observable term, evaluation point, and payload constant of one side."""
    chart = row["chart"]
    point = q_real(1 / knot if chart == 2 else knot)
    return (observable_term(dimension, chunk_index, row), point,
            payload_const(dimension, chunk_index, row))


def table_names(payload_const_name: str, chart: int) -> list[str]:
    names = []
    if chart in (0, 1):
        names.append(f"{payload_const_name}Tip")
    if chart in (1, 2):
        names.append(f"{payload_const_name}Tail")
    return names


def h_exact(payload: Payload, row, dimension: int, knot: Fraction) -> Fraction:
    chart, n_cell, c_cell, c_cell2 = piece_parts(row)
    if chart == 0:
        expr = tip_observables(payload, n_cell, c_cell)[0]
        x = knot
    elif chart == 1:
        expr = blend_observables(payload, n_cell, c_cell, c_cell2)[0]
        x = knot
    else:
        expr = tail_observables(payload, n_cell, c_cell)[0]
        x = 1 / knot
    lo, hi = interval_eval(expr, Fraction(dimension), Fraction(dimension),
                           x, x, [0])
    if lo != hi:
        raise SystemExit(f"point evaluation is not exact at knot {knot}")
    return lo


def render_pair(dimension: int, left_index: int, rows, payload: Payload,
                budget: Fraction) -> tuple[str, set[int]]:
    left, right = rows[left_index], rows[left_index + 1]
    if left["x_hi"] != right["x_lo"]:
        raise SystemExit(
            f"n={dimension} pair {left_index}: cells are not adjacent")
    knot = right["x_lo"]
    left_chunk = left_index // CHUNK_SIZE
    right_chunk = (left_index + 1) // CHUNK_SIZE
    obs_left, point_left, payload_left = side_terms(
        dimension, left_chunk, left, knot)
    obs_right, point_right, payload_right = side_terms(
        dimension, right_chunk, right, knot)
    used_chunks = {left_chunk, right_chunk}

    same_piece = left["piece"] == right["piece"]
    if same_piece:
        if budget != 0:
            raise SystemExit(
                f"n={dimension} pair {left_index}: same piece, "
                f"nonzero budget {budget}")
    else:
        dh = abs(h_exact(payload, left, dimension, knot)
                 - h_exact(payload, right, dimension, knot))
        if dh > budget:
            raise SystemExit(
                f"n={dimension} pair {left_index}: exact jump {dh} exceeds "
                f"the certified budget {budget}")

    statement = f"""theorem jump{left_index:03d} :
    |({obs_left}).h.eval
        ((({dimension} : ℚ)) : ℝ) {point_left} -
      ({obs_right}).h.eval
        ((({dimension} : ℚ)) : ℝ) {point_right}| ≤
      {q_real(budget)} := by"""

    if same_piece:
        if left_chunk == right_chunk:
            proof = """  rw [sub_self]
  norm_num"""
        else:
            proof = f"""  rw [show {payload_right} = {payload_left} from rfl,
    sub_self]
  norm_num"""
    else:
        tables = table_names(payload_left, left["chart"]) + \
            table_names(payload_right, right["chart"])
        table_list = ",\n      ".join(dict.fromkeys(tables))
        proof = f"""  refine abs_le.mpr ⟨?_, ?_⟩ <;>
  · simp (maxSteps := 100000000) only [dTipObservables, dTailObservables,
      dBlendObservables, dSplineJet, dCubicCoefficient, dSigma, dB1,
      constOf, dSub, dDiv, dSqr, dScaleInt, intC, DExpr.eval, dyadicReal,
      {payload_left}, {payload_right}]
    norm_num [{table_list}]"""

    body = f"""
/- knot {left_index}|{left_index + 1}: pieces {left["piece"]} → \
{right["piece"]} -/

set_option maxRecDepth 1000000 in
set_option maxHeartbeats 10000000 in
{statement}
{proof}
"""
    return body, used_chunks


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output-dir", type=Path, default=DEFAULT_OUTPUT)
    parser.add_argument("--audit", type=Path, default=DEFAULT_AUDIT)
    parser.add_argument("--dimensions", type=int, nargs="*",
                        default=list(DIMENSIONS))
    parser.add_argument("--chunks", type=int, default=None,
                        help="limit chunks per dimension (for smoke tests)")
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()

    payload = Payload(DEFAULT_ATLAS)
    paths = load_paths(DEFAULT_SOURCE)
    audit = json.loads(args.audit.read_text(encoding="utf-8"))
    written = checked = 0
    emitted_pairs = 0
    module_names: list[str] = []

    for dimension in args.dimensions:
        rows = paths[dimension]
        records = next(item for item in audit["dimensions"]
                       if item["n"] == dimension)["records"]
        if len(records) != len(rows):
            raise SystemExit(
                f"n={dimension}: audit has {len(records)} records for "
                f"{len(rows)} rows")
        for index, (row, record) in enumerate(zip(rows, records)):
            if Fraction(record["x_lo"]) != row["x_lo"]:
                raise SystemExit(
                    f"n={dimension} row {index}: audit misalignment")
        chunk_count = (len(rows) + CHUNK_SIZE - 1) // CHUNK_SIZE
        if args.chunks is not None:
            chunk_count = min(chunk_count, args.chunks)
        for chunk_index in range(chunk_count):
            bodies = []
            used_chunks: set[int] = set()
            for left_index in range(chunk_index * CHUNK_SIZE,
                                    min((chunk_index + 1) * CHUNK_SIZE,
                                        len(rows) - 1)):
                if rows[left_index]["x_lo"] == 0:
                    bodies.append(
                        f"\n/- knot {left_index}|{left_index + 1}: left "
                        "cell is the xiLower = 0 tip start, deferred to "
                        "the tip-gluing step -/\n")
                    continue
                budget = Fraction(records[left_index + 1]["entering_jump"])
                body, chunks = render_pair(dimension, left_index, rows,
                                           payload, budget)
                bodies.append(body)
                used_chunks |= chunks
                emitted_pairs += 1
            imports = "\n".join(
                f"import {WITNESS_PREFIX}.N{dimension}.Chunk{used:03d}"
                for used in sorted(used_chunks))
            module = f"""{imports}

/-! Generated hjump certificates: dimension {dimension},
chunk {chunk_index:03d} (left cells {chunk_index * CHUNK_SIZE}..\
{min((chunk_index + 1) * CHUNK_SIZE, len(rows) - 1) - 1}).
Generated by `scripts/generate_dyadic_jump_certificates.py`; every budget
inequality is verified exactly in Python before emission. -/

namespace BryantVerification.Generated.DyadicJumpWitnessChunks.N{dimension}.Chunk{chunk_index:03d}

open BryantVerification
open BryantVerification.MPFIKernel
open BryantVerification.MPFIKernel.DyadicCentered
open BryantVerification.MPFIKernel.DyadicCentered.DExpr
open BryantVerification.Generated

{chr(10).join(bodies)}

end BryantVerification.Generated.DyadicJumpWitnessChunks.N{dimension}.Chunk{chunk_index:03d}
"""
            module_names.append(
                "BryantVerification.Generated.DyadicJumpWitnessChunks."
                f"N{dimension}.Chunk{chunk_index:03d}")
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

    newline = chr(10)
    aggregate = newline.join(
        f"import {name}" for name in module_names) + (
        newline + newline +
        "/-! Generated aggregate of the hjump certificate family." +
        newline +
        "Generated by `scripts/generate_dyadic_jump_certificates.py`. -/" +
        newline)
    aggregate_path = args.output_dir.parent / "DyadicJumpWitness.lean"
    if args.check:
        if not aggregate_path.is_file() or \
                aggregate_path.read_text(encoding="utf-8") != aggregate:
            raise SystemExit(f"stale aggregate: {aggregate_path}")
        print(f"PASS: {checked} hjump chunks and aggregate are current "
              f"({emitted_pairs} knot pairs)")
    else:
        aggregate_path.write_text(aggregate, encoding="utf-8", newline="\n")
        print(f"wrote {written} hjump chunks and the aggregate "
              f"({emitted_pairs} knot pairs)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
