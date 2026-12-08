#!/usr/bin/env python3
"""Summarise a completed `run_verification.ps1` log into a structured receipt.

The gate writes a free-form log, a one-line exit file and (since stage 4) a
small run receipt `.lake/gate/GATE_RUN.json` with the timing of every section.
This script turns them into one machine-readable receipt: toolchain versions,
host, the sections that ran with their durations, every `#print axioms`
result (with wrapped lines joined), the axiom sets that occurred, the
warnings grouped by module family and compared with the recorded baseline,
and the hashes that identify the log and the source manifest the gate ran
against.

Usage:
    python scripts/summarize_gate_log.py --log .lake/gate/gate.log \\
        --exit-file .lake/gate/gate.exit --run-json <project>/.lake/gate/GATE_RUN.json \\
        --kernel-axioms-check KERNEL_AXIOMS_CHECK.lean SELECTOR_GEOMETRY_AXIOMS_CHECK.lean ... \\
        --manifest-sha256 <sha256 of SOURCE_MANIFEST.json at gate time> \\
        --label gate-2026-09-05 --output external/GATE_RECEIPT_20260905.json

    python scripts/summarize_gate_log.py --log ... --exit-file ... \\
        --write-warnings-baseline external/WARNINGS_BASELINE.json --output ...

The v2 run receipt records the manifest hash and before/after content
snapshots. An optional operator-supplied hash must agree. --require-release
additionally checks the current inputs and requires every section including
negative controls. Historical logs without bound run evidence remain readable
but cannot acquire a successful v3 receipt. Output belongs outside the source
manifest (normally .lake/gate/<run>/ or the CI artifact directory).

Warnings are counted as distinct *sites* keyed by (file, normalised message):
Lake replays the messages of an already-built module every time it is a
requested target, so raw `warning:` lines overcount by an order of magnitude,
and line numbers move with every edit.  The baseline records the count per
(file, message) for handwritten modules and the per-family totals; a receipt
fails when a handwritten module gains a new message kind or more occurrences
of a recorded one.
"""
from __future__ import annotations

import argparse
import datetime as dt
import hashlib
import json
import platform
import re
from collections import Counter
from pathlib import Path

from gate_evidence import (SECTION_ORDER, expected_sections, read_json,
                           snapshot, binding_problems)

ALLOWED_AXIOMS = ("propext", "Classical.choice", "Quot.sound")
SECTION_RE = re.compile(r"^== (.*) ==$")
SECTION_START_RE = re.compile(r"^-- section (?P<key>\S+) started (?P<when>\S+)$")
# The gate prints seconds in the invariant culture since stage 4; older logs
# (and hosts with a Russian locale) may carry `1 029,5`, so digits, spaces,
# no-break spaces, commas and dots are all accepted and normalised below.
SECTION_END_RE = re.compile(r"^-- section (?P<key>\S+) finished in (?P<seconds>[\d.,\s ]+) s$")
SECTION_SKIP_RE = re.compile(r"^-- section (?P<key>\S+) skipped \((?P<reason>.*)\)$")
HOST_RE = re.compile(r"^-- host (?P<name>\S+) processors=(?P<cpus>\d+) memory_gib=(?P<mem>[\d\s,.]+?) "
                     r"lean_threads=(?P<threads>\d+) profile=(?P<profile>\S+) negative_controls=(?P<neg>\S+)$")
# Declaration names may themselves end in a prime (`hous_mul_self'`), so the
# name is everything up to the closing quote that precedes the fixed suffix.
AXIOMS_START_RE = re.compile(r"^'(?P<name>.+)' depends on axioms: \[(?P<rest>.*)$")
NO_AXIOMS_RE = re.compile(r"^'(?P<name>.+)' does not depend on any axioms$")
PRINT_AXIOMS_RE = re.compile(r"^\s*#print axioms\s+(\S+)")
LEAN_ERROR_RE = re.compile(r"(^|:\d+:\d+: )error\b")
EXIT_RE = re.compile(r"exit=(?P<exit>-?\d+)\s+elapsed_ms=(?P<elapsed>\d+)")
WARNING_RE = re.compile(r"^warning: (?P<path>\S+?\.lean):(?P<line>\d+):(?P<col>\d+): (?P<msg>.*)$")
FINAL_LINES = {
    "ALL MATHLIB BRYANT CHECKS PASSED": "full",
    "ALL STATIC BRYANT CHECKS PASSED (profile static; no Lean elaboration)": "static",
}


