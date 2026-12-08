#!/usr/bin/env python3
"""Build/check a compact, deterministic MPFI JSON/CSV provenance ledger.

This is deliberately an external audit.  It hashes the physical artifacts,
checks every digest copied between the execution/audit JSON documents, scans
the gzip CSV schema and row count, and commits the generated Lean trees by a
documented deterministic tree hash.  It does not claim that Lean's kernel read
the filesystem or implemented gzip/SHA-256.
"""
from __future__ import annotations

import argparse
import binascii
import csv
import gzip
import hashlib
import io
import json
from pathlib import Path
from fractions import Fraction
from typing import Any


SCHEMA = "bryant-mpfi-provenance-v2"
EXPECTED_ROWS = 103_016
EXPECTED_SELECTOR_CARTESIAN_CASES = 170_328
EXPECTED_SELECTOR_FILTERED_CASES = 815
EXPECTED_SELECTOR_BOUNDARY_CASES = 169_513
EXPECTED_FIELDS = 22
EXPECTED_HEADER = (
    "root_id", "chart", "n_index", "coord_index", "coord_index_2",
    "n_lo", "n_hi", "coord_lo", "coord_hi", "depth",
    "res_lo", "res_hi", "invariant_lo", "invariant_hi",
    "h_lo", "h_hi", "hp_lo", "hp_hi", "k_rad_lo", "k_rad_hi",
    "k_orb_lo", "k_orb_hi",
)
EXPECTED_GZIP_HEADER = bytes((31, 139, 8, 0, 0, 0, 0, 0, 0, 3))
EXPECTED_GZIP_CRC32 = 599_523_361
EXPECTED_GZIP_SHA256 = (
    "38b568dd8ceeb007883aa24d3a4b9a8f909c85679c8e92c4139d0ff5c62a5f41"
)
EXPECTED_UNCOMPRESSED_SHA256 = (
    "c1bcb578a790679621a70561cc0ed3b1eeedd2df368912a4d4d493665b58331e"
)


