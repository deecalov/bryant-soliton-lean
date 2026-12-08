#!/usr/bin/env python3
"""Generate three concrete exact midpoint evaluator obligations (one/chart)."""
from __future__ import annotations

import argparse
import csv
import gzip
import struct
from fractions import Fraction
from pathlib import Path

from generate_lean_mpfi_rows import EXPECTED_HEADER, float_bits
from generate_lean_mpfi_evaluator_rows import host_midpoint_bits


SAMPLES = (
    ("tip", 0, 0, 0),
    ("blend", 27_601, 53, 465),
    ("tail", 89_240, 174, 152),
)


def load_atlas(path: Path):
    payload = path.read_bytes()
    if payload[:8] != b"BMSPLN01":
        raise ValueError("unexpected atlas magic")
    counts = struct.unpack_from("<5Q", payload, 8)
    offset = 48
    bit_arrays = []
    value_arrays = []
    for count in counts:
        words = list(struct.unpack_from(f"<{count}Q", payload, offset))
        bit_arrays.append(words)
        value_arrays.append([
            Fraction.from_float(struct.unpack("<d", struct.pack("<Q", word))[0])
            for word in words
        ])
        offset += 8 * count
    return counts, bit_arrays, value_arrays


def load_rows(path: Path):
    wanted = {item[1] for item in SAMPLES}
    output = {}
    with gzip.open(path, "rt", encoding="ascii", newline="") as handle:
        reader = csv.DictReader(handle)
        if tuple(reader.fieldnames or ()) != EXPECTED_HEADER:
            raise ValueError("unexpected CSV schema")
        for index, row in enumerate(reader):
            if index in wanted:
                output[index] = row
    if output.keys() != wanted:
        raise ValueError("missing sample rows")
    return output


def fraction_lean(value: Fraction) -> str:
    return f"({value.numerator} : ℚ) / {value.denominator}"


