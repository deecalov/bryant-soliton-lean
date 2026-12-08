#!/usr/bin/env python3
"""Exact axiom audit of the gate's `#print axioms` outputs.

The gate runs every check file of `claims.json` with `lake env lean --trust=0`
and saves the output as `<outputs-dir>/<file name>.txt`.  This script parses
those outputs (joining wrapped axiom lists), and fails unless

* every registered claim is reported exactly once,
* no reported name is unregistered,
* every reported axiom belongs to the allowlist `{propext, Classical.choice,
  Quot.sound}`,
* no output mentions `Lean.ofReduceBool` or `native_decide`, and
* no output contains a Lean error.

It writes a source-bound receipt with the axiom set of every claim. Raw
outputs need .txt.json sidecars written by Invoke-AxiomCheck. Full gates
write fresh receipts to their own .lake/gate/<run>/ directory. --check
compares semantic results and source identities, excluding the run ID.

    python scripts/audit_axioms.py --outputs-dir .lake/gate/<run>/axiom-audit --check

`--receipt-only` needs no Lean output: it verifies that the recorded receipt
belongs to the current registry (same claims, same check files, allowlisted
axiom sets, `pass` true AND the current proof source hash). Legacy unbound
receipts are rejected. The static gate profile and CI use it; the full
gate re-derives the receipt from fresh outputs.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

from gate_evidence import binding_problems, proof_inputs, read_json, sha256

PROJECT = Path(__file__).resolve().parents[1]
AXIOMS_START_RE = re.compile(r"^'(?P<name>.+)' depends on axioms: \[(?P<rest>.*)$")
NO_AXIOMS_RE = re.compile(r"^'(?P<name>.+)' does not depend on any axioms$")
ERROR_RE = re.compile(r"(^|:\d+:\d+: )error\b")
BYPASS_RE = re.compile(r"Lean\.ofReduceBool|native_decide")


def read(path: Path) -> str:
    raw = path.read_bytes()
    if raw.startswith(b"\xff\xfe") or raw.startswith(b"\xfe\xff"):
        return raw.decode("utf-16", errors="replace").replace("\r\n", "\n")
    return raw.decode("utf-8-sig", errors="replace").replace("\r\n", "\n")


def parse_results(text: str) -> list[tuple[str, list[str]]]:
    lines = text.splitlines()
    results: list[tuple[str, list[str]]] = []
    index = 0
    while index < len(lines):
        line = lines[index]
        match = AXIOMS_START_RE.match(line)
        if match:
            body = match.group("rest")
            while "]" not in body and index + 1 < len(lines):
                index += 1
                body += " " + lines[index].strip()
            body = body.split("]", 1)[0]
            axioms = [item.strip() for item in body.split(",") if item.strip()]
            results.append((match.group("name"), axioms))
        else:
            match = NO_AXIOMS_RE.match(line)
            if match:
                results.append((match.group("name"), []))
        index += 1
    return results


def receipt_only(registry: dict, output: Path) -> int:
    allowlist = set(registry["allowlist"])
    if not output.exists():
        print(f"FAIL: axiom audit receipt {output} is missing")
        return 1
    receipt = json.loads(read(output))
    problems: list[str] = binding_problems(receipt, proof_inputs(PROJECT))
    if not receipt.get("pass"):
        problems.append("recorded receipt has pass = false")
    if receipt.get("problems"):
        problems.append(f"recorded receipt lists {len(receipt['problems'])} problem(s)")
    if set(receipt.get("allowlist", [])) != allowlist:
        problems.append("recorded allowlist differs from claims.json")
    recorded = {(c["check_file"], c["name"]): c for c in receipt.get("claims", [])}
    if len(recorded) != len(receipt.get('claims', [])):
        problems.append('duplicate claims in recorded receipt')
    expected = {(c["check_file"], c["name"]) for c in registry["claims"]}
    for key in sorted(expected - set(recorded)):
        problems.append(f"claim not in recorded receipt: {key[1]} ({key[0]})")
    for key in sorted(set(recorded) - expected):
        problems.append(f"recorded claim not in registry: {key[1]} ({key[0]})")
    for key in sorted(expected & set(recorded)):
        axioms = recorded[key].get("axioms")
        if axioms is None:
            problems.append(f"claim without axiom set in recorded receipt: {key[1]}")
        elif any(a not in allowlist for a in axioms):
            problems.append(f"non-allowlisted axioms recorded for {key[1]}: {axioms}")
    for problem in problems:
        print("PROBLEM: " + problem)
    if problems:
        print(f"FAIL: recorded axiom audit receipt does not match claims.json ({len(problems)} problem(s))")
        return 1
    print(f"PASS: recorded axiom audit receipt covers all {len(expected)} claims of claims.json "
          f"with allowlist {sorted(allowlist)}")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--claims", type=Path, default=PROJECT / "claims.json")
    parser.add_argument("--outputs-dir", type=Path, default=None)
    parser.add_argument("--output", type=Path, default=PROJECT / "external" / "AXIOM_AUDIT.json")
    parser.add_argument("--check", action="store_true")
    parser.add_argument('--run-id', help='require every raw output to belong to this gate run')
    parser.add_argument("--receipt-only", action="store_true",
                        help="verify the recorded receipt against claims.json without Lean outputs")
    args = parser.parse_args()

    registry = json.loads(read(args.claims))
    if args.receipt_only:
        return receipt_only(registry, args.output)
    if args.outputs_dir is None:
        parser.error("--outputs-dir is required unless --receipt-only is given")
    allowlist = set(registry["allowlist"])
    problems: list[str] = []
    binding = proof_inputs(PROJECT)
    files_report: dict[str, dict] = {}
    claims_report: list[dict] = []

    for check in registry["check_files"]:
        output_path = args.outputs_dir / (Path(check).name + ".txt")
        if not output_path.exists():
            problems.append(f"{check}: no output file {output_path}")
            continue
        metadata_path = output_path.with_suffix(output_path.suffix + '.json')
        if not metadata_path.exists():
            problems.append(f'{check}: missing source-bound output metadata')
        else:
            metadata = read_json(metadata_path)
            problems.extend(f'{check}: {problem}' for problem in binding_problems(metadata, binding))
            if metadata.get('output_sha256') != sha256(output_path):
                problems.append(f'{check}: output hash does not match metadata')
            if args.run_id and metadata.get('run_id') != args.run_id:
                problems.append(f'{check}: output belongs to another gate run')
        text = read(output_path)
        if BYPASS_RE.search(text):
            problems.append(f"{check}: native-reduction trust bypass mentioned in output")
        errors = [ln for ln in text.splitlines() if ERROR_RE.search(ln)]
        if errors:
            problems.append(f"{check}: {len(errors)} Lean error line(s): {errors[0][:160]}")
        results = parse_results(text)
        reported: dict[str, list[list[str]]] = {}
        for name, axioms in results:
            reported.setdefault(name, []).append(axioms)
        claims = [c for c in registry["claims"] if c["check_file"] == check]
        matched_names: set[str] = set()
        for claim in claims:
            candidates = [n for n in reported if n == claim["name"]]
            if not candidates:
                candidates = [n for n in reported if n.endswith("." + claim["print_name"])
                              or n == claim["print_name"]]
            if len(candidates) != 1 or len(reported[candidates[0]]) != 1:
                problems.append(f"{check}: claim {claim['name']} reported {len(candidates)} time(s)")
                claims_report.append({"name": claim["name"], "check_file": check,
                                      "axioms": None, "tier": claim["tier"]})
                continue
            axioms = reported[candidates[0]][0]
            matched_names.add(candidates[0])
            outside = [a for a in axioms if a not in allowlist]
            if outside:
                problems.append(f"{check}: {claim['name']} uses non-allowlisted axioms {outside}")
            claims_report.append({"name": claim["name"], "check_file": check,
                                  "axioms": axioms, "tier": claim["tier"]})
        extra = sorted(set(reported) - matched_names)
        for name in extra:
            problems.append(f"{check}: unregistered result {name}")
        sets: dict[str, int] = {}
        for _, axioms in results:
            key = ", ".join(axioms) if axioms else "(none)"
            sets[key] = sets.get(key, 0) + 1
        files_report[check] = {
            "declared": len(claims),
            "reported": len(results),
            "axiom_sets": dict(sorted(sets.items())),
        }

    if proof_inputs(PROJECT) != binding:
        problems.append('proof inputs changed while auditing axiom outputs')
    receipt = {
        "receipt_version": 2,
        "generator": "scripts/audit_axioms.py",
        'source_binding': binding,
        'run_id': args.run_id,
        "allowlist": sorted(allowlist),
        "pass": not problems,
        "problems": problems,
        "check_files": files_report,
        "claims": claims_report,
    }
    text = json.dumps(receipt, indent=2, ensure_ascii=False) + "\n"
    total = sum(f["reported"] for f in files_report.values())
    status = (f"{len(claims_report)} claims, {total} results, "
              f"{len(problems)} problem(s)")

    for problem in problems:
        print("PROBLEM: " + problem)
    if args.check:
        recorded = args.output.read_text(encoding="utf-8") if args.output.exists() else ""
        if problems:
            print(f"FAIL: axiom audit: {status}")
            return 1
        old_receipt = json.loads(recorded) if recorded else {}
        comparable = {k: v for k, v in receipt.items() if k != 'run_id'}
        if {k: v for k, v in old_receipt.items() if k != 'run_id'} != comparable:
            print(f"FAIL: axiom audit receipt differs from {args.output}; {status}")
            return 1
        print(f"PASS: axiom audit is current: {status}, allowlist {sorted(allowlist)}")
        return 0
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(text, encoding="utf-8", newline="\n")
    print(f"wrote {args.output}: {status}")
    return 0 if not problems else 1


if __name__ == "__main__":
    sys.exit(main())