FILES: tuple[tuple[str, str, str], ...] = (
    ("certificate_csv_gz", "external/mpfi_box_certificate.csv.gz",
     "physical accepted MPFI boxes"),
    ("raw_atlas_npz",
     "external/mpfi_reproducer/raw/smooth_pou_atlas_coefficients.npz",
     "raw frozen spline atlas"),
    ("packed_atlas",
     "external/mpfi_reproducer/results/atlas_data.bin",
     "packed evaluator atlas"),
    ("seed_boxes", "external/mpfi_reproducer/results/seed_boxes.bin",
     "fixed generator seeds"),
    ("generator_cpp",
     "external/mpfi_reproducer/code/mpfi_spline_certificate.cpp",
     "MPFI/MPFR generator source"),
    ("input_preparer_py",
     "external/mpfi_reproducer/code/prepare_mpfi_inputs.py",
     "NPZ/CSV input packer source"),
    ("execution_receipt", "external/MPFI_EXECUTION_20260821.json",
     "fresh 256-bit execution receipt"),
    ("certificate_audit", "external/MPFI_CERTIFICATE_AUDIT.json",
     "exact certificate summary audit"),
    ("precision_audit", "external/MPFI_PRECISION_AUDIT.json",
     "128/256/384 byte-identity audit"),
    ("centered_replay_audit", "external/fixed_centered_audit_p96.json",
     "all-row and boundary centered replay receipt"),
    ("invariant_tube_audit",
     "external/INVARIANT_SHADOWING_TUBE_AUDIT.json",
     "exact rational invariant-tube trace"),
    ("executed_certificate_csv_gz",
     "external/mpfi_reproducer/output/precision_256/results/mpfi_box_certificate.csv.gz",
     "freshly executed 256-bit MPFI boxes"),
    ("executed_packed_atlas",
     "external/mpfi_reproducer/output/precision_256/results/atlas_data.bin",
     "packed atlas used by fresh execution"),
    ("executed_seed_boxes",
     "external/mpfi_reproducer/output/precision_256/results/seed_boxes.bin",
     "seeds used by fresh execution"),
    ("executed_generator_cpp",
     "external/mpfi_reproducer/output/precision_256/code/mpfi_spline_certificate.cpp",
     "generator source copied into fresh execution"),
    ("lean_source_transcript_generator", "scripts/generate_lean_mpfi_source_correspondence.py",
     "generator for the complete decompressed CSV transcript"),
    ("lean_source_transcript_parser", "BryantVerification/MPFISourceParserCore.lean",
     "transparent token parser, byte counts and row correspondence"),
    ("lean_source_transcript_assembly", "BryantVerification/Generated/MPFISourceChunks.lean",
     "composition of all physical rows, indices and literal record byte counts"),
    ("lean_source_transcript_endpoint", "BryantVerification/MPFISourceCorrespondence.lean",
     "physical transcript correspondence with the canonical numerical rows"),
    ("lean_fixed_replay_generator", "scripts/generate_fixed_centered_replay.py",
     "generator for primary and boundary centered replay sources"),
    ("lean_bounded_shared_ssa_generator",
     "scripts/generate_shared_ssa_centered_prototype.py",
     "generator for the bounded tip/tail shared-SSA replay examples"),
    ("lean_mass_shared_ssa_generator",
     "scripts/generate_shared_ssa_mass_primary.py",
     "generator for independently checkable production replay rows"),
    ("lean_coefficient_reuse_generator",
     "scripts/generate_shared_ssa_coefficient_reuse.py",
     "generator for shared-coefficient replay rows"),
    ("lean_boundary_domain_generator",
     "scripts/generate_centered_boundary_compatibility.py",
     "generator for all fixed boundary-domain attachments"),
    ("lean_physical_tube_payload_generator",
     "scripts/generate_lean_physical_tube_payload.py",
     "generator attaching recurrence cells to canonical row payload"),
    ("lean_selected_physical_source_generator",
     "scripts/generate_lean_selected_physical_source.py",
     "generator attaching selected exact CSV tokens to tube payload links"),
    ("lean_shared_ssa_core",
     "BryantVerification/MPFISharedSSAReplayCore.lean",
     "generic staged fixed-arithmetic replay composition"),
    ("lean_shared_ssa_tail_continuation",
     "BryantVerification/MPFISharedSSAChartContinuations.lean",
     "tail-chart staged output continuation"),
    ("lean_shared_ssa_coefficient_stage",
     "BryantVerification/MPFISharedSSACoefficientStage.lean",
     "generic decomposition of spline coefficient loading"),
    ("lean_shared_ssa_tip_row0",
     "BryantVerification/Generated/MPFISharedSSAReplayTipRow000000.lean",
     "bounded full fixed replay for tip row 0"),
    ("lean_shared_ssa_tip_row0_boundary0",
     "BryantVerification/Generated/MPFISharedSSAReplayTipRow000000Boundary000.lean",
     "bounded fixed replay for tip row 0 boundary case 0"),
    ("lean_shared_ssa_tip_row0_boundary1",
     "BryantVerification/Generated/MPFISharedSSAReplayTipRow000000Boundary001.lean",
     "bounded fixed replay for tip row 0 boundary case 1"),
    ("lean_shared_ssa_tip_row0_boundary2",
     "BryantVerification/Generated/MPFISharedSSAReplayTipRow000000Boundary002.lean",
     "bounded fixed replay for tip row 0 boundary case 2"),
    ("lean_shared_ssa_tip_row0_family",
     "BryantVerification/Generated/MPFISharedSSAReplayTipRow000000Family.lean",
     "bounded row-0 replay aggregate, without payload compatibility"),
    ("lean_shared_ssa_tail_row89240",
     "BryantVerification/Generated/MPFISharedSSAReplayTailRow089240.lean",
     "bounded full fixed replay for tail row 89240"),
    ("lean_selector_geometry_generator",
     "scripts/generate_lean_mpfi_selector_geometry.py",
     "generator for finite all-row selector geometry"),
    ("lean_invariant_tube_generator", "scripts/generate_lean_invariant_tube.py",
     "generator for endpoint, recurrence and attachment certificates"),
    ("lean_selector_semantics_core",
     "BryantVerification/MPFISelectorCompleteness.lean",
     "right-owned selector, coupled blend feasibility and slice coverage"),
    ("lean_selector_geometry_core",
     "BryantVerification/MPFISelectorGeometryCore.lean",
     "scaled-dyadic owner and blend cross-product checker"),
    ("lean_selector_geometry_facts",
     "BryantVerification/ConcreteMPFISelectorGeometryFacts.lean",
     "concrete exact-knot ordering and positivity facts"),
    ("lean_selector_geometry_public",
     "BryantVerification/ConcreteMPFISelectorGeometry.lean",
     "public all-row canonical selector geometry theorem"),
    ("lean_spline_differential_core",
     "BryantVerification/MPFISplineDifferential.lean",
     "exact cellwise spline derivative semantics"),
    ("lean_boundary_domain_core",
     "BryantVerification/MPFICenteredBoundaryCompatibilityCore.lean",
     "exact fixed-domain containment and conditional compatibility theorem"),
    ("lean_physical_tube_payload_core",
     "BryantVerification/MPFIPhysicalTubePayload.lean",
     "exact recurrence-cell to row-payload relation"),
    ("lean_positive_atlas_trajectory",
     "BryantVerification/ConcretePositiveAtlasTrajectory.lean",
     "positive exact-trajectory implication from a shadowing certificate"),
    ("lean_invariant_recurrence_core",
     "BryantVerification/InvariantTubeRecurrence.lean",
     "semantic ordered radius/jump recurrence and margin checker"),
    ("lean_invariant_recurrence_semantics",
     "BryantVerification/InvariantTubeRecurrenceSemantics.lean",
     "real negative-Gronwall semantics of the rational recurrence"),
    ("lean_invariant_attachment_core",
     "BryantVerification/InvariantTubeEndpointAttachment.lean",
     "recurrence-to-endpoint alignment checker"),
    ("lean_selector_geometry_aggregate",
     "BryantVerification/Generated/MPFISelectorGeometryChunks.lean",
     "kernel aggregation of all finite selector geometry chunks"),
    ("lean_invariant_recurrence_aggregate",
     "BryantVerification/Generated/InvariantTubeRecurrence.lean",
     "kernel aggregation of the ordered radius/jump recurrence"),
    ("lean_invariant_attachment_aggregate",
     "BryantVerification/Generated/InvariantTubeAttachment.lean",
     "kernel recurrence-to-endpoint alignment aggregation"),
    ("lean_boundary_domain_aggregate",
     "BryantVerification/Generated/MPFICenteredBoundaryCompatibilityChunks.lean",
     "kernel aggregate of all fixed boundary-domain attachments"),
    ("lean_physical_tube_payload_aggregate",
     "BryantVerification/Generated/PhysicalTubePayload.lean",
     "kernel aggregate of all recurrence-to-row payload links"),
    ("lean_selected_physical_source_family",
     "BryantVerification/Generated/SelectedPhysicalSourceFamily.lean",
     "source-level aggregate of all selected exact CSV token attachments"),
)


