#!/usr/bin/env python3
"""The claim registry: `claims.json` is the single source of the `#print axioms`
check files.

`claims.json` lists every declaration whose axioms the gate audits, the check
file it is printed from, the module that declares it, its tier (public
capstone / kernel lemma / generated endpoint) and, where recorded, the
TRUST_BOUNDARY item it belongs to.  The five check files
(`KERNEL_AXIOMS_CHECK.lean`, the selector and boundary checks, the two
shared-SSA axiom files) are *generated* from it, so a theorem is audited iff it
is registered, and `scripts/audit_axioms.py` can require that every registered
claim appears in the gate output with only the allowed axioms.

    python scripts/generate_claims.py --bootstrap   # once: registry from the existing files
    python scripts/generate_claims.py               # write the check files from the registry
    python scripts/generate_claims.py --check       # gate: files must match the registry
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

PROJECT = Path(__file__).resolve().parents[1]
CLAIMS = PROJECT / "claims.json"
CHECK_FILES = [
    "KERNEL_AXIOMS_CHECK.lean",
    "SELECTOR_GEOMETRY_AXIOMS_CHECK.lean",
    "CENTERED_BOUNDARY_COMPATIBILITY_AXIOMS_CHECK.lean",
    "BryantVerification/MPFISharedSSAMassPrimaryChunk000Axioms.lean",
    "BryantVerification/MPFISharedSSACoefficientReusePair008009Axioms.lean",
]
ALLOWLIST = ["propext", "Classical.choice", "Quot.sound"]
PRINT_RE = re.compile(r"^#print axioms\s+(\S+)\s*$")
DECL_RE = re.compile(
    r"^(?:@\[[^\]]*\]\s*)?(?:(?:private|protected|noncomputable|nonrec|partial|unsafe)\s+)*"
    r"(?:theorem|lemma|def|instance|structure|abbrev|class|inductive|opaque)\s+([^\s:({⦃\[]+)")
PUBLIC = {
    "BryantVerification.verifiedNormalizedBryantProfile_of_supportedDimension",
    "BryantVerification.Generated.ScalarChainAssemblyChunks.N3.solitonBounds",
    "BryantVerification.Generated.ScalarChainAssemblyChunks.N4.solitonBounds",
    "BryantVerification.Generated.ScalarChainAssemblyChunks.N5.solitonBounds",
    "BryantVerification.Generated.ScalarChainAssemblyChunks.N6.solitonBounds",
    "BryantVerification.Generated.ScalarChainAssemblyChunks.N3.atlasShadowing",
    "BryantVerification.Generated.ScalarChainAssemblyChunks.N4.atlasShadowing",
    "BryantVerification.Generated.ScalarChainAssemblyChunks.N5.atlasShadowing",
    "BryantVerification.Generated.ScalarChainAssemblyChunks.N6.atlasShadowing",
    "BryantVerification.exists_bryantCartesianSoliton_data",
    "BryantVerification.exists_bryantCartesianSoliton",
    "BryantVerification.exists_bryantCartesianSolitonMetric",
    "BryantVerification.CartesianChart.cartPathInf_package",
    "BryantVerification.exists_bryantSolitonData",
    "BryantVerification.bryantSolitonData_dim3",
    "BryantVerification.bryantSolitonData_dim4",
    "BryantVerification.bryantSolitonData_dim5",
    "BryantVerification.bryantSolitonData_dim6",
    "BryantVerification.flat_not_bryantSolitonData",
    "BryantVerification.BryantSpace.instEMetricSpace",
    "BryantVerification.BryantSpace.instCompleteSpace",
    "BryantVerification.MPFIKernel.ConcreteSelectorGeometry.all_rows_selector_geometry_coverage",
    "BryantVerification.MPFIKernel.MPFIRowCoverage.concrete_rowsCover_intended",
}
NOT_GATED = [
    {"path": "BryantVerification/MPFISourceCorrespondence.lean",
     "reason": "full 103016-record physical transcript theorem: generated source, measured projection about 15 GB .olean / 90 CPU-hours, not build-gated (docs/CONCRETE_ROWS_SOUND_ROADMAP.md, section 4.4)"},
    {"path_prefix": "BryantVerification/Generated/MPFISourceChunks/",
     "reason": "202 chunks / 1610 leaves of the physical transcript; only the aggregate is imported by the not-gated MPFISourceCorrespondence and the row-0 sample is kernel-checked separately"},
    {"path_prefix": "BryantVerification/Generated/MPFIFixedCenteredChunks/",
     "reason": "nested primary replay chunks: a 104-row chunk was stopped after 301 s at ~9.9 GB private memory without an .olean; superseded by the bounded shared-SSA representatives"},
    {"path_prefix": "BryantVerification/Generated/MPFIFixedBoundaryChunks/",
     "reason": "nested boundary replay chunks, same measured limit as the primary chunks; the fixed boundary domains are gated through MPFICenteredBoundaryCompatibilityChunks instead"},
    {"path_prefix": "BryantVerification/Generated/SelectedPhysicalSourceChunks/",
     "reason": "82 bounded modules for 1281 selected records; the routine gate builds N3/Chunk000 (16 records); the separate SelectedPhysicalSourceFamily target checks all chunks"},
    {"path": "BryantVerification/Generated/SelectedPhysicalSourceFamily.lean",
     "reason": "separate kernel target for all 1281 selected records: lake build +BryantVerification.Generated.SelectedPhysicalSourceFamily:olean"},
]


def read(path: Path) -> str:
    return path.read_text(encoding="utf-8").replace("\r\n", "\n")


def parse_check_file(path: Path) -> tuple[dict, list[str]]:
    """Return (layout, print names) of an existing check file."""
    text = read(path)
    imports = re.findall(r"^import\s+(\S+)\s*$", text, flags=re.M)
    opens = re.findall(r"^open\s+(.+?)\s*$", text, flags=re.M)
    header = None
    match = re.search(r"/-!.*?-/", text, flags=re.S)
    if match:
        header = match.group(0)
    names = [m.group(1) for m in (PRINT_RE.match(line) for line in text.splitlines()) if m]
    return {"imports": imports, "opens": opens, "header": header}, names


def declaration_index() -> dict[str, list[str]]:
    """Map fully qualified declaration names to the modules declaring them."""
    index: dict[str, list[str]] = {}
    skipped = tuple(e["path_prefix"] for e in NOT_GATED if "path_prefix" in e)
    files = [p for p in sorted((PROJECT / "BryantVerification").rglob("*.lean"))
             if not p.relative_to(PROJECT).as_posix().startswith(skipped)]
    for path in files:
        stack: list[tuple[str, str]] = []
        for raw in read(path).splitlines():
            line = raw.strip()
            m = re.match(r"^namespace\s+(\S+)", line)
            if m:
                stack.append(("namespace", m.group(1)))
                continue
            m = re.match(r"^section\s*(\S*)", line)
            if m:
                stack.append(("section", m.group(1)))
                continue
            m = re.match(r"^end\b\s*(\S*)", line)
            if m and stack:
                stack.pop()
                continue
            m = DECL_RE.match(raw)
            if m:
                name = m.group(1)
                prefix = ".".join(n for kind, n in stack if kind == "namespace" and n)
                full = f"{prefix}.{name}" if prefix and not name.startswith(prefix) else name
                if not full.startswith("BryantVerification") and prefix:
                    full = f"{prefix}.{name}"
                rel = path.relative_to(PROJECT).as_posix()
                index.setdefault(full, [])
                if rel not in index[full]:
                    index[full].append(rel)
    return index


def resolve_module(name: str, index: dict[str, list[str]]) -> str | None:
    if name in index and len(index[name]) == 1:
        return index[name][0]
    if name.startswith("BryantVerification.Generated."):
        parts = name[len("BryantVerification.Generated."):].split(".")
        for k in range(len(parts) - 1, 0, -1):
            candidate = PROJECT / "BryantVerification" / "Generated" / Path(*parts[:k]).with_suffix(".lean")
            if candidate.exists():
                return candidate.relative_to(PROJECT).as_posix()
    if name in index:
        return index[name][0]
    return None


def tier_of(name: str) -> str:
    if name in PUBLIC:
        return "public"
    if ".Generated." in name:
        return "generated"
    return "kernel"


def bootstrap() -> dict:
    index = declaration_index()
    prior = json.loads(read(CLAIMS))["claims"] if CLAIMS.is_file() else []
    by_name = {(c["check_file"], c["name"]): c for c in prior}
    registry = {
        "version": 1,
        "description": "Registry of every declaration whose axioms the gate audits. The check files are generated from this file by scripts/generate_claims.py; scripts/audit_axioms.py requires every claim to appear in the gate output with axioms inside the allowlist only.",
        "allowlist": ALLOWLIST,
        "check_files": {},
        "claims": [],
        "coverage": {"not_gated": NOT_GATED},
    }
    unresolved = []
    same_check_order = bool(prior)
    for check in CHECK_FILES:
        layout, names = parse_check_file(PROJECT / check)
        registry["check_files"][check] = layout
        if names != [c["print_name"] for c in prior if c["check_file"] == check]:
            same_check_order = False
        for print_name in names:
            full = print_name
            if not full.startswith("BryantVerification"):
                if layout["opens"]:
                    full = layout["opens"][0] + "." + print_name
            key = (check, full)
            same_check_order = same_check_order and key in by_name
            previous = by_name.get(key, {})
            module = previous.get("module")
            if not module or not (PROJECT / module).is_file():
                module = resolve_module(full, index)
            if module is None:
                unresolved.append(full)
            registry["claims"].append({
                **previous,
                "name": full,
                "print_name": print_name,
                "check_file": check,
                "module": module,
                "tier": previous.get("tier", tier_of(full)),
            })
    if same_check_order:
        # The registry interleaves claims from independent check files.
        position = {key: i for i, key in enumerate(by_name)}
        registry["claims"].sort(key=lambda c: position[c["check_file"], c["name"]])
    if unresolved:
        print("unresolved modules for:", file=sys.stderr)
        for name in unresolved:
            print("  " + name, file=sys.stderr)
    return registry


def render(check: str, registry: dict) -> str:
    layout = registry["check_files"][check]
    lines: list[str] = []
    for imp in layout["imports"]:
        lines.append(f"import {imp}")
    lines.append("")
    if layout.get("header"):
        lines.append(layout["header"])
        lines.append("")
    for opened in layout.get("opens", []):
        lines.append(f"open {opened}")
    if layout.get("opens"):
        lines.append("")
    for claim in registry["claims"]:
        if claim["check_file"] == check:
            lines.append(f"#print axioms {claim['print_name']}")
    return "\n".join(lines) + "\n"


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--bootstrap", action="store_true",
                        help="build claims.json from the existing check files")
    parser.add_argument("--check", action="store_true",
                        help="fail unless every check file equals its rendering")
    args = parser.parse_args()

    if args.bootstrap:
        registry = bootstrap()
        CLAIMS.write_text(json.dumps(registry, indent=2, ensure_ascii=False) + "\n",
                          encoding="utf-8", newline="\n")
        print(f"wrote {CLAIMS}: {len(registry['claims'])} claims in {len(CHECK_FILES)} check files")
        return 0

    registry = json.loads(read(CLAIMS))
    keys = [(c["check_file"], c["name"]) for c in registry["claims"]]
    duplicates = sorted({f"{k[1]} in {k[0]}" for k in keys if keys.count(k) > 1})
    if duplicates:
        print("FAIL: duplicate claims: " + ", ".join(duplicates))
        return 1
    status = 0
    for check in registry["check_files"]:
        expected = render(check, registry)
        path = PROJECT / check
        actual = read(path) if path.exists() else ""
        if args.check:
            if actual != expected:
                print(f"FAIL: {check} differs from claims.json")
                status = 1
        else:
            path.write_text(expected, encoding="utf-8", newline="\n")
    total = len(registry["claims"])
    public = sum(1 for c in registry["claims"] if c["tier"] == "public")
    if args.check:
        if status == 0:
            print(f"PASS: {total} claims ({public} public) render the {len(registry['check_files'])} check files exactly")
        return status
    print(f"wrote {len(registry['check_files'])} check files from {total} claims ({public} public)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
