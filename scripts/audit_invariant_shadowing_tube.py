#!/usr/bin/env python3
"""Exact-rational audit of the first-integral scalar shadowing tube.

The ordinary phase-space max-norm Gronwall estimate is much too pessimistic
near the Bryant tip.  On the physical unit-first-integral branch, with
``m = n - 2``, the slope is instead the scalar function

    F(x,h) = (m + h - sqrt(m^2*x*h + (m+1)*h*(h+m))) / x.

This function is strictly decreasing in ``h``.  The frozen atlas satisfies
``h' = p`` inside every spline cell, and its certified invariant error
``e = I - 1`` gives the exact identity

    (m + h - x*p)^2 = R(x,h) + h*m^2*x*e.

After rationalising the two square roots this bounds ``|p-F(x,h)|`` without
the singular ``1/x`` factor.  This script audits a piecewise scalar comparison
recurrence, including the exact frozen-atlas state jumps already produced by
``audit_shadowing_tube.py``.

All decisions in this file use ``fractions.Fraction``.  Square-root bounds are
dyadic integers whose squared inequalities are rechecked exactly.  Decay uses
only ``exp(-u) <= 1/(1+u)`` for ``u >= 0``; no floating-point or Decimal value
participates in a pass/fail decision.

The output is a concrete numerical certificate, but its interpretation as a
Lean theorem still requires the centered-AD2 ``RowsSound`` and the piecewise
spline derivative/selector semantics documented at the trust boundary.
"""

from __future__ import annotations

import argparse
import json
from fractions import Fraction
from math import isqrt
from pathlib import Path
from typing import Any

from audit_shadowing_tube import (
    DIMENSIONS,
    frac_text,
    parse_paths,
    sha256,
)


SQRT_BITS = 80
RADIUS_BITS = 120


def fraction(text: str) -> Fraction:
    return Fraction(text)


def ceil_sqrt_dyadic(value: Fraction, bits: int = SQRT_BITS) -> Fraction:
    """Return exact dyadic ``s`` with ``value <= s^2``."""
    if value < 0:
        raise ValueError("ceil_sqrt_dyadic requires a nonnegative value")
    scale = 1 << bits
    scaled_floor = value.numerator * scale * scale // value.denominator
    root = isqrt(scaled_floor)
    result = Fraction(root, scale)
    if result * result < value:
        result = Fraction(root + 1, scale)
    if result < 0 or result * result < value:
        raise AssertionError("invalid upper square-root certificate")
    return result


def floor_sqrt_dyadic(value: Fraction, bits: int = SQRT_BITS) -> Fraction:
    """Return exact dyadic ``s`` with ``s^2 <= value``."""
    if value < 0:
        raise ValueError("floor_sqrt_dyadic requires a nonnegative value")
    scale = 1 << bits
    scaled_floor = value.numerator * scale * scale // value.denominator
    result = Fraction(isqrt(scaled_floor), scale)
    if result < 0 or result * result > value:
        raise AssertionError("invalid lower square-root certificate")
    return result


def ceil_dyadic(value: Fraction, bits: int = RADIUS_BITS) -> Fraction:
    """Widen a nonnegative rational upward to a bounded-size dyadic."""
    if value < 0:
        raise ValueError("ceil_dyadic requires a nonnegative value")
    scale = 1 << bits
    numerator = (value.numerator * scale + value.denominator - 1) \
        // value.denominator
    result = Fraction(numerator, scale)
    if result < value or result - value > Fraction(1, scale):
        raise AssertionError("invalid upward dyadic widening")
    return result


def piece(row: dict[str, Any]) -> tuple[int, int, int, int]:
    return (row["chart"], row["n_index"], row["coord_index"],
            row["coord_index_2"])