TREES: tuple[tuple[str, str, str], ...] = (
    ("lean_rows", "BryantVerification/Generated/MPFIRowChunks",
     "generated exact row payload"),
    ("lean_evaluator", "BryantVerification/Generated/MPFIEvaluatorChunks",
     "generated evaluator metadata"),
    ("lean_source_transcript", "BryantVerification/Generated/MPFISourceChunks",
     "generated physical CSV transcript"),
    ("lean_fixed_primary", "BryantVerification/Generated/MPFIFixedCenteredChunks",
     "generated primary centered traces"),
    ("lean_fixed_boundary", "BryantVerification/Generated/MPFIFixedBoundaryChunks",
     "generated boundary centered traces"),
    ("lean_invariant_tube", "BryantVerification/Generated/InvariantTubeChunks",
     "generated endpoint contraction cells"),
    ("lean_selector_geometry",
     "BryantVerification/Generated/MPFISelectorGeometryChunks",
     "generated all-row selector ownership and boundary geometry"),
    ("lean_invariant_recurrence",
     "BryantVerification/Generated/InvariantTubeRecurrenceChunks",
     "generated exact radius/jump recurrence with positive margins"),
    ("lean_invariant_attachment",
     "BryantVerification/Generated/InvariantTubeAttachmentChunks",
     "generated exact recurrence-to-endpoint field alignment"),
    ("lean_shared_ssa_mass_primary",
     "BryantVerification/Generated/MPFISharedSSAMassPrimary",
     "bounded production shared-SSA primary replay shard"),
    ("lean_shared_ssa_mass_baseline",
     "BryantVerification/Generated/MPFISharedSSAMassBaseline",
     "direct rows 8/9 benchmark baseline"),
    ("lean_shared_ssa_coefficient_reuse",
     "BryantVerification/Generated/MPFISharedSSACoefficientReuse",
     "rows 8/9 with one shared coefficient witness"),
    ("lean_fixed_boundary_domains",
     "BryantVerification/Generated/MPFICenteredBoundaryCompatibilityChunks",
     "all-row exact fixed boundary-domain containment certificates"),
    ("lean_physical_tube_payload",
     "BryantVerification/Generated/PhysicalTubePayloadChunks",
     "all recurrence-cell links to canonical generated row payload"),
    ("lean_selected_physical_source",
     "BryantVerification/Generated/SelectedPhysicalSourceChunks",
     "selected exact CSV token attachments for all tube payload links"),
)


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for block in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def load_json(path: Path) -> dict[str, Any]:
    return json.loads(path.read_text(encoding="utf-8"))