def sha256_of(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for block in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(block)
    return digest.hexdigest()


def read_log_lines(path: Path) -> list[str]:
    raw = path.read_bytes()
    if raw.startswith(b"\xff\xfe") or raw.startswith(b"\xfe\xff"):
        text = raw.decode("utf-16", errors="replace")
    else:
        text = raw.decode("utf-8-sig", errors="replace")
    return text.splitlines()


def parse_axioms(lines: list[str]) -> list[dict[str, object]]:
    results: list[dict[str, object]] = []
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
            results.append({"name": match.group("name"), "axioms": axioms})
        else:
            match = NO_AXIOMS_RE.match(line)
            if match:
                results.append({"name": match.group("name"), "axioms": []})
        index += 1
    return results


def parse_sections(lines: list[str]) -> list[dict[str, object]]:
    sections: list[dict[str, object]] = []
    current_title = ""
    by_key: dict[str, dict[str, object]] = {}
    for number, line in enumerate(lines, start=1):
        title = SECTION_RE.match(line)
        if title:
            current_title = title.group(1)
            sections.append({"line": number, "title": current_title, "key": None, "status": "unknown"})
            continue
        start = SECTION_START_RE.match(line)
        if start:
            entry = sections[-1] if sections and sections[-1]["key"] is None else {"line": number, "title": current_title}
            if not sections or entry is not sections[-1]:
                sections.append(entry)
            entry.update({"key": start.group("key"), "status": "running", "started": start.group("when")})
            by_key[start.group("key")] = entry
            continue
        end = SECTION_END_RE.match(line)
        if end and end.group("key") in by_key:
            by_key[end.group("key")]["status"] = "passed"
            digits = re.sub(r"[\s ]", "", end.group("seconds")).replace(",", ".")
            by_key[end.group("key")]["seconds"] = float(digits)
            continue
        skip = SECTION_SKIP_RE.match(line)
        if skip:
            entry = sections[-1] if sections and sections[-1]["key"] is None else {"line": number, "title": current_title}
            if not sections or entry is not sections[-1]:
                sections.append(entry)
            entry.update({"key": skip.group("key"), "status": "skipped", "reason": skip.group("reason")})
    return sections


def family_of(path: str) -> str:
    parts = path.replace("\\", "/").split("/")
    if "Generated" in parts:
        idx = parts.index("Generated")
        nxt = parts[idx + 1] if idx + 1 < len(parts) else "?"
        return "Generated/" + (nxt[:-5] if nxt.endswith(".lean") else nxt)
    if len(parts) == 2 and parts[0] == "BryantVerification":
        return "handwritten"
    return "other:" + "/".join(parts[:2])


def normalise_message(msg: str) -> str:
    msg = re.sub(r"`[^`]*`", "`_`", msg)
    return msg.strip()[:120]


def collect_warnings(lines: list[str]) -> dict[str, object]:
    sites: set[tuple[str, int, int, str]] = set()
    for line in lines:
        match = WARNING_RE.match(line.strip())
        if match:
            sites.add((match.group("path").replace("\\", "/"), int(match.group("line")),
                       int(match.group("col")), match.group("msg")))
    by_family: dict[str, int] = {}
    handwritten: dict[str, int] = {}
    for path, _line, _col, msg in sites:
        fam = family_of(path)
        by_family[fam] = by_family.get(fam, 0) + 1
        if fam == "handwritten":
            key = f"{path} :: {normalise_message(msg)}"
            handwritten[key] = handwritten.get(key, 0) + 1
    return {
        "sites": len(sites),
        "by_family": dict(sorted(by_family.items(), key=lambda kv: (-kv[1], kv[0]))),
        "handwritten": dict(sorted(handwritten.items())),
    }


def compare_with_baseline(current: dict[str, object], baseline: dict[str, object]) -> dict[str, object]:
    base_hand = baseline.get("handwritten", {})
    new_or_grown = {
        key: {"now": count, "baseline": base_hand.get(key, 0)}
        for key, count in current["handwritten"].items()
        if count > base_hand.get(key, 0)
    }
    resolved = {key: count for key, count in base_hand.items() if key not in current["handwritten"]}
    base_fam = baseline.get("by_family", {})
    delta = {
        fam: current["by_family"].get(fam, 0) - base_fam.get(fam, 0)
        for fam in sorted(set(current["by_family"]) | set(base_fam))
        if current["by_family"].get(fam, 0) != base_fam.get(fam, 0)
    }
    return {
        "baseline_log_sha256": baseline.get("source_log_sha256"),
        "handwritten_new_or_grown": new_or_grown,
        "handwritten_resolved": resolved,
        "family_delta": delta,
        "pass": not new_or_grown,
    }


def validate_run(run: dict | None, sections: list[dict], lines: list[str], kind: str,
                 project: Path, verify_current: bool = False) -> list[str]:
    """Cross-check independent log events, run selection, timings and content IDs."""
    problems = []
    if not run or run.get('receipt_version') != 2:
        return ['missing source-bound v2 run receipt; historical receipts cannot certify a new release']
    try:
        expected = expected_sections(run)
        if [s.get('key') for s in sections] != SECTION_ORDER:
            problems.append('log must contain every section exactly once, in gate order')
        records = run.get('sections', [])
        if [s.get('key') for s in records] != SECTION_ORDER:
            problems.append('run receipt must contain every section exactly once, in gate order')
        for key, status in expected.items():
            log_items = [s for s in sections if s.get('key') == key]
            run_items = [s for s in records if s.get('key') == key]
            if len(log_items) != 1 or len(run_items) != 1:
                continue
            logged, recorded = log_items[0], run_items[0]
            if logged.get('status') != status or recorded.get('status') != status:
                problems.append(f'{key}: status contradicts selected profile/sections')
            if status == 'passed':
                if logged.get('started') != recorded.get('started'):
                    problems.append(f'{key}: start time differs between log and run receipt')
                if not isinstance(logged.get('seconds'), (int, float)) or not isinstance(recorded.get('seconds'), (int, float)):
                    problems.append(f'{key}: missing duration')
                elif logged['seconds'] < 0 or abs(logged['seconds'] - recorded['seconds']) > 0.11:
                    problems.append(f'{key}: invalid or inconsistent duration')
                starts = sum(bool(SECTION_START_RE.match(s) and SECTION_START_RE.match(s).group('key') == key) for s in lines)
                ends = sum(bool(SECTION_END_RE.match(s) and SECTION_END_RE.match(s).group('key') == key) for s in lines)
                if starts != 1 or ends != 1:
                    problems.append(f'{key}: expected one start and one finish event')
            elif logged.get('reason') != recorded.get('reason'):
                problems.append(f'{key}: skip reason differs')
        complete = all(status == 'passed' for status in expected.values())
        expected_kind = ('partial' if run.get('from') or run.get('skip') else
                         'static' if run['profile'] == 'static' else
                         'full' if complete else 'partial')
        if kind != expected_kind or run.get('complete') is not complete:
            problems.append('final marker or complete flag contradicts selected sections')
        markers = [s.strip() for s in lines if s.strip() in FINAL_LINES or s.strip().startswith('PARTIAL GATE COMPLETED')]
        if len(markers) != 1 or not lines or next((s.strip() for s in reversed(lines) if s.strip()), '') != markers[-1]:
            problems.append('expected exactly one success marker, at the end of the log')
        before, after = run.get('inputs_before'), run.get('inputs_after')
        if not before or before != after or run.get('inputs_unchanged') is not True:
            problems.append('gate inputs missing or changed during the run')
        run_id = run.get('run_id')
        if not run_id or not before:
            problems.append('missing run ID or initial snapshot')
        else:
            for event in ('start', 'finish'):
                marker = f"-- gate evidence {event} {run_id} {before['project']['sha256']}"
                if lines.count(marker) != 1:
                    problems.append(f'{event}: log belongs to another run or source snapshot')
            if verify_current and snapshot(project, run['profile'] == 'full') != before:
                problems.append('current inputs differ from the gate snapshot')
        start = dt.datetime.fromisoformat(run['started'])
        finish = dt.datetime.fromisoformat(run['finished'])
        elapsed = float(run['elapsed_seconds'])
        if start.tzinfo is None or finish.tzinfo is None or elapsed < 0 or abs((finish - start).total_seconds() - elapsed) > 0.2:
            problems.append('invalid run timestamps/duration')
        for record in records:
            if record.get('status') == 'passed':
                at = dt.datetime.fromisoformat(record['started'])
                if not start <= at <= finish or at + dt.timedelta(seconds=record['seconds']) > finish + dt.timedelta(seconds=0.2):
                    problems.append(f"{record['key']}: timing outside the run")
        for section, name in [('axioms', 'AXIOM_AUDIT'), ('negative', 'NEGATIVE_CONTROLS_RECEIPT')]:
            if expected[section] != 'passed':
                continue
            attachment = run.get('audit_receipts', {}).get(name)
            if not attachment:
                problems.append(f'{name}: missing fresh audit attachment')
                continue
            path = (project / attachment['path']).resolve()
            if not path.is_relative_to((project / '.lake' / 'gate').resolve()):
                problems.append(f'{name}: attachment outside the gate artifact directory')
                continue
            if sha256_of(path) != attachment['sha256']:
                problems.append(f'{name}: attachment hash mismatch')
                continue
            receipt = read_json(path)
            if receipt.get('pass') is not True or receipt.get('run_id') != run_id:
                problems.append(f'{name}: audit failed or belongs to another run')
            problems.extend(f'{name}: {p}' for p in binding_problems(receipt, before['proof_inputs']))
    except (KeyError, TypeError, ValueError, OSError) as error:
        problems.append(f'invalid run evidence: {error}')
    return problems


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--log", type=Path, required=True)
    parser.add_argument("--exit-file", type=Path, required=True)
    parser.add_argument("--run-json", type=Path, default=None,
                        help="the .lake/gate/GATE_RUN.json written by run_verification.ps1")
    parser.add_argument('--require-release', action='store_true',
                        help='require a complete run with negative controls and unchanged current inputs')
    parser.add_argument('--project', type=Path, default=Path(__file__).resolve().parents[1])
    parser.add_argument("--kernel-axioms-check", type=Path, nargs="*", default=[],
                        help="every file whose `#print axioms` directives the gate runs")
    parser.add_argument("--manifest-sha256", default="")
    parser.add_argument("--warnings-baseline", type=Path, default=None,
                        help="external/WARNINGS_BASELINE.json to compare against (default: that path if it exists)")
    parser.add_argument("--write-warnings-baseline", type=Path, default=None,
                        help="write the warnings of this log as the new baseline")
    parser.add_argument("--label", default="")
    parser.add_argument("--note", default="")
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()

    project = args.project.resolve()
    lines = read_log_lines(args.log)
    exit_text = args.exit_file.read_text(encoding="utf-8-sig").strip()
    exit_match = EXIT_RE.search(exit_text)
    if not exit_match:
        raise SystemExit(f"cannot parse exit file: {exit_text!r}")
    exit_code = int(exit_match.group("exit"))
    elapsed_ms = int(exit_match.group("elapsed"))

    end_local = dt.datetime.fromtimestamp(args.exit_file.stat().st_mtime).astimezone()
    start_local = end_local - dt.timedelta(milliseconds=elapsed_ms)

    sections = parse_sections(lines)
    toolchain: list[str] = []
    host: dict[str, object] = {"name": platform.node(), "platform": platform.platform(),
                               "source": "summarizer machine"}
    for number, line in enumerate(lines):
        hm = HOST_RE.match(line.strip())
        if hm:
            host = {
                "name": hm.group("name"),
                "logical_processors": int(hm.group("cpus")),
                "memory_gib": hm.group("mem").strip(),
                "lean_threads": int(hm.group("threads")),
                "profile": hm.group("profile"),
                "negative_controls": hm.group("neg"),
                "source": "gate log",
            }
        if line == "== Toolchain ==":
            for candidate in lines[number + 1 : number + 6]:
                if candidate.startswith("==") or candidate.startswith("-- section"):
                    if candidate.startswith("=="):
                        break
                    continue
                if candidate.startswith("-- host"):
                    continue
                toolchain.append(candidate.strip())

    axiom_results = parse_axioms(lines)
    axiom_sets: dict[str, int] = {}
    offenders: list[dict[str, object]] = []
    for result in axiom_results:
        key = ", ".join(result["axioms"]) if result["axioms"] else "(none)"
        axiom_sets[key] = axiom_sets.get(key, 0) + 1
        if any(axiom not in ALLOWED_AXIOMS for axiom in result["axioms"]):
            offenders.append(result)

    declared: list[str] = []
    for check_file in args.kernel_axioms_check:
        for line in check_file.read_text(encoding="utf-8").splitlines():
            match = PRINT_AXIOMS_RE.match(line)
            if match:
                declared.append(match.group(1))
    reported_names = {result["name"] for result in axiom_results}
    # A check file may `open` a namespace and print a short name; Lean reports
    # the fully qualified one, so a declared name also counts when reported
    # with a namespace prefix.
    missing = [
        name for name in declared
        if name not in reported_names
        and not any(reported.endswith("." + name) for reported in reported_names)
    ]

    pass_lines = [line for line in lines if line.startswith("PASS")]
    warning_count = sum(1 for line in lines if "warning:" in line)
    error_count = sum(1 for line in lines if LEAN_ERROR_RE.search(line))
    kind = "incomplete"
    for line in lines:
        stripped = line.strip()
        if stripped in FINAL_LINES:
            kind = FINAL_LINES[stripped]
        elif stripped.startswith("PARTIAL GATE COMPLETED"):
            kind = "partial"
    final_ok = kind != "incomplete"

    warnings = collect_warnings(lines)
    baseline_path = args.warnings_baseline
    if baseline_path is None:
        candidate = project / "external" / "WARNINGS_BASELINE.json"
        baseline_path = candidate if candidate.exists() else None
    comparison = None
    if baseline_path is not None and baseline_path.exists():
        comparison = compare_with_baseline(warnings, json.loads(baseline_path.read_text(encoding="utf-8")))
    if args.write_warnings_baseline is not None:
        baseline = {
            "generator": "scripts/summarize_gate_log.py",
            "source_log_sha256": sha256_of(args.log),
            "label": args.label,
            "sites": warnings["sites"],
            "by_family": warnings["by_family"],
            "handwritten": warnings["handwritten"],
        }
        args.write_warnings_baseline.parent.mkdir(parents=True, exist_ok=True)
        args.write_warnings_baseline.write_text(json.dumps(baseline, indent=2, ensure_ascii=False) + "\n",
                                                encoding="utf-8", newline="\n")
        print(f"wrote warnings baseline {args.write_warnings_baseline}: {warnings['sites']} sites")

    run_receipt = None
    if args.run_json is not None and args.run_json.exists():
        run_receipt = json.loads(args.run_json.read_text(encoding="utf-8-sig"))

    problems = validate_run(run_receipt, sections, lines, kind, project, args.require_release)
    if error_count:
        problems.append(f'log contains {error_count} error line(s)')
    if exit_code != 0:
        problems.append(f'gate process exited with {exit_code}')
    if not final_ok or offenders or missing:
        problems.append('incomplete log, forbidden axioms or missing declarations')
    if comparison is not None and not comparison['pass']:
        problems.append('new handwritten warnings')
    if run_receipt and run_receipt.get('receipt_version') == 2:
        try:
            start_local = dt.datetime.fromisoformat(run_receipt['started'])
            end_local = dt.datetime.fromisoformat(run_receipt['finished'])
            real_elapsed_ms = round(float(run_receipt['elapsed_seconds']) * 1000)
            # A wrapper measures a slightly wider interval, but never zero.
            if elapsed_ms <= 0 or abs(elapsed_ms - real_elapsed_ms) > max(10000, real_elapsed_ms * 0.02):
                problems.append('exit-file duration contradicts run receipt')
            elapsed_ms = real_elapsed_ms
            manifest_sha = run_receipt['inputs_before']['source_manifest_sha256']
            if args.manifest_sha256 and args.manifest_sha256 != manifest_sha:
                problems.append('operator-supplied manifest hash differs from snapshot')
            args.manifest_sha256 = manifest_sha
            if kind == 'full':
                registry = read_json(project / 'claims.json')
                expected_claims = Counter(c['name'] for c in registry['claims'])
                if Counter(r['name'] for r in axiom_results) != expected_claims:
                    problems.append('full log axiom results differ from the exact claim registry')
        except (KeyError, TypeError, ValueError, OSError) as error:
            problems.append(f'invalid timing/registry evidence: {error}')
    if args.require_release and kind != 'full':
        problems.append('release requires every section including negative controls')
    gate_pass = not problems
    receipt = {
        "receipt_version": 3,
        "generator": "scripts/summarize_gate_log.py",
        "label": args.label,
        "gate": {
            "script": "run_verification.ps1",
            "kind": kind,
            "complete": kind == "full" and gate_pass,
            "exit_code": exit_code,
            "elapsed_ms": elapsed_ms,
            "elapsed_minutes": round(elapsed_ms / 60000, 1),
            "started_local": start_local.isoformat(timespec="seconds"),
            "finished_local": end_local.isoformat(timespec="seconds"),
            "final_line_present": final_ok,
            "pass": gate_pass,
            'release_pass': gate_pass and kind == 'full' and args.require_release,
        },
        'problems': problems,
        "host": host,
        "toolchain": toolchain,
        "source_manifest_sha256_at_gate": args.manifest_sha256,
        "log": {
            "path": str(args.log),
            "bytes": args.log.stat().st_size,
            "lines": len(lines),
            "sha256": sha256_of(args.log),
        },
        "sections": sections,
        "run": run_receipt,
        "pass_lines": len(pass_lines),
        "warning_lines": warning_count,
        "warnings": {
            "sites": warnings["sites"],
            "by_family": warnings["by_family"],
            "handwritten": warnings["handwritten"],
            "baseline": str(baseline_path) if baseline_path is not None else None,
            "comparison": comparison,
        },
        "error_lines": error_count,
        "axioms": {
            "allowlist": list(ALLOWED_AXIOMS),
            "check_files": [check_file.name for check_file in args.kernel_axioms_check],
            "declared_in_check_files": len(declared),
            "reported": len(axiom_results),
            "sets": axiom_sets,
            "outside_allowlist": offenders,
            "declared_but_not_reported": missing,
        },
        "note": args.note,
    }
    output = json.dumps(receipt, indent=2, ensure_ascii=False) + "\n"
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(output, encoding="utf-8", newline="\n")
    for problem in problems:
        print('PROBLEM: ' + problem)
    timed = [s for s in sections if s.get("seconds") is not None]
    print(f"wrote {args.output}: kind={kind} exit={exit_code} elapsed_ms={elapsed_ms} "
          f"sections={len(timed)} timed/{len(sections)} "
          f"axiom results={len(axiom_results)} offenders={len(offenders)} "
          f"missing={len(missing)} warning lines={warning_count} sites={warnings['sites']} "
          f"errors={error_count}"
          + (f" warnings vs baseline: {'ok' if comparison['pass'] else 'NEW HANDWRITTEN WARNINGS'}"
             if comparison else ""))
    return 0 if gate_pass else 1


if __name__ == "__main__":
    raise SystemExit(main())
