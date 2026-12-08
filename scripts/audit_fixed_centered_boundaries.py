#!/usr/bin/env python3
"""Audit half-open/right-cell boundary replays against printed row ranges.

The recorded C++ cell is used on a closed box.  The exact atlas selector,
however, assigns a shared knot to the cell on its right.  For every selector
address intersecting a row, this script restricts the evaluation rectangle to
the corresponding face or one-ULP halo sliver and reruns the centered AD2
formula with that address's coefficient block.  Reciprocal blend boundaries
are enclosed by the two adjacent binary64 numbers around `1 / z_knot`.

This is an external design/audit tool.  Generated Lean modules replay the
same finite rectangles; this script alone is not a kernel theorem.
"""
from __future__ import annotations

import argparse
import bisect
import csv
import gzip
import math
import struct
import sys
import time
from fractions import Fraction
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from prototype_centered_fixed import Evaluator, Fixed, OUTPUT_FIELDS  # noqa: E402


def direct_owner(knots: tuple[float, ...], value: float) -> int:
    return min(max(bisect.bisect_right(knots, value) - 1, 0), len(knots) - 2)


def fraction_owner(knots: tuple[float, ...], value: Fraction) -> int:
    lower, upper = 0, len(knots)
    while lower < upper:
        middle = (lower + upper) // 2
        if Fraction.from_float(knots[middle]) <= value:
            lower = middle + 1
        else:
            upper = middle
    return min(max(lower - 1, 0), len(knots) - 2)


def direct_candidates(knots: tuple[float, ...], lower: float,
                      upper: float) -> range:
    return range(direct_owner(knots, lower), direct_owner(knots, upper) + 1)


def restrict_direct(knots: tuple[float, ...], intended: int, target: int,
                    lower: float, upper: float) -> tuple[float, float]:
    if target == intended:
        return lower, upper
    if target > intended:
        return max(lower, knots[target]), upper
    return lower, min(upper, knots[intended])


def fraction_binary64_bracket(value: Fraction) -> tuple[float, float]:
    nearest = float(value)
    exact = Fraction.from_float(nearest)
    if exact < value:
        return nearest, math.nextafter(nearest, math.inf)
    if value < exact:
        return math.nextafter(nearest, -math.inf), nearest
    return nearest, nearest


def candidate_cases(evaluator: Evaluator, row: dict[str, str]):
    chart = int(row["chart"])
    intended_n = int(row["n_index"])
    intended_c = int(row["coord_index"])
    intended_c2 = int(row["coord_index_2"])
    nlo, nhi = float.fromhex(row["n_lo"]), float.fromhex(row["n_hi"])
    clo, chi = float.fromhex(row["coord_lo"]), float.fromhex(row["coord_hi"])
    n_candidates = direct_candidates(evaluator.nk, nlo, nhi)
    if chart == 0:
        coordinate_candidates = direct_candidates(evaluator.xk, clo, chi)
        addresses = ((n, c, -1) for n in n_candidates
                     for c in coordinate_candidates)
    elif chart == 2:
        coordinate_candidates = direct_candidates(evaluator.zk, clo, chi)
        addresses = ((n, c, -1) for n in n_candidates
                     for c in coordinate_candidates)
    else:
        x_candidates = direct_candidates(evaluator.xk, clo, chi)
        zlower = Fraction(1, 1) / Fraction.from_float(chi)
        zupper = Fraction(1, 1) / Fraction.from_float(clo)
        z_candidates = range(fraction_owner(evaluator.zk, zlower),
                             fraction_owner(evaluator.zk, zupper) + 1)
        addresses = ((n, x, z) for n in n_candidates
                     for x in x_candidates for z in z_candidates)
    intended = intended_n, intended_c, intended_c2
    for target in addresses:
        if target == intended:
            continue
        nbounds = restrict_direct(evaluator.nk, intended_n, target[0], nlo, nhi)
        if chart == 0:
            cbounds = restrict_direct(evaluator.xk, intended_c, target[1], clo, chi)
        elif chart == 2:
            cbounds = restrict_direct(evaluator.zk, intended_c, target[1], clo, chi)
        else:
            direct = restrict_direct(evaluator.xk, intended_c, target[1], clo, chi)
            lower, upper = direct
            if target[2] > intended_c2:
                _, cutoff_upper = fraction_binary64_bracket(
                    Fraction(1, 1) / Fraction.from_float(evaluator.zk[target[2]]))
                upper = min(upper, cutoff_upper)
            elif target[2] < intended_c2:
                cutoff_lower, _ = fraction_binary64_bracket(
                    Fraction(1, 1) / Fraction.from_float(evaluator.zk[intended_c2]))
                lower = max(lower, cutoff_lower)
            cbounds = lower, upper
        if nbounds[0] <= nbounds[1] and cbounds[0] <= cbounds[1]:
            yield target, nbounds, cbounds


def float_bits(value: float) -> int:
    return struct.unpack("<Q", struct.pack("<d", value))[0]


def boundary_record(index: int, target: tuple[int, int, int],
                    nbounds: tuple[float, float],
                    cbounds: tuple[float, float]):
    nm = 0.5 * (nbounds[0] + nbounds[1])
    cm = 0.5 * (cbounds[0] + cbounds[1])
    return (index, target,
            (float_bits(nbounds[0]), float_bits(nbounds[1]),
             float_bits(cbounds[0]), float_bits(cbounds[1]),
             float_bits(nm), float_bits(cm)))


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--source", type=Path,
                        default=Path("external/mpfi_box_certificate.csv.gz"))
    parser.add_argument("--atlas", type=Path,
                        default=Path("external/mpfi_reproducer/results/atlas_data.bin"))
    parser.add_argument("--precision", type=int, default=192)
    parser.add_argument("--start", type=int, default=0)
    parser.add_argument("--count", type=int, default=512)
    args = parser.parse_args()
    fixed = Fixed(args.precision)
    evaluator = Evaluator(fixed, args.atlas)
    started = time.perf_counter()
    rows = cases = failed = 0
    examples = []
    with gzip.open(args.source, "rt", encoding="ascii", newline="") as handle:
        for index, row in enumerate(csv.DictReader(handle)):
            if index < args.start:
                continue
            if rows >= args.count:
                break
            for target, nbounds, cbounds in candidate_cases(evaluator, row):
                outputs = evaluator.centered(row, nbounds, cbounds, target)
                checks = [
                    fixed.fits_binary64(value, float.fromhex(row[lower]),
                                        float.fromhex(row[upper]))
                    for value, (lower, upper) in zip(outputs, OUTPUT_FIELDS)
                ]
                cases += 1
                if not all(checks):
                    failed += 1
                    if len(examples) < 20:
                        examples.append((index, target, nbounds, cbounds,
                                         [i for i, ok in enumerate(checks) if not ok]))
            rows += 1
    elapsed = time.perf_counter() - started
    print(f"precision={args.precision} rows={rows} boundary_cases={cases} "
          f"failed={failed} ops={fixed.operations} seconds={elapsed:.3f}")
    if examples:
        print("first_failures=", examples)
    return 0 if failed == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