def tree_record(root: Path, artifact_id: str, relative: str,
                role: str) -> dict[str, Any]:
    directory = root / relative
    paths = sorted(path for path in directory.rglob("*.lean") if path.is_file())
    if not paths:
        raise ValueError(f"generated Lean tree is empty: {relative}")
    digest = hashlib.sha256()
    total = 0
    for path in paths:
        rel = path.relative_to(directory).as_posix()
        size = path.stat().st_size
        file_digest = sha256_file(path)
        total += size
        digest.update(rel.encode("utf-8"))
        digest.update(b"\0")
        digest.update(str(size).encode("ascii"))
        digest.update(b"\0")
        digest.update(file_digest.encode("ascii"))
        digest.update(b"\n")
    return {
        "artifact_id": artifact_id,
        "kind": "sha256-tree-v1",
        "path": relative,
        "files": len(paths),
        "bytes": total,
        "sha256": digest.hexdigest(),
        "role": role,
    }


def file_record(root: Path, artifact_id: str, relative: str,
                role: str) -> dict[str, Any]:
    path = root / relative
    if not path.is_file():
        raise ValueError(f"missing provenance artifact: {relative}")
    return {
        "artifact_id": artifact_id,
        "kind": "file",
        "path": relative,
        "files": 1,
        "bytes": path.stat().st_size,
        "sha256": sha256_file(path),
        "role": role,
    }


def scan_csv_gz(path: Path) -> dict[str, Any]:
    compressed = path.read_bytes()
    if compressed[:10] != EXPECTED_GZIP_HEADER:
        raise ValueError("physical CSV gzip header is not the canonical header")
    uncompressed = gzip.decompress(compressed)
    if b"\r" in uncompressed:
        raise ValueError("physical CSV must use LF line endings")
    if not uncompressed.endswith(b"\n"):
        raise ValueError("physical CSV must end in exactly a line terminator")
    text = uncompressed.decode("ascii")
    reader = csv.reader(io.StringIO(text, newline=""))
    header = next(reader)
    if tuple(header) != EXPECTED_HEADER:
        raise ValueError("physical CSV header differs from the exact schema")
    rows = 0
    for line_number, record in enumerate(reader, start=2):
        if len(record) != EXPECTED_FIELDS:
            raise ValueError(
                f"CSV line {line_number} has {len(record)} fields, "
                f"expected {EXPECTED_FIELDS}"
            )
        rows += 1
    if rows != EXPECTED_ROWS:
        raise ValueError(f"expected {EXPECTED_ROWS} records, found {rows}")
    gzip_crc32 = int.from_bytes(compressed[-8:-4], "little")
    gzip_isize = int.from_bytes(compressed[-4:], "little")
    if gzip_crc32 != EXPECTED_GZIP_CRC32:
        raise ValueError("physical CSV gzip CRC32 differs")
    if gzip_crc32 != binascii.crc32(uncompressed):
        raise ValueError("physical CSV gzip CRC32 does not match its transcript")
    if gzip_isize != len(uncompressed) % (2 ** 32):
        raise ValueError("physical CSV gzip ISIZE does not match its transcript")
    return {
        "gzip_header_bytes": list(compressed[:10]),
        "gzip_crc32": gzip_crc32,
        "gzip_isize": gzip_isize,
        "compressed_bytes": len(compressed),
        "compressed_sha256": sha256_bytes(compressed),
        "uncompressed_bytes": len(uncompressed),
        "uncompressed_sha256": sha256_bytes(uncompressed),
        "header": header,
        "fields": len(header),
        "records": rows,
    }


