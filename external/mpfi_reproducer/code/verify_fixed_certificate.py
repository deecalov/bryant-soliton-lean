#!/usr/bin/env python3
"""Exact audit for the corrected MPFI leaf certificate.

All CSV binary64 values are canonical hexadecimal literals and are converted
to exact dyadic Fractions.  Coverage and extrema checks therefore contain no
floating-point aggregation step.
"""
from __future__ import annotations

import argparse
import csv
import gzip
import hashlib
import json
import struct
from collections import defaultdict
from fractions import Fraction
from pathlib import Path
from typing import IO, Iterable


FLOAT_FIELDS = (
    "n_lo", "n_hi", "coord_lo", "coord_hi",
    "res_lo", "res_hi", "invariant_lo", "invariant_hi",
    "h_lo", "h_hi", "hp_lo", "hp_hi",
    "k_rad_lo", "k_rad_hi", "k_orb_lo", "k_orb_hi",
)
REC = struct.Struct("<5i4d")


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for block in iter(lambda: handle.read(1 << 20), b""):
            digest.update(block)
    return digest.hexdigest()


def exact_hex(text: str) -> Fraction:
    return Fraction.from_float(float.fromhex(text))


def open_csv(path: Path) -> IO[str]:
    if path.suffix == ".gz":
        return gzip.open(path, "rt", encoding="ascii", newline="")
    return path.open("r", encoding="ascii", newline="")


def read_rows(path: Path) -> list[dict[str, object]]:
    rows: list[dict[str, object]] = []
    with open_csv(path) as handle:
        reader = csv.DictReader(handle)
        missing = set(FLOAT_FIELDS).difference(reader.fieldnames or ())
        if missing:
            raise ValueError(f"missing CSV fields: {sorted(missing)}")
        for raw in reader:
            row: dict[str, object] = {
                key: int(raw[key])
                for key in (
                    "root_id", "chart", "n_index", "coord_index",
                    "coord_index_2", "depth",
                )
            }
            try:
                row.update({key: exact_hex(raw[key]) for key in FLOAT_FIELDS})
            except ValueError as exc:
                bad = {
                    key: raw[key]
                    for key in FLOAT_FIELDS
                    if not raw[key].lower().lstrip("-").startswith("0x")
                }
                raise ValueError(
                    f"invalid endpoint encoding at CSV line {reader.line_num}: {bad}"
                ) from exc
            rows.append(row)
    return rows


def read_seeds(path: Path) -> list[dict[str, object]]:
    rows: list[dict[str, object]] = []
    with path.open("rb") as handle:
        if handle.read(8) != b"BMBOX001":
            raise ValueError("unexpected seed-box magic")
        count = struct.unpack("<Q", handle.read(8))[0]
        for root_id in range(count):
            chart, ni, ci, ci2, depth, nlo, nhi, clo, chi = REC.unpack(
                handle.read(REC.size)
            )
            rows.append({
                "root_id": root_id,
                "chart": chart,
                "n_index": ni,
                "coord_index": ci,
                "coord_index_2": ci2,
                "depth": depth,
                "n_lo": Fraction.from_float(nlo),
                "n_hi": Fraction.from_float(nhi),
                "coord_lo": Fraction.from_float(clo),
                "coord_hi": Fraction.from_float(chi),
            })
        if handle.read(1):
            raise ValueError("trailing seed-box data")
    return rows


def interiors_overlap(a: dict[str, object], b: dict[str, object]) -> bool:
    return (
        max(a["n_lo"], b["n_lo"]) < min(a["n_hi"], b["n_hi"])
        and max(a["coord_lo"], b["coord_lo"])
        < min(a["coord_hi"], b["coord_hi"])
    )


def audit_coverage(
    leaves: Iterable[dict[str, object]], seeds: list[dict[str, object]]
) -> dict[str, object]:
    grouped: dict[int, list[dict[str, object]]] = defaultdict(list)
    for leaf in leaves:
        grouped[int(leaf["root_id"])].append(leaf)

    missing_roots = 0
    outside = 0
    overlap_pairs = 0
    area_mismatches = 0
    metadata_mismatches = 0
    max_children = 0
    for seed in seeds:
        children = grouped.get(int(seed["root_id"]), [])
        if not children:
            missing_roots += 1
            continue
        max_children = max(max_children, len(children))
        area = Fraction(0)
        for child in children:
            if any(
                child[key] != seed[key]
                for key in ("chart", "n_index", "coord_index", "coord_index_2")
            ):
                metadata_mismatches += 1
            if not (
                seed["n_lo"] <= child["n_lo"] <= child["n_hi"] <= seed["n_hi"]
                and seed["coord_lo"] <= child["coord_lo"]
                <= child["coord_hi"] <= seed["coord_hi"]
            ):
                outside += 1
            area += (child["n_hi"] - child["n_lo"]) * (
                child["coord_hi"] - child["coord_lo"]
            )
        root_area = (seed["n_hi"] - seed["n_lo"]) * (
            seed["coord_hi"] - seed["coord_lo"]
        )
        if area != root_area:
            area_mismatches += 1
        for index, left in enumerate(children):
            overlap_pairs += sum(
                interiors_overlap(left, right) for right in children[index + 1 :]
            )

    return {
        "roots": len(seeds),
        "leaf_roots": len(grouped),
        "missing_roots": missing_roots,
        "outside_children": outside,
        "interior_overlap_pairs": overlap_pairs,
        "exact_area_mismatches": area_mismatches,
        "metadata_mismatches": metadata_mismatches,
        "max_children": max_children,
        "pass": (
            len(grouped) == len(seeds)
            and missing_roots == outside == overlap_pairs == area_mismatches
            == metadata_mismatches == 0
        ),
    }