def exact_outputs(row, counts, arrays):
    nn, nxt, nz, _, _ = counts
    n_knots, x_knots, z_knots, tip_coefficients, tail_coefficients = arrays
    xs, zs = nxt - 1, nz - 1

    def coefficient(table, a, ni, k, ci):
        stride = xs if table is tip_coefficients else zs
        return table[(((a * (nn - 1) + ni) * 6 + k) * stride + ci)]

    def coefficients(table, ni, ci, n):
        dn = n - n_knots[ni]
        return [
            ((coefficient(table, 0, ni, k, ci) * dn +
              coefficient(table, 1, ni, k, ci)) * dn +
             coefficient(table, 2, ni, k, ci)) * dn +
            coefficient(table, 3, ni, k, ci)
            for k in range(6)
        ]

    def quintic(table, ni, ci, n, coordinate):
        c = coefficients(table, ni, ci, n)
        knot = x_knots[ci] if table is tip_coefficients else z_knots[ci]
        delta = coordinate - knot
        value = ((((c[0] * delta + c[1]) * delta + c[2]) * delta + c[3])
                 * delta + c[4]) * delta + c[5]
        first = (((5 * c[0] * delta + 4 * c[1]) * delta + 3 * c[2])
                 * delta + 2 * c[3]) * delta + c[4]
        second = ((20 * c[0] * delta + 12 * c[1]) * delta + 6 * c[2])
        second = second * delta + 2 * c[3]
        return value, first, second

    def tip_state(ni, ci, n, x):
        g, gp, gpp = quintic(tip_coefficients, ni, ci, n, x)
        sigma = -(n - 2) ** 2 / (n * (n - 1))
        h = 1 + sigma * x + x * x * g
        hp = sigma + 2 * x * g + x * x * gp
        hpp = 2 * g + 4 * x * gp + x * x * gpp
        return h, hp, hpp, g, sigma, Fraction(0)

    def tail_state(ni, ci, n, z):
        q, qp, qpp = quintic(tail_coefficients, ni, ci, n, z)
        b1 = (5 - n) / (n - 2)
        h_cap = 1 + b1 * z + z * z * q
        hz = b1 + 2 * z * q + z * z * qp
        hzz = 2 * q + 4 * z * qp + z * z * qpp
        h = z * h_cap
        hp = -z * z * (h_cap + z * hz)
        hpp = 2 * z ** 3 * h_cap + 4 * z ** 4 * hz + z ** 5 * hzz
        return h, hp, hpp, h_cap, hz, hzz

    n_lower = struct.unpack("<d", struct.pack("<Q", float_bits(row["n_lo"])))[0]
    n_upper = struct.unpack("<d", struct.pack("<Q", float_bits(row["n_hi"])))[0]
    x_lower = struct.unpack("<d", struct.pack("<Q", float_bits(row["coord_lo"])))[0]
    x_upper = struct.unpack("<d", struct.pack("<Q", float_bits(row["coord_hi"])))[0]
    n = Fraction.from_float(0.5 * (n_lower + n_upper))
    x = Fraction.from_float(0.5 * (x_lower + x_upper))
    ni, ci = int(row["n_index"]), int(row["coord_index"])
    chart = int(row["chart"])

    if chart == 0:
        h, hp, hpp, auxiliary, auxiliary_first, _ = tip_state(ni, ci, n, x)
    elif chart == 2:
        h, hp, hpp, auxiliary, auxiliary_first, auxiliary_second = tail_state(
            ni, ci, n, x
        )
    else:
        tip = tip_state(ni, ci, n, x)
        tail = tail_state(ni, int(row["coord_index_2"]), n, 1 / x)
        s = (x - 8) / 4
        w = s ** 3 * (10 - 15 * s + 6 * s * s)
        w1 = Fraction(15, 2) * s * s * (s - 1) ** 2
        w2 = Fraction(15, 4) * s * (s - 1) * (2 * s - 1)
        h = (1 - w) * tip[0] + w * tail[0]
        hp = (1 - w) * tip[1] + w * tail[1] + w1 * (tail[0] - tip[0])
        hpp = ((1 - w) * tip[2] + w * tail[2] +
               2 * w1 * (tail[1] - tip[1]) + w2 * (tail[0] - tip[0]))
        auxiliary = auxiliary_first = auxiliary_second = Fraction(0)

    m, m2 = n - 2, (n - 2) ** 2
    if chart == 2:
        z = x
        f = (2 * z * z * auxiliary * auxiliary_second +
             6 * z * auxiliary * auxiliary_first +
             (5 - n) * auxiliary * auxiliary -
             (m * auxiliary_first + z * z * auxiliary_first * auxiliary_first))
        residual = (z + 1) ** 2 * f / m
        k_rad = -hp / m2
        u = z - z * z * auxiliary
        k_orb = u / m2
        scalar = 2 * (n - 1) * k_rad + (n - 1) * m * k_orb
        inside = m + z * ((1 - m) * auxiliary + z * auxiliary_first)
        invariant = scalar + inside * inside / (m2 * auxiliary) - 1
    else:
        raw = (2 * x * x * h * hpp - m * h * (h - 1) -
               x * hp * (x * hp - m))
        residual = (x + 1) ** 2 * raw / m
        k_rad = -hp / m2
        u = -auxiliary_first - x * auxiliary if chart == 0 else (1 - h) / x
        k_orb = u / m2
        scalar = 2 * (n - 1) * k_rad + (n - 1) * m * k_orb
        invariant = scalar + x * (m * u - hp) ** 2 / (m2 * h) - 1
    return residual, invariant, h, hp, k_rad, k_orb


def coefficient_cases(bit_arrays, cells, table_index, stride, nn):
    table = bit_arrays[table_index]
    lines = []
    for ni, ci in cells:
        for a in range(4):
            for k in range(6):
                index = (((a * (nn - 1) + ni) * 6 + k) * stride + ci)
                lines.append(f"  | {a}, {ni}, {k}, {ci} => binary64RatFull {table[index]}")
    lines.append("  | _, _, _, _ => 0")
    return "\n".join(lines)