def equal_digest(actual: str, expected: str, label: str) -> None:
    if actual.lower() != expected.lower():
        raise ValueError(f"{label}: {actual} != {expected}")


def cross_checks(root: Path, scan: dict[str, Any],
                 records: list[dict[str, Any]]) -> dict[str, bool]:
    by_id = {record["artifact_id"]: record for record in records}
    expected_generated_file_counts = {
        "lean_rows": 202,
        "lean_evaluator": 202,
        "lean_source_transcript": 1812,
        "lean_fixed_primary": 202,
        "lean_fixed_boundary": 202,
        "lean_invariant_tube": 82,
        "lean_selector_geometry": 202,
        "lean_invariant_recurrence": 82,
        "lean_invariant_attachment": 82,
        "lean_shared_ssa_mass_primary": 5,
        "lean_shared_ssa_mass_baseline": 3,
        "lean_shared_ssa_coefficient_reuse": 4,
        "lean_fixed_boundary_domains": 202,
        "lean_physical_tube_payload": 82,
        "lean_selected_physical_source": 82,
    }
    for artifact_id, expected in expected_generated_file_counts.items():
        if by_id[artifact_id]["files"] != expected:
            raise ValueError(
                f"{artifact_id}: expected {expected} generated Lean files, "
                f"found {by_id[artifact_id]['files']}"
            )
    csv_hash = by_id["certificate_csv_gz"]["sha256"]
    atlas_hash = by_id["packed_atlas"]["sha256"]
    raw_atlas_hash = by_id["raw_atlas_npz"]["sha256"]
    seed_hash = by_id["seed_boxes"]["sha256"]
    cpp_hash = by_id["generator_cpp"]["sha256"]

    equal_digest(csv_hash, EXPECTED_GZIP_SHA256, "reference gzip digest")
    equal_digest(scan["compressed_sha256"], csv_hash, "gzip scan digest")
    equal_digest(scan["uncompressed_sha256"], EXPECTED_UNCOMPRESSED_SHA256,
                 "uncompressed CSV digest")

    execution = load_json(root / "external/MPFI_EXECUTION_20260821.json")
    if not (execution["result"]["pass"]
            and execution["result"]["exact_audit_checks_all_true"]
            and execution["result"]["deterministic_reference_match"]):
        raise ValueError("fresh execution receipt is not a complete PASS")
    equal_digest(execution["artifacts"]["mpfi_box_certificate.csv.gz"]["sha256"],
                 csv_hash, "execution receipt CSV")
    equal_digest(execution["artifacts"]["atlas_data.bin"]["sha256"],
                 atlas_hash, "execution receipt atlas")
    equal_digest(by_id["executed_certificate_csv_gz"]["sha256"], csv_hash,
                 "executed artifact CSV")
    equal_digest(by_id["executed_packed_atlas"]["sha256"], atlas_hash,
                 "executed artifact atlas")
    equal_digest(by_id["executed_seed_boxes"]["sha256"], seed_hash,
                 "executed artifact seeds")
    equal_digest(by_id["executed_generator_cpp"]["sha256"], cpp_hash,
                 "executed artifact generator")
    executed_names = {
        "executed_certificate_csv_gz": "mpfi_box_certificate.csv.gz",
        "executed_packed_atlas": "atlas_data.bin",
        "executed_seed_boxes": "seed_boxes.bin",
        "executed_generator_cpp": "mpfi_spline_certificate.cpp",
    }
    for artifact_id, receipt_name in executed_names.items():
        if (by_id[artifact_id]["bytes"]
                != execution["artifacts"][receipt_name]["bytes"]):
            raise ValueError(f"execution receipt byte count differs: {receipt_name}")

    certificate = load_json(root / "external/MPFI_CERTIFICATE_AUDIT.json")
    if not certificate["pass"] or not all(certificate["checks"].values()):
        raise ValueError("certificate audit is not a complete PASS")
    hashes = certificate["sha256"]
    equal_digest(hashes["mpfi_box_certificate.csv.gz"], csv_hash,
                 "certificate audit CSV")
    equal_digest(hashes["atlas_data.bin"], atlas_hash,
                 "certificate audit atlas")
    equal_digest(hashes["seed_boxes.bin"], seed_hash,
                 "certificate audit seeds")
    equal_digest(hashes["mpfi_spline_certificate.cpp"], cpp_hash,
                 "certificate audit generator")

    fixed = load_json(root / "external/fixed_centered_audit_p96.json")
    if fixed["primary"]["failures"] or fixed["boundary"]["failures"]:
        raise ValueError("centered replay receipt contains failures")
    if (fixed["primary"]["rows"] != EXPECTED_ROWS
            or fixed["boundary"]["rows"] != EXPECTED_ROWS):
        raise ValueError("centered replay receipt is short")
    if fixed["boundary"]["boundary_cases"] != EXPECTED_SELECTOR_BOUNDARY_CASES:
        raise ValueError("centered replay selector case count differs")
    if (EXPECTED_SELECTOR_CARTESIAN_CASES
            - EXPECTED_SELECTOR_FILTERED_CASES
            != EXPECTED_SELECTOR_BOUNDARY_CASES):
        raise ValueError("selector Cartesian/filter count identity differs")
    equal_digest(fixed["inputs"]["csv_gz"]["sha256"], csv_hash,
                 "centered replay CSV")
    equal_digest(fixed["inputs"]["atlas_data"]["sha256"], atlas_hash,
                 "centered replay atlas")

    tube = load_json(root / "external/INVARIANT_SHADOWING_TUBE_AUDIT.json")
    equal_digest(tube["csv_sha256"], csv_hash, "invariant tube CSV")
    equal_digest(tube["atlas_npz_sha256"], raw_atlas_hash,
                 "invariant tube raw atlas")
    dimensions = tube["dimensions"]
    if [item["n"] for item in dimensions] != [3, 4, 5, 6]:
        raise ValueError("invariant tube dimensions are not exactly 3,4,5,6")
    if sum(item["segments"] for item in dimensions) != 1281:
        raise ValueError("invariant tube does not contain 1281 segments")
    if not all(item["pass"] for item in dimensions):
        raise ValueError("invariant tube contains a failed dimension")
    if sum(item["jump_count"] for item in dimensions) != 328:
        raise ValueError("invariant tube does not contain exactly 328 jumps")
    for item in dimensions:
        if len(item["records"]) != item["segments"]:
            raise ValueError(f"invariant tube dimension {item['n']} is short")
        if Fraction(item["minimum_h_margin"]) <= 0:
            raise ValueError(f"invariant tube dimension {item['n']} lacks h margin")
        if Fraction(item["minimum_p_margin"]) <= 0:
            raise ValueError(f"invariant tube dimension {item['n']} lacks p margin")

    precision = load_json(root / "external/MPFI_PRECISION_AUDIT.json")
    if not (precision["pass"] and precision["leaf_csv_exactly_identical"]):
        raise ValueError("precision audit is not a byte-identity PASS")
    equal_digest(precision["uncompressed_csv_sha256"],
                 scan["uncompressed_sha256"], "precision audit transcript")

    return {
        "gzip_header_crc_isize": True,
        "gzip_csv_exact_header": True,
        "gzip_csv_schema_22_fields": True,
        "gzip_csv_103016_records": True,
        "compressed_and_uncompressed_digests": True,
        "fresh_execution_receipt": True,
        "certificate_audit_cross_links": True,
        "centered_primary_and_boundary_cross_links": True,
        "selector_cartesian_filter_counts": True,
        "invariant_tube_cross_links": True,
        "invariant_tube_counts_jumps_positive_margins": True,
        "precision_transcript_cross_link": True,
        "generated_lean_tree_commitments": True,
        "generated_lean_tree_file_counts": True,
        "bounded_shared_ssa_file_commitments": True,
        "fixed_boundary_domain_tree_commitment": True,
        "physical_tube_payload_tree_commitment": True,
        "selected_physical_source_tree_commitment": True,
    }


