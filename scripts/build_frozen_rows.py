#!/usr/bin/env python3
"""Replay all six exact spline bounds for a physical row, a complete chunk, or the whole atlas."""
from __future__ import annotations

import argparse
import os
from pathlib import Path
import subprocess

from generate_fixed_centered_replay import ROW_CHUNK_SIZE

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / ".lake/frozen-atlas-checks"
TOTAL = 103_016
SHARD = 16
CHUNKS = (TOTAL + ROW_CHUNK_SIZE - 1) // ROW_CHUNK_SIZE
LIB = "FrozenAtlasChecks"
CORE = "BryantVerification.MPFIFrozenRowsSound"
OPEN = """open BryantVerification BryantVerification.Generated BryantVerification.MPFIKernel
open BryantVerification.MPFIKernel.ConcreteCenteredBoundaryCompatibility
set_option maxHeartbeats 0
set_option maxRecDepth 1000000"""
TABLES = (("MPFIRowChunks", "rows"), ("MPFISelectorGeometryChunks", "geometries"),
          ("MPFICenteredBoundaryCompatibilityChunks", "attachments"))


def write_module(module: str, imports: list[str], body: str) -> str:
    file = OUT / Path(*module.split(".")).with_suffix(".lean")
    content = ("\n".join(f"import {name}" for name in imports) + f"\n\nnamespace {module}\n{OPEN}\n\n"
               + body + f"\n\nend {module}\n").encode()
    if not file.is_file() or file.read_bytes() != content:
        file.parent.mkdir(parents=True, exist_ok=True)
        file.write_bytes(content)
    return module


def tables(chunk: int, start: int | None = None, count: int | None = None) -> str:
    values = [f"{ns}.Chunk{chunk:03d}.{field}" for ns, field in TABLES]
    if start is not None:
        values = [f"(({value}.drop {start}).take {count})" for value in values]
    return "\n    ".join(values)


def block(chunk: int, start: int, count: int, name: str) -> str:
    values = tables(chunk, start, count)
    return write_module(name, [CORE], f"""theorem checked : AlignedBoundaryRows ExactRowChecks
    {values} :=
  exactRowsFitB_sound (by decide +kernel)""")


def combined(modules: list[str]) -> str:
    result = f"{modules[0]}.checked"
    for module in modules[1:]:
        result = f"({result}).append {module}.checked"
    return result


def chunk_modules(chunk: int) -> tuple[list[str], str]:
    name = f"{LIB}.Chunk{chunk:03d}"
    size = min(ROW_CHUNK_SIZE, TOTAL - chunk * ROW_CHUNK_SIZE)
    parts = [block(chunk, offset, min(SHARD, size - offset), f"{name}.Part{offset // SHARD:03d}")
             for offset in range(0, size, SHARD)]
    header = write_module(name, parts, f"""theorem checked : AlignedBoundaryRows ExactRowChecks
    {tables(chunk)} :=
  {combined(parts)}""")
    return parts, header


def all_modules(chunks: list[str]) -> str:
    return write_module(f"{LIB}.All", chunks, f"""theorem checked : AlignedBoundaryRows ExactRowChecks
    certificate.geometry.rows certificate.geometry.geometries certificate.attachments :=
  {combined(chunks)}

theorem rows_sound : RowsSound {{box | box ∈ ConcreteRows.boxes}}
    (MPFIEvaluator.exactFrozenAtlas MPFIAtlasPayload.frozenSplinePayload ConcreteSelector.cuts.select) :=
  rowsSound_of_exact_checks checked

#print axioms rows_sound""")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    scope = parser.add_mutually_exclusive_group(required=True)
    scope.add_argument("--row", type=int, help="zero-based source-row index, including all its boundary cases")
    scope.add_argument("--chunk", type=int, help=f"source chunk, 0 to {CHUNKS - 1}")
    scope.add_argument("--all", action="store_true", help="assemble the unconditional theorem for all source rows")
    parser.add_argument("--runtime", type=Path, help="the root of the pinned Lean toolchain")
    parser.add_argument("--jobs", type=int, default=4, help="maximum number of new proof blocks in one batch")
    parser.add_argument("--prepare-only", action="store_true", help="generate the Lean sources without compiling them")
    args = parser.parse_args()
    if args.jobs < 1:
        parser.error("--jobs must be positive")
    if args.row is not None and not 0 <= args.row < TOTAL:
        parser.error("row index outside the frozen CSV")
    if args.chunk is not None and not 0 <= args.chunk < CHUNKS:
        parser.error("chunk index outside the frozen CSV")

    env = dict(os.environ)
    env.pop("LEAN_PATH", None)
    env.pop("LEAN_SYSROOT", None)
    env.setdefault("LEAN_NUM_THREADS", "2")
    if args.runtime:
        binary = args.runtime.resolve() / "bin"
        lake = [str(binary / ("lake.exe" if os.name == "nt" else "lake"))]
        env["PATH"] = str(binary) + os.pathsep + env.get("PATH", "")
    else:
        lake = ["elan", "run", (ROOT / "lean-toolchain").read_text().strip(), "lake"]
    if env.get("BRYANT_OFFLINE_PACKAGES"):
        lake.append("--packages=" + env["BRYANT_OFFLINE_PACKAGES"])

    def build(modules: list[str]):
        if not args.prepare_only:
            for first in range(0, len(modules), args.jobs):
                targets = ["+" + name + ":olean" for name in modules[first:first + args.jobs]]
                subprocess.run(lake + ["build", *targets], cwd=ROOT, env=env, check=True)

    if not args.prepare_only:
        version = subprocess.check_output(lake + ["env", "lean", "--version"], cwd=ROOT, env=env, text=True)
        if "version 4.34.0-rc1," not in version:
            raise RuntimeError(version)
        build([CORE])
    if args.row is not None:
        chunk, offset = divmod(args.row, ROW_CHUNK_SIZE)
        target = block(chunk, offset, 1, f"{LIB}.Row{args.row:06d}")
        build([target])
    else:
        targets = []
        for chunk in range(CHUNKS) if args.all else [args.chunk]:
            parts, target = chunk_modules(chunk)
            build(parts)
            build([target])
            targets.append(target)
        if args.all:
            target = all_modules(targets)
            build([target])
    print(f"{'Prepared' if args.prepare_only else 'Kernel-checked'} {target}", flush=True)


if __name__ == "__main__":
    main()
