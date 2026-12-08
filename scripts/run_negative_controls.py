#!/usr/bin/env python3
"""Run the negative controls (mutants) of the Lean development.

Each control in ``negative/manifest.json`` describes a mutation of one project
module — a list of exact string replacements, each of which must match the
module text exactly once — together with the expected outcome:

* ``"expect": "error"``: the mutated module must be *rejected* by
  ``lake env lean --trust=0`` (non-zero exit and an ``error`` in the output;
  optionally a required message substring);
* ``"expect": "ok"``: the file must compile.  This documents a positive
  control, for instance that the old public predicate is satisfied by flat
  space.

A control may instead point at a standalone file (``"file"``) that is
compiled as is.  For every module that is mutated, the unmodified module is
compiled once as a *baseline*; if the baseline fails, every mutant of that
module is reported as ``invalid`` rather than ``pass``, because a rejection
would then prove nothing.

The receipt written to ``--output`` binds the project proof inputs and records the
verdicts, exit codes and the first error line of every job (with the scratch
path normalised), never timings.  ``--check`` recomputes it and fails unless
it equals the recorded receipt (apart from run_id) and every control passes.
Full gates write fresh per-run receipts; static checks reject legacy or stale
source bindings. Timings go to ``--timing-output`` if given.

Usage (from the project root, on a machine with the toolchain):
    python scripts/run_negative_controls.py --workers 4 \\
        --output external/NEGATIVE_CONTROLS_RECEIPT.json
    python scripts/run_negative_controls.py --workers 4 --check
"""
from __future__ import annotations

import argparse
import concurrent.futures
import datetime as dt
import hashlib
import json
import os
import re
import subprocess
import sys
import time
from pathlib import Path

from gate_evidence import binding_problems, proof_inputs

PROJECT = Path(__file__).resolve().parents[1]
BUNDLED_BIN = PROJECT.parent / "lean-4.34.0-rc1-windows" / "bin"
ERROR_MARKER = "error"