def knot_cases(words, indices):
    lines = [f"  | {index} => binary64RatFull {words[index]}" for index in sorted(indices)]
    lines.append("  | _ => 0")
    return "\n".join(lines)


def generate(source: Path, atlas: Path) -> str:
    rows = load_rows(source)
    counts, bit_arrays, value_arrays = load_atlas(atlas)
    nn, nxt, nz, _, _ = counts
    tip_cells = {(int(rows[index]["n_index"]), int(rows[index]["coord_index"]))
                 for index in (0, 27_601)}
    tail_cells = {
        (int(rows[27_601]["n_index"]), int(rows[27_601]["coord_index_2"])),
        (int(rows[89_240]["n_index"]), int(rows[89_240]["coord_index"])),
    }
    n_indices = {cell[0] for cell in tip_cells | tail_cells}
    tip_indices = {cell[1] for cell in tip_cells}
    tail_indices = {cell[1] for cell in tail_cells}

    sample_blocks = []
    for name, index, chunk, offset in SAMPLES:
        row = rows[index]
        chart = int(row["chart"])
        ni, ci = int(row["n_index"]), int(row["coord_index"])
        if chart == 0:
            address = f".tip ⟨{ni}, by decide⟩ ⟨{ci}, by decide⟩"
        elif chart == 1:
            ci2 = int(row["coord_index_2"])
            address = (f".blend ⟨{ni}, by decide⟩ ⟨{ci}, by decide⟩ "
                       f"⟨{ci2}, by decide⟩")
        else:
            address = f".tail ⟨{ni}, by decide⟩ ⟨{ci}, by decide⟩"
        sample_blocks.append(f"""
set_option maxRecDepth 100000 in
private abbrev {name}RawRow : RawRow :=
  MPFIRowChunks.Chunk{chunk:03d}.rows.get ⟨{offset}, by decide⟩
set_option maxRecDepth 100000 in
private abbrev {name}Metadata : EvaluatorMetadata :=
  MPFIEvaluatorChunks.Chunk{chunk:03d}.metadata.get ⟨{offset}, by decide⟩
def {name}Box : MPFIBox := {name}RawRow.toBox
def {name}Address : CellAddress := {address}
def {name}Program := ExactSplineProgram.outputs samplePayload {name}Address
set_option maxRecDepth 100000 in
def {name}Domain : MPFIChart := midpointDomain {name}RawRow {name}Metadata
set_option maxRecDepth 100000 in
def {name}Point : FrozenAtlasPoint := midpointPoint {name}RawRow {name}Metadata

set_option maxRecDepth 100000 in
theorem {name}_metadata_address :
    {name}Metadata.address? {chart} = some {name}Address := by
  rfl

theorem {name}_n_midpoint_voronoi :
    let midpoint := {name}Metadata.nMidpoint
    (binary64Rat (midpoint.midpointBits - 1) + midpoint.storedValue) / 2 ≤
        midpoint.exactAverage ∧
      midpoint.exactAverage ≤
        (midpoint.storedValue + binary64Rat (midpoint.midpointBits + 1)) / 2 :=
  {name}Metadata.nMidpoint.voronoi_bounds

theorem {name}_coordinate_midpoint_voronoi :
    let midpoint := {name}Metadata.coordinateMidpoint
    (binary64Rat (midpoint.midpointBits - 1) + midpoint.storedValue) / 2 ≤
        midpoint.exactAverage ∧
      midpoint.exactAverage ≤
        (midpoint.storedValue + binary64Rat (midpoint.midpointBits + 1)) / 2 :=
  {name}Metadata.coordinateMidpoint.voronoi_bounds

/-- This is the exact, deliberately visible remaining evaluator obligation
for the representative row.  Supplying a kernel-checked interval replay and
the row-fit comparison produces the pointwise `RowsSound` fact. -/
theorem {name}_midpoint_enclosed_of
    (intervals : ExactSplineProgram.ObservableExprs.Intervals)
    (intervalEval : {name}Program.intervalEval {name}Domain = some intervals)
    (fits : intervals.Fits {name}Box) :
    {name}Box.Encloses ⟨{name}Program.observables⟩ {name}Point := by
  apply ExactSplineProgram.ObservableExprs.encloses_of_intervalEval_fits_on
    {name}Program {name}Box {name}Domain intervals
    intervalEval fits {name}Point
  · exact midpointDomain_n_contains {name}RawRow {name}Metadata
  · exact midpointDomain_coordinate_contains {name}RawRow {name}Metadata
""")

    imports = "\n".join(
        f"import BryantVerification.Generated.MPFIRowChunks.Chunk{chunk:03d}\n"
        f"import BryantVerification.Generated.MPFIEvaluatorChunks.Chunk{chunk:03d}"
        for _, _, chunk, _ in SAMPLES
    )
    return f"""import BryantVerification.MPFIEvaluatorSemantics
{imports}

/-! Generated bindings for one exact midpoint evaluator obligation in every chart.

The generator emits the exact atlas coefficient payload needed by these three
rows, but intentionally leaves the potentially expensive rational interval
normalization as an explicit `intervalEval` premise.  No external arithmetic is
silently promoted to a Lean theorem. -/

namespace BryantVerification.MPFIKernel.MPFIEvaluatorSamples

open MPFIRowFormat MPFIEvaluator
open BryantVerification.Generated

def sampleNKnot : Nat → ℚ
{knot_cases(bit_arrays[0], n_indices)}

def sampleTipKnot : Nat → ℚ
{knot_cases(bit_arrays[1], tip_indices)}

def sampleTailKnot : Nat → ℚ
{knot_cases(bit_arrays[2], tail_indices)}

def sampleTipCoefficient : Nat → Nat → Nat → Nat → ℚ
{coefficient_cases(bit_arrays, tip_cells, 3, nxt - 1, nn)}

def sampleTailCoefficient : Nat → Nat → Nat → Nat → ℚ
{coefficient_cases(bit_arrays, tail_cells, 4, nz - 1, nn)}

def samplePayload : ExactSplinePayload where
  nKnot := sampleNKnot
  tipKnot := sampleTipKnot
  tailKnot := sampleTailKnot
  tipCoefficient := sampleTipCoefficient
  tailCoefficient := sampleTailCoefficient

def midpointDomain (row : RawRow) (metadata : EvaluatorMetadata) : MPFIChart where
  chartId := row.chart
  nRange := ⟨binary64Rat metadata.nMidpointBits,
    binary64Rat metadata.nMidpointBits⟩
  coordinateRange := ⟨binary64Rat metadata.coordinateMidpointBits,
    binary64Rat metadata.coordinateMidpointBits⟩

def midpointPoint (row : RawRow) (metadata : EvaluatorMetadata) : FrozenAtlasPoint where
  chartId := row.chart
  n := binary64Rat metadata.nMidpointBits
  coordinate := binary64Rat metadata.coordinateMidpointBits

theorem midpointDomain_n_contains (row : RawRow) (metadata : EvaluatorMetadata) :
    (midpointDomain row metadata).nRange.Contains
      (midpointPoint row metadata).n := ⟨le_rfl, le_rfl⟩

theorem midpointDomain_coordinate_contains (row : RawRow)
    (metadata : EvaluatorMetadata) :
    (midpointDomain row metadata).coordinateRange.Contains
      (midpointPoint row metadata).coordinate := ⟨le_rfl, le_rfl⟩

{"".join(sample_blocks)}

end BryantVerification.MPFIKernel.MPFIEvaluatorSamples
"""


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("source", type=Path)
    parser.add_argument("atlas", type=Path)
    parser.add_argument("target", type=Path)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    expected = generate(args.source, args.atlas)
    if args.check:
        if not args.target.exists() or args.target.read_text(encoding="utf-8") != expected:
            raise SystemExit(f"stale generated file: {args.target}")
        print("PASS: three exact evaluator midpoint obligations")
        return 0
    args.target.parent.mkdir(parents=True, exist_ok=True)
    args.target.write_text(expected, encoding="utf-8", newline="\n")
    print(f"wrote {args.target}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