def load_jumps(path: Path, csv_path: Path, atlas_path: Path) -> dict[
        int, dict[tuple[Fraction, tuple[int, ...], tuple[int, ...]], Fraction]]:
    payload = json.loads(path.read_text(encoding="utf-8"))
    if payload.get("csv_sha256") != sha256(csv_path):
        raise ValueError("jump audit CSV hash does not match the requested CSV")
    if payload.get("atlas_npz_sha256") != sha256(atlas_path):
        raise ValueError("jump audit atlas hash does not match the requested atlas")
    result: dict[int, dict[
        tuple[Fraction, tuple[int, ...], tuple[int, ...]], Fraction]] = {}
    for n in DIMENSIONS:
        entries: dict[
            tuple[Fraction, tuple[int, ...], tuple[int, ...]], Fraction] = {}
        for item in payload["knot_budgets"][str(n)]:
            key = (fraction(item["boundary_xi"]), tuple(item["left_piece"]),
                   tuple(item["right_piece"]))
            if key in entries:
                raise ValueError(f"duplicate jump entry for n={n}: {key}")
            entries[key] = fraction(item["state_jump"])
        result[n] = entries
    return result


def contraction_numerator(m: Fraction, x: Fraction,
                          h: Fraction) -> Fraction:
    """The positive polynomial ``A^2 - 4R`` at lower box endpoints."""
    return m * (
        4 * h * h * m + 4 * h * h + 4 * h * m * m * x
        + 4 * h * m * m + 4 * h * m + m ** 3 * x * x
        + 2 * m ** 3 * x + m ** 3 + 2 * m * m * x
        + 2 * m * m + m
    )