def sha256_of(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def normalise(text: str) -> str:
    return text.replace("\r\n", "\n")


def toolchain_env() -> dict[str, str]:
    env = dict(os.environ)
    if BUNDLED_BIN.is_dir():
        env["PATH"] = str(BUNDLED_BIN) + os.pathsep + env.get("PATH", "")
        bundled = PROJECT.parent / 'mathlib4'
        if bundled.is_dir() and not (bundled / '.git').exists() and not env.get('BRYANT_OFFLINE_PACKAGES'):
            override = PROJECT / '.lake/negative/OFFLINE_PACKAGES.json'
            subprocess.run([sys.executable, str(PROJECT / 'scripts/check_offline_mathlib.py'),
                str(bundled), '--write-override', str(override)], check=True)
            env['BRYANT_OFFLINE_PACKAGES'] = str(override)
    env.setdefault("LEAN_NUM_THREADS", "4")
    return env


def lean_version(env: dict[str, str]) -> str:
    try:
        out = subprocess.run(["lean", "--version"], capture_output=True, text=True,
                             env=env, cwd=PROJECT, check=False)
        return (out.stdout or out.stderr).strip().splitlines()[0]
    except (OSError, IndexError):
        return "unknown"


class Job:
    def __init__(self, job_id: str, kind: str, expect: str, source_text: str,
                 origin: str, message: str | None = None, control: dict | None = None):
        self.job_id = job_id
        self.kind = kind            # "control" or "baseline"
        self.expect = expect        # "error" or "ok"
        self.source_text = source_text
        self.origin = origin        # module or file path, project-relative
        self.message = message
        self.control = control or {}
        self.exit_code: int | None = None
        self.output = ""
        self.elapsed_s = 0.0
        self.abort: str | None = None


def prepare_jobs(manifest: dict) -> list[Job]:
    jobs: list[Job] = []
    baselines: dict[str, Job] = {}
    for control in manifest["controls"]:
        cid = control["id"]
        if not re.fullmatch(r"[A-Za-z0-9_.-]+", cid):
            raise SystemExit(f"invalid control id {cid!r}")
        expect = control.get("expect", "error")
        if expect not in ("error", "ok"):
            raise SystemExit(f"{cid}: expect must be 'error' or 'ok'")
        if "file" in control:
            path = PROJECT / control["file"]
            text = normalise(path.read_text(encoding="utf-8"))
            jobs.append(Job(cid, "control", expect, text, control["file"],
                            control.get("message"), control))
            continue
        module = control["module"]
        path = PROJECT / module
        text = normalise(path.read_text(encoding="utf-8"))
        if module not in baselines:
            baselines[module] = Job("baseline." + Path(module).stem, "baseline", "ok",
                                    text, module)
        mutated = text
        abort = None
        for step in control["replace"]:
            old = normalise(step["old"])
            new = normalise(step["new"])
            want = int(step.get("count", 1))
            found = mutated.count(old)
            if found != want:
                abort = f"replacement matched {found} time(s), expected {want}: {old[:60]!r}"
                break
            mutated = mutated.replace(old, new)
        job = Job(cid, "control", expect, mutated, module, control.get("message"), control)
        job.abort = abort
        jobs.append(job)
    return list(baselines.values()) + jobs


def run_job(job: Job, scratch: Path, env: dict[str, str]) -> Job:
    if job.abort:
        return job
    target = scratch / f"{job.job_id}.lean"
    target.write_text(job.source_text, encoding="utf-8", newline="\n")
    started = time.monotonic()
    overrides = ['--packages=' + env['BRYANT_OFFLINE_PACKAGES']] if env.get('BRYANT_OFFLINE_PACKAGES') else []
    proc = subprocess.run(["lake", *overrides, "env", "lean", "--trust=0", str(target)],
                          capture_output=True, text=True, encoding="utf-8",
                          errors="replace", env=env, cwd=PROJECT, check=False)
    job.elapsed_s = time.monotonic() - started
    job.exit_code = proc.returncode
    job.output = (proc.stdout or "") + (proc.stderr or "")
    return job


def first_error_line(job: Job, scratch: Path) -> str:
    for line in job.output.splitlines():
        if ERROR_MARKER in line:
            line = line.replace("\r", "")
            line = line.replace(str(scratch), "<scratch>").replace(str(scratch).replace("\\", "/"), "<scratch>")
            return line.strip()[:200]
    return ""


def verdict_of(job: Job, baseline_ok: bool) -> str:
    if job.abort:
        return "abort"
    has_error = ERROR_MARKER in job.output
    if job.expect == "error":
        if job.kind == "control" and not baseline_ok:
            return "invalid"
        rejected = job.exit_code != 0 and has_error
        if rejected and job.message and job.message not in job.output:
            return "fail"
        return "pass" if rejected else "fail"
    compiled = job.exit_code == 0 and not has_error
    return "pass" if compiled else "fail"


def receipt_only(manifest: dict, manifest_path: Path, output: Path) -> int:
    """Check the recorded receipt against the manifest without compiling."""
    if not output.exists():
        print(f"FAIL: negative-control receipt {output} is missing")
        return 1
    receipt = json.loads(output.read_text(encoding="utf-8"))
    problems: list[str] = binding_problems(receipt, proof_inputs(PROJECT))
    if receipt.get("manifest_sha256") != sha256_of(manifest_path):
        problems.append("recorded receipt was produced from a different negative/manifest.json")
    if not receipt.get("pass"):
        problems.append("recorded receipt has pass = false")
    recorded = {j["id"]: j for j in receipt.get("jobs", []) if j.get("kind") == "control"}
    if len(recorded) != sum(j.get('kind') == 'control' for j in receipt.get('jobs', [])):
        problems.append('duplicate controls in recorded receipt')
    expected = {c["id"] for c in manifest["controls"]}
    for control_id in sorted(expected - set(recorded)):
        problems.append(f"control not in recorded receipt: {control_id}")
    for control_id in sorted(set(recorded) - expected):
        problems.append(f"recorded control not in manifest: {control_id}")
    for control_id in sorted(expected & set(recorded)):
        if recorded[control_id].get("verdict") != "pass":
            problems.append(f"recorded verdict for {control_id}: {recorded[control_id].get('verdict')}")
    baselines = [j for j in receipt.get("jobs", []) if j.get("kind") == "baseline"]
    expected_baselines = {c['module'] for c in manifest['controls'] if 'module' in c}
    if {j.get('source') for j in baselines} != expected_baselines or len(baselines) != len(expected_baselines):
        problems.append('baseline coverage differs from the control manifest')
    failed_baselines = [j["id"] for j in baselines if j.get("verdict") != "pass"]
    if failed_baselines:
        problems.append(f"recorded baselines not passing: {failed_baselines}")
    for problem in problems:
        print("PROBLEM: " + problem)
    if problems:
        print(f"FAIL: recorded negative-control receipt does not match the manifest ({len(problems)} problem(s))")
        return 1
    print(f"PASS: recorded negative-control receipt covers all {len(expected)} controls of the manifest "
          f"({len(baselines)} baselines), toolchain {receipt.get('toolchain')!r}")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--manifest", type=Path, default=PROJECT / "negative" / "manifest.json")
    parser.add_argument("--scratch", type=Path, default=PROJECT / ".lake/negative/controls")
    parser.add_argument("--workers", type=int, default=4)
    parser.add_argument("--lean-threads", type=int, default=4)
    parser.add_argument("--output", type=Path,
                        default=PROJECT / "external" / "NEGATIVE_CONTROLS_RECEIPT.json")
    parser.add_argument("--timing-output", type=Path)
    parser.add_argument("--only", nargs="*", default=None,
                        help="run only these control ids (baselines of their modules are kept)")
    parser.add_argument("--check", action="store_true",
                        help="recompute the receipt and fail unless it equals --output and passes")
    parser.add_argument('--run-id', help='gate run that launched these controls')
    parser.add_argument("--receipt-only", action="store_true",
                        help="without Lean: verify that the recorded receipt belongs to the current "
                             "manifest and that every control passed")
    args = parser.parse_args()

    manifest = json.loads(args.manifest.read_text(encoding="utf-8"))
    if args.receipt_only:
        return receipt_only(manifest, args.manifest, args.output)
    binding = proof_inputs(PROJECT)
    jobs = prepare_jobs(manifest)
    if args.only is not None:
        keep = set(args.only)
        modules = {j.origin for j in jobs if j.kind == "control" and j.job_id in keep}
        jobs = [j for j in jobs
                if (j.kind == "control" and j.job_id in keep)
                or (j.kind == "baseline" and j.origin in modules)]
    args.scratch.mkdir(parents=True, exist_ok=True)
    env = toolchain_env()
    env["LEAN_NUM_THREADS"] = str(args.lean_threads)
    version = lean_version(env)

    started = dt.datetime.now().astimezone()
    with concurrent.futures.ThreadPoolExecutor(max_workers=args.workers) as pool:
        futures = [pool.submit(run_job, job, args.scratch, env) for job in jobs]
        for future in concurrent.futures.as_completed(futures):
            job = future.result()
            print(f"{job.kind:8} {job.job_id:40} exit={job.exit_code} "
                  f"{job.elapsed_s:6.1f}s", flush=True)
    finished = dt.datetime.now().astimezone()

    baseline_ok = {j.origin: (j.exit_code == 0 and ERROR_MARKER not in j.output)
                   for j in jobs if j.kind == "baseline"}
    records = []
    for job in sorted(jobs, key=lambda j: (j.kind != "baseline", j.job_id)):
        base_ok = baseline_ok.get(job.origin, True) if job.kind == "control" and "module" in job.control else True
        verdict = verdict_of(job, base_ok)
        record = {
            "id": job.job_id,
            "kind": job.kind,
            "source": job.origin,
            "expect": job.expect,
            "verdict": verdict,
            "exit_code": job.exit_code,
            "first_error": first_error_line(job, args.scratch) if not job.abort else job.abort,
        }
        if job.kind == "control":
            record["trust_boundary"] = job.control.get("trust_boundary")
            record["description"] = job.control.get("description", "")
        records.append(record)
    controls = [r for r in records if r["kind"] == "control"]
    summary = {
        "controls": len(controls),
        "expect_error": sum(1 for r in controls if r["expect"] == "error"),
        "expect_ok": sum(1 for r in controls if r["expect"] == "ok"),
        "pass": sum(1 for r in controls if r["verdict"] == "pass"),
        "fail": sum(1 for r in controls if r["verdict"] == "fail"),
        "invalid": sum(1 for r in controls if r["verdict"] == "invalid"),
        "abort": sum(1 for r in controls if r["verdict"] == "abort"),
        "baselines": len(records) - len(controls),
        "baselines_pass": sum(1 for r in records if r["kind"] == "baseline" and r["verdict"] == "pass"),
    }
    all_pass = (summary["pass"] == summary["controls"]
                and summary["baselines_pass"] == summary["baselines"]
                and (args.only is None) and proof_inputs(PROJECT) == binding)
    receipt = {
        "receipt_version": 2,
        "generator": "scripts/run_negative_controls.py",
        'source_binding': binding,
        'run_id': args.run_id,
        "manifest": str(args.manifest.relative_to(PROJECT)).replace("\\", "/"),
        "manifest_sha256": sha256_of(args.manifest),
        "toolchain": version,
        "summary": summary,
        "pass": all_pass,
        "jobs": records,
    }
    text = json.dumps(receipt, indent=2, ensure_ascii=False) + "\n"

    if args.timing_output:
        timing = {
            "started": started.isoformat(timespec="seconds"),
            "finished": finished.isoformat(timespec="seconds"),
            "workers": args.workers,
            "lean_threads": args.lean_threads,
            "jobs": [{"id": j.job_id, "elapsed_s": round(j.elapsed_s, 1)} for j in jobs],
        }
        args.timing_output.parent.mkdir(parents=True, exist_ok=True)
        args.timing_output.write_text(json.dumps(timing, indent=2) + "\n", encoding="utf-8")

    for record in controls:
        if record["verdict"] != "pass":
            print(f"{record['verdict'].upper()}: {record['id']} ({record['source']}): "
                  f"{record['first_error']}")
    status = (f"{summary['pass']}/{summary['controls']} controls pass "
              f"({summary['expect_error']} expect error, {summary['expect_ok']} expect ok), "
              f"{summary['baselines_pass']}/{summary['baselines']} baselines compiled")

    if args.check:
        recorded = args.output.read_text(encoding="utf-8") if args.output.exists() else ""
        old_receipt = json.loads(recorded) if recorded else {}
        if {k: v for k, v in old_receipt.items() if k != 'run_id'} != {
                k: v for k, v in receipt.items() if k != 'run_id'}:
            print(f"FAIL: negative-control receipt differs from {args.output}; {status}")
            return 1
        if not all_pass:
            print(f"FAIL: {status}")
            return 1
        print(f"PASS: negative controls are current: {status}")
        return 0

    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(text, encoding="utf-8", newline="\n")
    print(f"wrote {args.output}: {status}")
    return 0 if all_pass else 1


if __name__ == "__main__":
    sys.exit(main())