def render_csv(records: list[dict[str, Any]]) -> bytes:
    output = io.StringIO(newline="")
    writer = csv.DictWriter(
        output,
        fieldnames=("artifact_id", "kind", "path", "files", "bytes",
                    "sha256", "role"),
        lineterminator="\n",
    )
    writer.writeheader()
    writer.writerows(records)
    return output.getvalue().encode("utf-8")


def generate(root: Path) -> tuple[bytes, bytes]:
    records = [file_record(root, *spec) for spec in FILES]
    records.extend(tree_record(root, *spec) for spec in TREES)
    scan = scan_csv_gz(root / "external/mpfi_box_certificate.csv.gz")
    checks = cross_checks(root, scan, records)
    tube = load_json(root / "external/INVARIANT_SHADOWING_TUBE_AUDIT.json")
    tube_summary = {
        str(item["n"]): {
            "segments": item["segments"],
            "jumps": item["jump_count"],
            "minimum_h_margin": item["minimum_h_margin"],
            "minimum_p_margin": item["minimum_p_margin"],
        }
        for item in tube["dimensions"]
    }
    csv_bytes = render_csv(records)
    report = {
        "schema": SCHEMA,
        "pass": all(checks.values()),
        "checks": checks,
        "physical_csv": scan,
        "selector_geometry_summary": {
            "rows": EXPECTED_ROWS,
            "cartesian_candidates": EXPECTED_SELECTOR_CARTESIAN_CASES,
            "filtered_empty_blend_pairs": EXPECTED_SELECTOR_FILTERED_CASES,
            "boundary_addresses": EXPECTED_SELECTOR_BOUNDARY_CASES,
        },
        "invariant_segments": {"3": 532, "4": 252, "5": 242, "6": 255,
                               "total": 1281},
        "invariant_tube_summary": tube_summary,
        "ledger": {
            "path": "external/MPFI_PROVENANCE.csv",
            "rows": len(records),
            "bytes": len(csv_bytes),
            "sha256": sha256_bytes(csv_bytes),
            "tree_hash_algorithm":
                "SHA256(path_utf8 NUL decimal_bytes NUL file_sha256_lc LF)",
        },
        "trust_boundary": (
            "Filesystem I/O, gzip/DEFLATE, CSV/JSON parsing and SHA-256 execute "
            "outside Lean; generated exact claims are checked separately by "
            "the Lean build and --trust=0 axiom gate."
        ),
    }
    json_bytes = (json.dumps(report, indent=2, ensure_ascii=False)
                  + "\n").encode("utf-8")
    return csv_bytes, json_bytes


def compare(path: Path, expected: bytes) -> None:
    actual = path.read_bytes() if path.is_file() else b""
    if actual != expected:
        raise ValueError(f"provenance output differs: {path}")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--root", type=Path, default=Path("."))
    parser.add_argument("--csv", type=Path,
                        default=Path("external/MPFI_PROVENANCE.csv"))
    parser.add_argument("--json", type=Path,
                        default=Path("external/MPFI_PROVENANCE.json"))
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    root = args.root.resolve()
    csv_bytes, json_bytes = generate(root)
    csv_path = root / args.csv
    json_path = root / args.json
    if args.check:
        compare(csv_path, csv_bytes)
        compare(json_path, json_bytes)
        print("MPFI provenance JSON/CSV are current and cross-linked")
    else:
        csv_path.write_bytes(csv_bytes)
        json_path.write_bytes(json_bytes)
        print(f"wrote {csv_path}")
        print(f"wrote {json_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