def as_text(value: Fraction) -> str:
    return f"{value.numerator}/{value.denominator}"


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[1])
    parser.add_argument("--report", type=Path)
    parser.add_argument(
        "--minimum-precision",
        type=int,
        default=256,
        help="minimum MPFI precision accepted by this audit (default: 256)",
    )
    args = parser.parse_args()
    if args.minimum_precision < 2:
        parser.error("--minimum-precision must be at least 2")
    result_dir = args.root / "results"
    # During reproduction the fresh, uncompressed file coexists temporarily
    # with the archived predecessor.  Prefer the fresh file until it is
    # deterministically compressed.
    csv_path = result_dir / "mpfi_box_certificate.csv"
    if not csv_path.exists():
        csv_path = result_dir / "mpfi_box_certificate.csv.gz"
    rows = read_rows(csv_path)
    seeds = read_seeds(result_dir / "seed_boxes.bin")
    summary = json.loads((result_dir / "mpfi_certificate_summary.json").read_text())

    extrema = {
        "sup_abs_residual": max(max(abs(r["res_lo"]), abs(r["res_hi"])) for r in rows),
        "sup_abs_invariant": max(
            max(abs(r["invariant_lo"]), abs(r["invariant_hi"])) for r in rows
        ),
        "inf_h": min(r["h_lo"] for r in rows),
        "sup_h_xi": max(r["hp_hi"] for r in rows),
        "inf_K_rad": min(r["k_rad_lo"] for r in rows),
        "inf_K_orb": min(r["k_orb_lo"] for r in rows),
    }
    summary_exact = {
        key: exact_hex(summary["exact_binary64_bounds"][key]) for key in extrema
    }
    chart_domains = {
        chart: {
            "n_lo": min(r["n_lo"] for r in rows if r["chart"] == chart),
            "n_hi": max(r["n_hi"] for r in rows if r["chart"] == chart),
            "coord_lo": min(r["coord_lo"] for r in rows if r["chart"] == chart),
            "coord_hi": max(r["coord_hi"] for r in rows if r["chart"] == chart),
        }
        for chart in (0, 1, 2)
    }
    domains_ok = (
        all(chart_domains[c]["n_lo"] <= 3 and chart_domains[c]["n_hi"] >= 6 for c in (0, 1, 2))
        and chart_domains[0]["coord_lo"] <= 0
        and chart_domains[0]["coord_hi"] >= 8
        and chart_domains[1]["coord_lo"] <= 8
        and chart_domains[1]["coord_hi"] >= 12
        and chart_domains[2]["coord_lo"] <= Fraction(1, 400)
        and chart_domains[2]["coord_hi"] >= Fraction(1, 12)
    )
    checks = {
        "backend": summary["backend"].startswith("MPFI 1.5.4"),
        "precision": summary["precision_bits"] >= args.minimum_precision,
        "row_count": len(rows) == summary["accepted_boxes"] == 103_016,
        "no_failed_boxes": summary["failed_boxes"] == 0,
        "exact_extrema_match": extrema == summary_exact,
        "residual_threshold": extrema["sup_abs_residual"] < Fraction(1, 20),
        "invariant_threshold": extrema["sup_abs_invariant"] < Fraction(1, 100),
        "positive_h": extrema["inf_h"] > 0,
        "monotone_h": extrema["sup_h_xi"] < 0,
        "positive_K_rad": extrema["inf_K_rad"] > 0,
        "positive_K_orb": extrema["inf_K_orb"] > 0,
        "intended_domains_covered": domains_ok,
    }
    coverage = audit_coverage(rows, seeds)
    checks["exact_root_partition"] = bool(coverage["pass"])
    report = {
        "pass": all(checks.values()),
        "minimum_precision_bits": args.minimum_precision,
        "checks": checks,
        "rows": len(rows),
        "extrema_exact": {key: as_text(value) for key, value in extrema.items()},
        "chart_domains_exact": {
            str(chart): {key: as_text(value) for key, value in bounds.items()}
            for chart, bounds in chart_domains.items()
        },
        "coverage": coverage,
        "sha256": {
            csv_path.name: sha256(csv_path),
            "atlas_data.bin": sha256(result_dir / "atlas_data.bin"),
            "seed_boxes.bin": sha256(result_dir / "seed_boxes.bin"),
            "mpfi_spline_certificate.cpp": sha256(
                args.root / "code" / "mpfi_spline_certificate.cpp"
            ),
        },
    }
    output = json.dumps(report, ensure_ascii=False, indent=2) + "\n"
    print(output, end="")
    report_path = args.report or result_dir / "MPFI_FIXED_CERTIFICATE_AUDIT.json"
    report_path.write_text(output, encoding="utf-8", newline="\n")
    return 0 if report["pass"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
