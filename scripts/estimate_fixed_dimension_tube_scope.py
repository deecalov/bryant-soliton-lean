#!/usr/bin/env python3
"""Scope estimate for a fixed-dimension kernel closure of the invariant tube.

The unconditional atlas-to-trajectory theorem for one integer dimension
``n`` only needs exact enclosures of the frozen atlas on the physical cells
of the ``n``-path of the invariant tube, not on all 103 016 two-dimensional
MPFI rows.  At a fixed integer ``n`` the atlas is a univariate polynomial per
cell, so the centered enclosure collapses to its one-dimensional ``x`` part.

This script measures that narrowed scope with exact arithmetic:

* which physical rows the four tube paths consume, by chart;
* whether the one-dimensional fixed-``n`` centered enclosure (the same exact
  fixed-point evaluator as ``prototype_centered_fixed.py`` with the
  degenerate ``n``-interval ``[n,n]``) already fits inside the printed bounds
  the recurrence cells were generated from;
* the two bootstrap slacks consumed by ``BryantVerification.scalarTubeCellStep``:
  the strict entry slack ``radiusAtEntry < bootstrapRadius``, which the Lean
  step requires and which is enforced here, and the non-strict
  ``cellRadius <= bootstrapRadius``, whose saturated cells are merely reported
  because the Lean proof absorbs them through the time direction instead;
* a cost projection from the measured bounded shared-SSA replay rows.

It is an external estimate, not a Lean theorem.
"""
from __future__ import annotations

import argparse
import csv
import gzip
import json
import re
import sys
from collections import Counter, defaultdict
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

from prototype_centered_fixed import Evaluator, Fixed  # noqa: E402

DIMENSIONS = (3, 4, 5, 6)
EXPECTED_CELLS = {3: 532, 4: 252, 5: 242, 6: 255}
DEFAULT_SOURCE = ROOT / "external" / "mpfi_box_certificate.csv.gz"
DEFAULT_ATLAS = ROOT / "external" / "mpfi_reproducer" / "results" / "atlas_data.bin"
DEFAULT_TUBE = ROOT / "external" / "INVARIANT_SHADOWING_TUBE_AUDIT.json"
DEFAULT_OUTPUT = ROOT / "external" / "FIXED_DIMENSION_TUBE_SCOPE.json"
PAYLOAD_DIR = ROOT / "BryantVerification" / "Generated" / "PhysicalTubePayloadChunks"

# Measured on this machine for the bounded shared-SSA 2-D production rows
# (docs/CONCRETE_ROWS_SOUND_ROADMAP.md): ~25-48 s direct trust=0 per row,
# 6 238 784 bytes .olean per row.
MEASURED_SECONDS_PER_ROW_2D = 30.0
MEASURED_OLEAN_BYTES_PER_ROW_2D = 6_238_784
OUTPUT_FIELDS = (
    ("res_lo", "res_hi"), ("invariant_lo", "invariant_hi"),
    ("h_lo", "h_hi"), ("hp_lo", "hp_hi"),
    ("k_rad_lo", "k_rad_hi"), ("k_orb_lo", "k_orb_hi"),
)
OUTPUT_NAMES = ("residual", "invariant", "h", "hp", "k_rad", "k_orb")


def dyadic(text: str) -> Fraction:
    return Fraction.from_float(float.fromhex(text))


def owns_n(lo: Fraction, hi: Fraction, n: int) -> bool:
    q = Fraction(n)
    if n == DIMENSIONS[-1]:
        return lo < q <= hi
    return lo <= q < hi


def load_paths(csv_path: Path) -> dict[int, list[dict]]:
    paths: dict[int, list[dict]] = {n: [] for n in DIMENSIONS}
    with gzip.open(csv_path, "rt", newline="") as handle:
        for source_index, raw in enumerate(csv.DictReader(handle)):
            nlo, nhi = dyadic(raw["n_lo"]), dyadic(raw["n_hi"])
            owners = [n for n in DIMENSIONS if owns_n(nlo, nhi, n)]
            if not owners:
                continue
            chart = int(raw["chart"])
            clo, chi = dyadic(raw["coord_lo"]), dyadic(raw["coord_hi"])
            if chart in (0, 1):
                xlo, xhi = clo, chi
            else:
                xlo, xhi = 1 / chi, 1 / clo
            domain_lo = (Fraction(0), Fraction(8), Fraction(12))[chart]
            domain_hi = (Fraction(8), Fraction(12), Fraction(400))[chart]
            xlo, xhi = max(xlo, domain_lo), min(xhi, domain_hi)
            if xlo >= xhi:
                continue
            row = {
                "source_index": source_index,
                "raw": raw,
                "root_id": int(raw["root_id"]),
                "chart": chart,
                "piece": (chart, int(raw["n_index"]), int(raw["coord_index"]),
                          int(raw["coord_index_2"])),
                "x_lo": xlo,
                "x_hi": xhi,
                "coord_lo": clo,
                "coord_hi": chi,
                "coord_clipped": (clo, chi) != (
                    (xlo, xhi) if chart in (0, 1) else (1 / xhi, 1 / xlo)),
                "h_lo": dyadic(raw["h_lo"]),
                "h_hi": dyadic(raw["h_hi"]),
                "hp_hi": dyadic(raw["hp_hi"]),
                "invariant_radius": max(abs(dyadic(raw["invariant_lo"])),
                                        abs(dyadic(raw["invariant_hi"]))),
            }
            for n in owners:
                paths[n].append(dict(row))
    for n, rows in paths.items():
        rows.sort(key=lambda row: (row["x_lo"], row["x_hi"], row["root_id"]))
        if len(rows) != EXPECTED_CELLS[n]:
            raise ValueError(f"n={n}: {len(rows)} rows, expected {EXPECTED_CELLS[n]}")
        for left, right in zip(rows, rows[1:]):
            if left["x_hi"] != right["x_lo"]:
                raise ValueError(f"n={n}: path gap at {left['x_hi']}")
    return paths


