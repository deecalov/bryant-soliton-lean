#!/usr/bin/env python3
"""Exact audit of the corrected external MPFI leaf certificate.

The CSV uses canonical hexadecimal binary64 endpoints.  They are decoded as
exact dyadic rationals, so the audit never reinterprets an outward endpoint as
a potentially inward decimal rational.  Root coverage is checked by exact
area, containment, and pairwise interior-overlap tests.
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
EXTREMA_FIELDS = {
    "sup_abs_residual": ("res_lo", "res_hi", "abs_max"),
    "sup_abs_invariant": ("invariant_lo", "invariant_hi", "abs_max"),
    "inf_h": ("h_lo", None, "min"),
    "sup_h_xi": ("hp_hi", None, "max"),
    "inf_K_rad": ("k_rad_lo", None, "min"),
    "inf_K_orb": ("k_orb_lo", None, "min"),
}
SEED_RECORD = struct.Struct("<5i4d")
EXPECTED_ROWS = 103_016


def file_sha256(path: Path) -> str:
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
                raise ValueError(
                    f"non-hex endpoint at CSV line {reader.line_num}"
                ) from exc
            rows.append(row)
    return rows


def read_seeds(path: Path) -> list[dict[str, object]]:
    seeds: list[dict[str, object]] = []
    with path.open("rb") as handle:
        if handle.read(8) != b"BMBOX001":
            raise ValueError("unexpected seed-box magic")
        count = struct.unpack("<Q", handle.read(8))[0]
        for root_id in range(count):
            chart, ni, ci, ci2, depth, nlo, nhi, clo, chi = (
                SEED_RECORD.unpack(handle.read(SEED_RECORD.size))
            )
            seeds.append({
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
    return seeds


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
    outside_children = 0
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
                outside_children += 1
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
                interiors_overlap(left, right)
                for right in children[index + 1:]
            )

    passed = (
        len(grouped) == len(seeds)
        and missing_roots == 0
        and outside_children == 0
        and overlap_pairs == 0
        and area_mismatches == 0
        and metadata_mismatches == 0
    )
    return {
        "roots": len(seeds),
        "leaf_roots": len(grouped),
        "missing_roots": missing_roots,
        "outside_children": outside_children,
        "interior_overlap_pairs": overlap_pairs,
        "exact_area_mismatches": area_mismatches,
        "metadata_mismatches": metadata_mismatches,
        "max_children": max_children,
        "pass": passed,
    }


def exact_extrema(rows: list[dict[str, object]]) -> dict[str, Fraction]:
    result: dict[str, Fraction] = {}
    for name, (first, second, operation) in EXTREMA_FIELDS.items():
        if operation == "abs_max":
            assert second is not None
            result[name] = max(
                max(abs(row[first]), abs(row[second])) for row in rows
            )
        elif operation == "min":
            result[name] = min(row[first] for row in rows)
        else:
            result[name] = max(row[first] for row in rows)
    return result


def fraction_text(value: Fraction) -> str:
    return f"{value.numerator}/{value.denominator}"


def main() -> int:
    project = Path(__file__).resolve().parents[1]
    parser = argparse.ArgumentParser()
    parser.add_argument("csv", type=Path)
    parser.add_argument("--report", type=Path, required=True)
    parser.add_argument(
        "--summary", type=Path,
        default=project / "data" / "mpfi_certificate_summary.json",
    )
    parser.add_argument(
        "--seed", type=Path,
        default=project / "external" / "mpfi_reproducer"
        / "results" / "seed_boxes.bin",
    )
    parser.add_argument(
        "--atlas", type=Path,
        default=project / "external" / "mpfi_reproducer"
        / "results" / "atlas_data.bin",
    )
    parser.add_argument(
        "--generator", type=Path,
        default=project / "external" / "mpfi_reproducer"
        / "code" / "mpfi_spline_certificate.cpp",
    )
    parser.add_argument(
        "--preparer", type=Path,
        default=project / "external" / "mpfi_reproducer"
        / "code" / "prepare_mpfi_inputs.py",
    )
    parser.add_argument(
        "--raw-npz", type=Path,
        default=project / "external" / "mpfi_reproducer"
        / "raw" / "smooth_pou_atlas_coefficients.npz",
    )
    parser.add_argument(
        "--raw-boxes", type=Path,
        default=project / "external" / "mpfi_reproducer"
        / "raw" / "ball_box_certificate.csv.gz",
    )
    args = parser.parse_args()

    summary = json.loads(args.summary.read_text(encoding="utf-8"))
    rows = read_rows(args.csv)
    seeds = read_seeds(args.seed)
    extrema = exact_extrema(rows)
    exact_summary = {
        name: exact_hex(summary["exact_binary64_bounds"][name])
        for name in EXTREMA_FIELDS
    }
    chart_domains = {
        chart: {
            "n_lo": min(row["n_lo"] for row in rows if row["chart"] == chart),
            "n_hi": max(row["n_hi"] for row in rows if row["chart"] == chart),
            "coord_lo": min(
                row["coord_lo"] for row in rows if row["chart"] == chart
            ),
            "coord_hi": max(
                row["coord_hi"] for row in rows if row["chart"] == chart
            ),
        }
        for chart in (0, 1, 2)
    }
    domains_ok = (
        all(
            chart_domains[chart]["n_lo"] <= 3
            and chart_domains[chart]["n_hi"] >= 6
            for chart in (0, 1, 2)
        )
        and chart_domains[0]["coord_lo"] <= 0
        and chart_domains[0]["coord_hi"] >= 8
        and chart_domains[1]["coord_lo"] <= 8
        and chart_domains[1]["coord_hi"] >= 12
        and chart_domains[2]["coord_lo"] <= Fraction(1, 400)
        and chart_domains[2]["coord_hi"] >= Fraction(1, 12)
    )
    coverage = audit_coverage(rows, seeds)
    certificate_hash = file_sha256(args.csv)
    seed_hash = file_sha256(args.seed)
    atlas_hash = file_sha256(args.atlas)
    generator_hash = file_sha256(args.generator)
    preparer_hash = file_sha256(args.preparer)
    raw_npz_hash = file_sha256(args.raw_npz)
    raw_boxes_hash = file_sha256(args.raw_boxes)
    checks = {
        "certificate_sha256": certificate_hash == summary["certificate_sha256"],
        "seed_sha256": seed_hash == summary["seed_sha256"],
        "atlas_sha256": atlas_hash == summary["atlas_sha256"],
        "generator_source_sha256":
            generator_hash == summary["generator_source_sha256"],
        "input_preparer_source_sha256":
            preparer_hash == summary["input_preparer_source_sha256"],
        "raw_atlas_npz_sha256":
            raw_npz_hash == summary["raw_atlas_npz_sha256"],
        "raw_ball_boxes_sha256":
            raw_boxes_hash == summary["raw_ball_boxes_sha256"],
        "mpfi_backend": str(summary["backend"]).startswith("MPFI 1.5.4"),
        "precision_at_least_256": int(summary["precision_bits"]) >= 256,
        "row_count": len(rows) == int(summary["accepted_boxes"]) == EXPECTED_ROWS,
        "no_failed_boxes": int(summary["failed_boxes"]) == 0,
        "exact_extrema_match": extrema == exact_summary,
        "residual_threshold": extrema["sup_abs_residual"] < Fraction(1, 20),
        "invariant_threshold": extrema["sup_abs_invariant"] < Fraction(1, 100),
        "positive_h": extrema["inf_h"] > 0,
        "monotone_h": extrema["sup_h_xi"] < 0,
        "positive_K_rad": extrema["inf_K_rad"] > 0,
        "positive_K_orb": extrema["inf_K_orb"] > 0,
        "intended_domains_covered": domains_ok,
        "exact_root_partition": bool(coverage["pass"]),
    }
    report = {
        "pass": all(checks.values()),
        "source": str(args.csv),
        "checks": checks,
        "rows": len(rows),
        "extrema_exact": {
            name: fraction_text(value) for name, value in extrema.items()
        },
        "chart_domains_exact": {
            str(chart): {
                name: fraction_text(value) for name, value in bounds.items()
            }
            for chart, bounds in chart_domains.items()
        },
        "coverage": coverage,
        "sha256": {
            "certificate": certificate_hash,
            "seed_boxes.bin": seed_hash,
            "atlas_data.bin": atlas_hash,
            "mpfi_spline_certificate.cpp": generator_hash,
            "prepare_mpfi_inputs.py": preparer_hash,
            "smooth_pou_atlas_coefficients.npz": raw_npz_hash,
            "ball_box_certificate.csv.gz": raw_boxes_hash,
        },
        "lean_bridge": [
            "BryantVerification/Generated/MPFIData.lean",
            "BryantVerification/Generated/MPFIAuditData.lean",
            "BryantVerification/MPFIKernelCertificate.lean",
            "BryantVerification/MPFIRowChunkCore.lean",
            "BryantVerification/MPFIRowFormat.lean",
            "BryantVerification/Generated/MPFIRowChunks.lean",
            "BryantVerification/ConcreteMPFIRows.lean",
            "BryantVerification/MPFIRowCoverageCore.lean",
            "BryantVerification/MPFIRowMembership.lean",
            "BryantVerification/Generated/MPFICoverageChunks.lean",
            "BryantVerification/Generated/MPFIDomainCoverageChunks.lean",
            "BryantVerification/MPFIRowCoverage.lean",
            "BryantVerification/MPFIEvaluatorChunkCore.lean",
            "BryantVerification/MPFIEvaluatorSemantics.lean",
            "BryantVerification/Generated/MPFIEvaluatorData.lean",
            "BryantVerification/Generated/MPFIMidpointData.lean",
            "BryantVerification/Generated/MPFIEvaluatorChunks.lean",
            "BryantVerification/ConcreteMPFIEvaluatorRows.lean",
            "BryantVerification/Generated/MPFIEvaluatorSamples.lean",
            "BryantVerification/MPFICenteredTaylorReplay.lean",
            "BryantVerification/MPFISplineDifferential.lean",
            "BryantVerification/MPFICompactCertificateCore.lean",
            "BryantVerification/Generated/MPFICompactCertificateChartStages.lean",
            "BryantVerification/MPFISharedSSAReplayCore.lean",
            "BryantVerification/MPFISharedSSAChartContinuations.lean",
            "BryantVerification/MPFISharedSSACoefficientStage.lean",
            "BryantVerification/Generated/MPFISharedSSAReplayTipRow000000.lean",
            "BryantVerification/Generated/MPFISharedSSAReplayTipRow000000Boundary000.lean",
            "BryantVerification/Generated/MPFISharedSSAReplayTipRow000000Boundary001.lean",
            "BryantVerification/Generated/MPFISharedSSAReplayTipRow000000Boundary002.lean",
            "BryantVerification/Generated/MPFISharedSSAReplayTipRow000000Family.lean",
            "BryantVerification/Generated/MPFISharedSSAReplayTailRow089240.lean",
            "BryantVerification/Generated/MPFISharedSSAMassPrimary/Chunk000.lean",
            "BryantVerification/Generated/MPFISharedSSACoefficientReuse/Pair008009.lean",
            "BryantVerification/MPFISelectorCompleteness.lean",
            "BryantVerification/ConcreteMPFISelector.lean",
            "BryantVerification/ConcreteMPFISelectorSample.lean",
            "BryantVerification/MPFISelectorGeometryCore.lean",
            "BryantVerification/ConcreteMPFISelectorGeometryFacts.lean",
            "BryantVerification/Generated/MPFISelectorGeometryChunks.lean",
            "BryantVerification/ConcreteMPFISelectorGeometry.lean",
            "BryantVerification/MPFICenteredBoundaryCompatibilityCore.lean",
            "BryantVerification/Generated/MPFICenteredBoundaryCompatibilityChunks.lean",
            "BryantVerification/ConcreteMPFICenteredBoundaryCompatibility.lean",
            "BryantVerification/MPFIEvaluatorEndpointReplay.lean",
            "BryantVerification/MPFISourceParserCore.lean",
            "BryantVerification/MPFISourceKernelSample.lean",
            "BryantVerification/SemanticBridge.lean",
            "BryantVerification/AtlasShadowing.lean",
            "BryantVerification/AtlasScaledResidual.lean",
            "BryantVerification/BryantExplicitLipschitz.lean",
            "BryantVerification/InvariantShadowing.lean",
            "BryantVerification/InvariantShadowingContraction.lean",
            "BryantVerification/InvariantTubeRecurrence.lean",
            "BryantVerification/InvariantTubeEndpointAttachment.lean",
            "BryantVerification/Generated/InvariantTubeRecurrence.lean",
            "BryantVerification/Generated/InvariantTubeAttachment.lean",
            "BryantVerification/MPFIPhysicalTubePayload.lean",
            "BryantVerification/Generated/PhysicalTubePayload.lean",
            "BryantVerification/Generated/SelectedPhysicalSourceChunks/N3/Chunk000.lean",
            "BryantVerification/InvariantTubeRecurrenceSemantics.lean",
            "BryantVerification/ConcretePositiveAtlasTrajectory.lean",
            "BryantVerification/ScalarObservableSemantics.lean",
            "BryantVerification/DyadicExprEval.lean",
            "BryantVerification/DyadicSplineSemantics.lean",
            "BryantVerification/DyadicCellWitness.lean",
            "BryantVerification/ScalarAtlasCellWitness.lean",
            "BryantVerification/ScalarSlopeLipschitz.lean",
            "BryantVerification/ScalarTubeBootstrap.lean",
            "BryantVerification/ScalarTipBootstrap.lean",
            "BryantVerification/ScalarTipChain.lean",
            "BryantVerification/ScalarPhysicalViability.lean",
            "BryantVerification/Generated/DyadicTipWitness.lean",
            "BryantVerification/Generated/DyadicTubeWitness.lean",
            "BryantVerification/Generated/DyadicJumpWitness.lean",
            "BryantVerification/ScalarChainSolution.lean",
            "BryantVerification/ScalarChainUniqueness.lean",
            "BryantVerification/ScalarChainAssembly.lean",
            "BryantVerification/Generated/ScalarChainAssemblyFamily.lean",
            "BryantVerification/BryantSolitonCapstone.lean",
        ],
        "trust_note": (
            "This external audit certifies finite bounds for the frozen "
            "spline atlas. Lean separately checks the generated rows' "
            "structure, intended-domain RowsCover, positional cell metadata, "
            "stored-midpoint RNE certificates, concrete endpoint and "
            "physical-source-row0 replays, a 16-record selected-source "
            "parse/render/index shard, and generic direct plus "
            "dependency-aware centered-Taylor RowsSound bridges. A strict "
            "external source audit deterministically checks all 103016 "
            "physical records against generated Lean literals, and a p96 "
            "exact checker passes all primary and boundary centered paths. "
            "As a bounded kernel replay, Lean also evaluates the full fixed "
            "pipeline for tip row 0, its three selector boundary domains, "
            "tail row 89240, rows 1-4 and shared-coefficient rows 8-9; this "
            "is not a mass replay. "
            "A separate exact-rational external audit supplies a positive "
            "1281-cell invariant tube. Its selected CSV source family is "
            "generated and externally checked for all 1281 records; the "
            "remaining 1265 selected String reductions are not kernel-built. "
            "Lean checks the tube's generic rationalized "
            "contraction, all endpoint cells, ordered radius/jump recurrence, "
            "strict h margins throughout and strict p margins on the 1277 "
            "away-tip cells, complete 0-to-400 chains, recurrence-to-endpoint "
            "alignment, canonical row-payload links for all 1281 cells, "
            "cellwise exact spline derivatives, and all-row "
            "canonical selector/addressSlice geometry for 103016 rows and "
            "169513 boundary addresses after exact cross-product filtering "
            "of 815 empty blend Cartesian pairs. A second complete kernel "
            "audit proves every fixed boundary replay rectangle contains its "
            "canonical addressSlice. The exact-dyadic scalar chain then closes "
            "all four dimensions n=3,4,5,6: generated tip, cell and jump "
            "witnesses glue the normalized analytic tip to the 0-to-400 chain, "
            "and the same h,p pair continues to the proved tail. The public "
            "reduced-scalar capstone retains p(0)=normalizedTipSlope(n), an "
            "ordinary HasDerivAt statement at xi=0, ContinuousOn h on the "
            "nonnegative ray, h'=p for every xi>0, 0<h, p<=0 and first "
            "integral I=1, together with finite-interval uniqueness, explicit "
            "bounds and the three tail limits. "
            "The earlier full-phase positive-atlas theorem remains a valid "
            "conditional interface: away from the tip it requires an explicit "
            "BryantShadowingCertificate plus separate atlas-coordinate and "
            "tube-budget premises, and its uniqueness is restricted to "
            "same-initial trajectories staying in positiveBryantBox. The "
            "public capstone also carries the second-order equation: p is "
            "differentiable at every xi>0 with familyResidual = 0. From that "
            "profile the Cartesian reconstruction builds A, B, Fp with "
            "Ric + Hess F = 0 at every point of R^n, positive definiteness and "
            "completeness of the Riemannian distance "
            "(exists_bryantCartesianSoliton, cartPathInf_complete); "
            "BryantSolitonData keeps the profile, the reconstruction relations, "
            "non-flatness and the complete Riemannian distance (with finiteness "
            "and separation) in one structure, and flat data is rejected in the "
            "kernel (flat_not_bryantSolitonData). OS/zlib/hash provenance, "
            "physical MPFI/MPFR/C++/Python execution, full-transcript and mass "
            "centered kernel materialization, semantic certificates for all "
            "103016 rows, unconditional CenteredBoundaryCompatible, and "
            "construction of the full-phase analytic certificate from the "
            "frozen atlas remain distinct external or future duties."
        ),
    }
    output = json.dumps(report, indent=2, ensure_ascii=False) + "\n"
    args.report.parent.mkdir(parents=True, exist_ok=True)
    args.report.write_text(output, encoding="utf-8", newline="\n")
    print(output, end="")
    return 0 if report["pass"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