def audit_dimension(n: int, rows: list[dict[str, Any]],
                    jumps: dict[
                        tuple[Fraction, tuple[int, ...], tuple[int, ...]],
                        Fraction]) -> dict[str, Any]:
    m = Fraction(n - 2)
    radius = Fraction(0)
    previous_piece: tuple[int, ...] | None = None
    records: list[dict[str, Any]] = []
    jump_count = 0
    jump_sum = Fraction(0)
    maximum_radius = Fraction(0)
    maximum_relative_radius = Fraction(0)
    minimum_h_margin: Fraction | None = None
    minimum_p_margin: Fraction | None = None
    first_positive_boundary: Fraction | None = None

    for index, row in enumerate(rows):
        x_lo, x_hi = row["x_lo"], row["x_hi"]
        if x_hi <= x_lo:
            raise ValueError(f"n={n}, row={index}: nonpositive interval")
        current_piece = piece(row)
        entering_jump = Fraction(0)
        if previous_piece is not None and current_piece != previous_piece:
            key = (x_lo, previous_piece, current_piece)
            try:
                entering_jump = jumps[key]
            except KeyError as error:
                raise ValueError(f"n={n}: missing exact jump {key}") from error
            jump_count += 1
            jump_sum += entering_jump

        radius_before_jump = radius
        radius = ceil_dyadic(radius + entering_jump)
        radius_at_cell_entry = radius
        dt = x_hi - x_lo
        invariant_radius = max(abs(row["invariant_lo"]),
                               abs(row["invariant_hi"]))

        # S = m+h-xp is positive because the emitted atlas bounds have h>0,
        # p<0.  Rationalising sqrt(R+h*m^2*x*e)-sqrt(R) gives this defect.
        s_lower = m + row["h_lo"] - x_lo * row["hp_hi"]
        if s_lower <= 0:
            raise ValueError(f"n={n}, row={index}: nonpositive branch bound")
        defect = row["h_hi"] * m * m * invariant_radius / s_lower

        # Close a self-consistent energy tube on this cell.  Enlarging the
        # candidate radius weakens the contraction bound, so each iteration
        # recomputes the whole negative-Gronwall step.  The loop terminates
        # only when its proved output lies inside the candidate used to prove
        # the contraction estimate.
        rounding_pad = Fraction(1, 1 << RADIUS_BITS)
        bootstrap_radius = radius + defect * dt + rounding_pad
        initial_energy = radius * radius
        for bootstrap_iterations in range(1, 65):
            h_lower = row["h_lo"] - bootstrap_radius
            h_upper = row["h_hi"] + bootstrap_radius
            if h_lower <= 0:
                raise ValueError(
                    f"n={n}, row={index}: scalar bootstrap loses h>0")

            r_upper = (m * m * x_hi * h_upper
                       + (m + 1) * h_upper * (h_upper + m))
            sqrt_r_upper = ceil_sqrt_dyadic(r_upper)
            a_upper = m * m * x_hi + (m + 1) * (2 * h_upper + m)
            d_lower = contraction_numerator(m, x_lo, h_lower)
            contraction = d_lower / (
                2 * sqrt_r_upper * (a_upper + 2 * sqrt_r_upper) * x_hi)
            if contraction <= 0:
                raise ValueError(
                    f"n={n}, row={index}: nonpositive contraction")

            equilibrium_energy = defect * defect / (
                contraction * contraction)
            forcing_energy = defect * defect / contraction
            if initial_energy <= equilibrium_energy:
                energy_after_raw = min(
                    initial_energy + forcing_energy * dt,
                    equilibrium_energy)
                recurrence_case = "below_equilibrium"
            else:
                energy_after_raw = equilibrium_energy + (
                    initial_energy - equilibrium_energy) / (
                        1 + contraction * dt)
                recurrence_case = "above_equilibrium"
            radius_after = ceil_sqrt_dyadic(
                energy_after_raw, RADIUS_BITS)
            cell_radius = max(radius, radius_after)
            if cell_radius <= bootstrap_radius:
                break
            bootstrap_radius = ceil_dyadic(cell_radius + rounding_pad)
        else:
            raise ValueError(
                f"n={n}, row={index}: scalar energy bootstrap did not close")

        h_margin = row["h_lo"] - cell_radius
        if h_margin <= 0:
            raise ValueError(f"n={n}, row={index}: h tube is not positive")
        minimum_h_margin = (h_margin if minimum_h_margin is None
                            else min(minimum_h_margin, h_margin))
        maximum_radius = max(maximum_radius, cell_radius)
        maximum_relative_radius = max(
            maximum_relative_radius, cell_radius / row["h_lo"])

        p_error: Fraction | None = None
        p_margin: Fraction | None = None
        sqrt_r_lower: Fraction | None = None
        slope_lipschitz: Fraction | None = None
        if x_lo > 0:
            if first_positive_boundary is None:
                first_positive_boundary = x_lo
            r_lower = (m * m * x_lo * h_lower
                       + (m + 1) * h_lower * (h_lower + m))
            sqrt_r_lower = floor_sqrt_dyadic(r_lower)
            if sqrt_r_lower <= 0:
                raise ValueError(f"n={n}, row={index}: zero sqrt lower bound")
            # We drop the negative ``-1/x`` term, hence this remains an upper
            # bound for ``|dF/dh|`` on the expanded cell.
            slope_lipschitz = a_upper / (
                2 * sqrt_r_lower * x_lo)
            p_error = defect + slope_lipschitz * cell_radius
            p_margin = -row["hp_hi"] - p_error
            if p_margin <= 0:
                raise ValueError(f"n={n}, row={index}: p tube loses p<0")
            minimum_p_margin = (p_margin if minimum_p_margin is None
                                else min(minimum_p_margin, p_margin))

        records.append({
            "index": index,
            "root_id": row["root_id"],
            "piece": list(current_piece),
            "x_lo": frac_text(x_lo),
            "x_hi": frac_text(x_hi),
            "entering_jump": frac_text(entering_jump),
            "invariant_radius": frac_text(invariant_radius),
            "h_lo": frac_text(row["h_lo"]),
            "h_hi": frac_text(row["h_hi"]),
            "hp_hi": frac_text(row["hp_hi"]),
            "branch_lower": frac_text(s_lower),
            "defect": frac_text(defect),
            "radius_before_jump": frac_text(radius_before_jump),
            "radius_at_cell_entry": frac_text(radius_at_cell_entry),
            "bootstrap_radius": frac_text(bootstrap_radius),
            "bootstrap_iterations": bootstrap_iterations,
            "h_lower": frac_text(h_lower),
            "h_upper": frac_text(h_upper),
            "r_upper": frac_text(r_upper),
            "sqrt_r_upper": frac_text(sqrt_r_upper),
            "a_upper": frac_text(a_upper),
            "contraction_numerator_lower": frac_text(d_lower),
            "contraction": frac_text(contraction),
            "initial_energy": frac_text(initial_energy),
            "forcing_energy": frac_text(forcing_energy),
            "equilibrium_energy": frac_text(equilibrium_energy),
            "recurrence_case": recurrence_case,
            "energy_after_raw": frac_text(energy_after_raw),
            "radius_after": frac_text(radius_after),
            "cell_radius": frac_text(cell_radius),
            "h_margin": frac_text(h_margin),
            "sqrt_r_lower": (None if sqrt_r_lower is None
                             else frac_text(sqrt_r_lower)),
            "r_lower": (None if sqrt_r_lower is None
                         else frac_text(r_lower)),
            "slope_lipschitz": (None if slope_lipschitz is None
                                else frac_text(slope_lipschitz)),
            "p_error": None if p_error is None else frac_text(p_error),
            "p_margin": None if p_margin is None else frac_text(p_margin),
        })
        radius = radius_after
        previous_piece = current_piece

    if first_positive_boundary is None or minimum_h_margin is None \
            or minimum_p_margin is None:
        raise ValueError(f"n={n}: incomplete path audit")
    unused_jumps = set(jumps) - {
        (Fraction(record["x_lo"]),
         tuple(records[i - 1]["piece"]), tuple(record["piece"]))
        for i, record in enumerate(records) if i > 0
        and records[i - 1]["piece"] != record["piece"]
    }
    if unused_jumps:
        raise ValueError(f"n={n}: {len(unused_jumps)} unused jump entries")

    return {
        "n": n,
        "segments": len(records),
        "first_positive_boundary": frac_text(first_positive_boundary),
        "jump_count": jump_count,
        "jump_sum": frac_text(jump_sum),
        "maximum_radius": frac_text(maximum_radius),
        "maximum_relative_radius": frac_text(maximum_relative_radius),
        "radius_at_400": frac_text(radius),
        "minimum_h_margin": frac_text(minimum_h_margin),
        "minimum_p_margin": frac_text(minimum_p_margin),
        "pass": True,
        "records": records,
    }


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("csv", type=Path)
    parser.add_argument("atlas", type=Path)
    parser.add_argument("jump_audit", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--check", action="store_true",
                        help="compare byte-for-byte with an existing output")
    args = parser.parse_args()

    paths = parse_paths(args.csv)
    jumps = load_jumps(args.jump_audit, args.csv, args.atlas)
    dimensions = [audit_dimension(n, paths[n], jumps[n]) for n in DIMENSIONS]
    payload = {
        "schema": 1,
        "method": "unit-first-integral scalar contraction",
        "decision_arithmetic": "exact rational with certified dyadic square roots",
        "sqrt_bits": SQRT_BITS,
        "radius_bits": RADIUS_BITS,
        "csv_sha256": sha256(args.csv),
        "atlas_npz_sha256": sha256(args.atlas),
        "jump_audit_sha256": sha256(args.jump_audit),
        "dimensions": dimensions,
        "all_tubes_positive": all(item["pass"] for item in dimensions),
        "interpretation": [
            "The scalar tube uses invariantError=I-1, not the larger second-order residual bound.",
            "RowsSound, h'=p inside each selected cell, and the physical CSV-to-Lean provenance are separate kernel obligations.",
            "Spline value jumps are charged at cell entry; exact knot continuity is not assumed.",
            "The p-tube starts at the first positive cell boundary; the exact tip and atlas agree at x=0.",
        ],
    }
    rendered = json.dumps(payload, indent=2, ensure_ascii=False) + "\n"
    if args.check:
        if not args.output.is_file():
            raise SystemExit(f"missing output for --check: {args.output}")
        if args.output.read_text(encoding="utf-8") != rendered:
            raise SystemExit(f"generated output differs: {args.output}")
        print(f"PASS: invariant tube audit matches {args.output}")
        return
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(rendered, encoding="utf-8", newline="\n")
    for item in dimensions:
        print(
            f"n={item['n']} segments={item['segments']} "
            f"max_radius={float(Fraction(item['maximum_radius'])):.17g} "
            f"radius_400={float(Fraction(item['radius_at_400'])):.17g} "
            f"h_margin={float(Fraction(item['minimum_h_margin'])):.17g} "
            f"p_margin={float(Fraction(item['minimum_p_margin'])):.17g}"
        )
    print(f"PASS: wrote {args.output}")


if __name__ == "__main__":
    main()