def payload_source_indices(n: int) -> list[int]:
    """Source indices recorded in the kernel-checked payload chunks."""
    result: list[int] = []
    directory = PAYLOAD_DIR / f"N{n}"
    for path in sorted(directory.glob("Chunk*.lean")):
        text = path.read_text(encoding="utf-8")
        result.extend(int(m) for m in re.findall(r"sourceIndex := (\d+)", text))
    return result


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, default=DEFAULT_SOURCE)
    parser.add_argument("--atlas", type=Path, default=DEFAULT_ATLAS)
    parser.add_argument("--tube", type=Path, default=DEFAULT_TUBE)
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT)
    parser.add_argument("--precision", type=int, default=96)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()

    paths = load_paths(args.source)
    tube = json.loads(args.tube.read_text(encoding="utf-8"))
    tube_by_n = {item["n"]: item for item in tube["dimensions"]}

    fixed = Fixed(args.precision)
    evaluator = Evaluator(fixed, args.atlas)
    nn_count, nxt_count, nz_count, _, _ = evaluator.counts

    report: dict = {
        "schema": 1,
        "precision": args.precision,
        "dimensions": {},
    }
    all_sources: set[int] = set()
    all_pieces: set[tuple] = set()
    all_strict = True
    total_fit = Counter()
    total_rows = 0

    for n in DIMENSIONS:
        rows = paths[n]
        records = tube_by_n[n]["records"]
        if len(records) != len(rows):
            raise ValueError(f"n={n}: tube records {len(records)} vs rows {len(rows)}")
        # Cross-check the path against the recurrence JSON and payload chunks.
        for index, (row, record) in enumerate(zip(rows, records)):
            if Fraction(record["x_lo"]) != row["x_lo"] or tuple(record["piece"]) != row["piece"]:
                raise ValueError(f"n={n}, index={index}: path/recurrence mismatch")
        payload_sources = payload_source_indices(n)
        if payload_sources != [row["source_index"] for row in rows]:
            raise ValueError(f"n={n}: payload source indices differ from path")

        # `scalarTubeCellStep` needs a strict entry slack; a saturated
        # `cellRadius = bootstrapRadius` is instead absorbed by the strict
        # time-direction argument of `gronwallBound_neg_lt_of_lt_dt`.
        strict_failures = [
            record["index"] for record in records
            if not Fraction(record["cell_radius"]) < Fraction(record["bootstrap_radius"])
        ]
        entry_failures = [
            record["index"] for record in records
            if not Fraction(record["radius_at_cell_entry"]) <
            Fraction(record["bootstrap_radius"])
        ]
        if entry_failures:
            raise ValueError(
                f"n={n}: radiusAtEntry < bootstrapRadius fails on {entry_failures}")
        all_strict = all_strict and not strict_failures

        charts = Counter(row["chart"] for row in rows)
        pieces = {row["piece"] for row in rows}
        n_cells = {row["piece"][1] for row in rows}
        all_sources.update(row["source_index"] for row in rows)
        all_pieces.update(pieces)
        # Atlas words needed at fixed n: one n-cell slab per chart family.
        tip_words = 4 * 6 * len({(p[1], p[2]) for p in pieces if p[0] in (0, 1)})
        tail_words = 4 * 6 * len({(p[1], p[3] if p[0] == 1 else p[2]) for p in pieces if p[0] in (1, 2)})

        fit_counts = Counter()
        component_failures: dict[str, list[int]] = defaultdict(list)
        width_ratios: dict[str, list[float]] = defaultdict(list)
        variant_fit = Counter()
        operations_before = fixed.operations
        for index, row in enumerate(rows):
            raw = row["raw"]
            outputs = evaluator.centered(raw, n_bounds=(float(n), float(n)))
            row_fit = True
            for value, (lo, hi), name in zip(outputs, OUTPUT_FIELDS, OUTPUT_NAMES):
                fits = fixed.fits_binary64(value, float.fromhex(raw[lo]), float.fromhex(raw[hi]))
                if not fits:
                    component_failures[name].append(index)
                if name in ("invariant", "h", "hp"):
                    row_fit = row_fit and fits
                printed_width = dyadic(raw[hi]) - dyadic(raw[lo])
                own_width = Fraction(value[1] - value[0], fixed.scale)
                if printed_width > 0:
                    width_ratios[name].append(float(own_width / printed_width))
            if row_fit:
                fit_counts["invariant_h_hp"] += 1
            # Coarser enclosure variants, recorded to justify the certificate
            # format: only the second-order centered form is viable.
            clo, chi = float.fromhex(raw["coord_lo"]), float.fromhex(raw["coord_hi"])
            cm = 0.5 * (clo + chi)
            nf = float(n)
            full = evaluator.outputs(raw, evaluator.Var(nf, nf, 0),
                                     evaluator.Var(clo, chi, 1))
            mid = evaluator.outputs(raw, evaluator.Var(nf, nf, 0),
                                    evaluator.Var(cm, cm, 1))
            dx = fixed.sub(fixed.interval(clo, chi), fixed.point(cm))
            for vname, vals in (
                ("natural", [component.v for component in full]),
                ("first_order", [fixed.add(m.v, fixed.mul(f.x, dx))
                                 for m, f in zip(mid, full)]),
            ):
                ok = all(
                    fixed.fits_binary64(value, float.fromhex(raw[lo]),
                                        float.fromhex(raw[hi]))
                    for value, (lo, hi), name in zip(vals, OUTPUT_FIELDS,
                                                     OUTPUT_NAMES)
                    if name in ("invariant", "h", "hp"))
                if ok:
                    variant_fit[vname] += 1
            total_rows += 1
        total_fit["invariant_h_hp"] += fit_counts["invariant_h_hp"]
        operations = fixed.operations - operations_before

        report["dimensions"][str(n)] = {
            "cells": len(rows),
            "charts": {"tip": charts[0], "blend": charts[1], "tail": charts[2]},
            "unique_pieces": len(pieces),
            "unique_n_cells": sorted(n_cells),
            "atlas_words_tip_family": tip_words,
            "atlas_words_tail_family": tail_words,
            "clipped_coordinate_rows": sum(1 for row in rows if row["coord_clipped"]),
            "strict_cell_radius_lt_bootstrap": not strict_failures,
            "saturated_cells": strict_failures,
            "strict_radius_at_entry_lt_bootstrap": True,
            "fixed_n_1d_centered": {
                "rows_fitting_invariant_h_hp": fit_counts["invariant_h_hp"],
                "coarser_variants_rows_fitting_invariant_h_hp": {
                    "natural": variant_fit["natural"],
                    "first_order_centered": variant_fit["first_order"],
                },
                "component_failures": {k: len(v) for k, v in component_failures.items()},
                "component_failure_indices_head": {k: v[:10] for k, v in component_failures.items()},
                "median_width_ratio_1d_over_printed": {
                    k: sorted(v)[len(v) // 2] for k, v in width_ratios.items() if v},
                "max_width_ratio_1d_over_printed": {
                    k: max(v) for k, v in width_ratios.items() if v},
                "interval_operations": operations,
            },
        }

    unique_rows = len(all_sources)
    report["summary"] = {
        "tube_cells": sum(EXPECTED_CELLS.values()),
        "unique_source_rows": unique_rows,
        "unique_spline_pieces": len(all_pieces),
        "rows_fitting_invariant_h_hp": total_fit["invariant_h_hp"],
        "rows_total": total_rows,
        "all_cells_strict_cell_radius_slack": all_strict,
        "all_cells_strict_entry_slack": True,
        "atlas_knot_counts": {"n": nn_count, "xt": nxt_count, "z": nz_count},
        "projection_2d_shared_ssa_format": {
            "seconds_per_row": MEASURED_SECONDS_PER_ROW_2D,
            "olean_bytes_per_row": MEASURED_OLEAN_BYTES_PER_ROW_2D,
            "cpu_hours": unique_rows * MEASURED_SECONDS_PER_ROW_2D / 3600,
            "olean_gib": unique_rows * MEASURED_OLEAN_BYTES_PER_ROW_2D / 2 ** 30,
        },
        "projection_all_rows_for_comparison": {
            "cpu_hours": 103_016 * MEASURED_SECONDS_PER_ROW_2D / 3600,
            "olean_gib": 103_016 * MEASURED_OLEAN_BYTES_PER_ROW_2D / 2 ** 30,
        },
    }
    rendered = json.dumps(report, indent=2, ensure_ascii=False) + "\n"
    if args.check:
        if not args.output.is_file() or args.output.read_text(encoding="utf-8") != rendered:
            raise SystemExit(f"scope estimate differs or is missing: {args.output}")
        print(f"PASS: fixed-dimension tube scope matches {args.output}")
        return 0
    args.output.write_text(rendered, encoding="utf-8", newline="\n")
    print(json.dumps(report["summary"], indent=2))
    for n in DIMENSIONS:
        item = report["dimensions"][str(n)]
        print(f"n={n} cells={item['cells']} charts={item['charts']} pieces={item['unique_pieces']} "
              f"strict={item['strict_cell_radius_lt_bootstrap']} "
              f"fit={item['fixed_n_1d_centered']['rows_fitting_invariant_h_hp']} "
              f"fails={item['fixed_n_1d_centered']['component_failures']}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
