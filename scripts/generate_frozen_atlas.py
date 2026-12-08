#!/usr/bin/env python3
"""Generate the Lean table which attaches the frozen coefficient slices to the exact spline."""
from __future__ import annotations

import argparse
from pathlib import Path

from generate_fixed_centered_replay import EXPECTED_COUNTS


ROOT = Path(__file__).resolve().parents[1]
GROUP = "BryantVerification.Generated.MPFIAtlasPayloadSlices"
TARGET = "BryantVerification.Generated.MPFIAtlasPayload"
KNOTS = "MPFIEvaluatorData.knots"
N, TIP, TAIL = (count - 1 for count in EXPECTED_COUNTS[:3])
GROUP_SIZE = 12


def vector(items: list[str], indent: str) -> str:
    lines = [", ".join(items[i:i + 8]) for i in range(0, len(items), 8)]
    return "⟨#[\n" + ",\n".join(indent + line for line in lines) + "], rfl⟩"


def group_text(group: int, indices: range) -> str:
    imports = ["import BryantVerification.MPFIFrozenAtlasWords",
               "import BryantVerification.Generated.MPFIEvaluatorData"]
    imports += [f"import BryantVerification.Generated.MPFIFixedAtlas.NSlice{n:03d}"
                for n in indices]
    ns = f"{GROUP}.Group{group:03d}"
    parts = ["\n".join(imports), f"namespace {ns}",
             "open BryantVerification.MPFIKernel.MPFIFixedCentered\nopen BryantVerification.Generated",
             "set_option maxRecDepth 100000\nset_option maxHeartbeats 0"]
    for n in indices:
        tip = vector([f"tip{x:03d}" for x in range(TIP)], "    ")
        tail = vector([f"tail{z:03d}" for z in range(TAIL)], "    ")
        parts.append(f"open MPFIFixedAtlas.NSlice{n:03d} in\n"
                     f"private def words{n:03d} : AtlasSliceBits :=\n"
                     f"  ⟨nKnotBits, {tip}, {tail}⟩")
        parts.append(f"def slice{n:03d} : CheckedSlice {KNOTS} :=\n"
                     f"  ⟨{n}, words{n:03d}, by rfl⟩")
    return "\n\n".join([*parts, "end " + ns]) + "\n"


def index_text(groups: int) -> str:
    imports = "\n".join(f"import {GROUP}.Group{g:03d}" for g in range(groups))
    rows = vector([f"Group{n // GROUP_SIZE:03d}.slice{n:03d}" for n in range(N)], "    ")
    return f"""{imports}

namespace {TARGET}
open BryantVerification.MPFIKernel.MPFIFixedCentered
open BryantVerification.Generated.MPFIAtlasPayloadSlices

set_option maxRecDepth 100000
set_option maxHeartbeats 0

def frozenAtlas : CheckedAtlas {KNOTS} where
  slices := {rows}
  aligned := by decide

/-- Exact rational knots and coefficients for every cell of the frozen, three-chart spline. -/
def frozenSplinePayload := frozenAtlas.payload

open BryantVerification.MPFIKernel.MPFIEvaluator

theorem frozen_coefficients_fixed (tail : Bool) (n : Fin nCellCount)
    (x : Fin (if tail then tailCellCount else tipCellCount)) (a : Fin 4) (k : Fin 6) :
    ∃ cell bits raw, frozenAtlas.cell? tail n.val x.val = some cell ∧
      cell.coefficientBits[a.val * 6 + k.val]? = some bits ∧ binary64Fixed? bits = some raw ∧
      (if tail then frozenSplinePayload.tailCoefficient else frozenSplinePayload.tipCoefficient)
        a.val n.val k.val x.val = (raw : ℚ) / 2 ^ precision := by
  cases tail <;> exact frozenAtlas.coefficient_fixed _ n x a k

end {TARGET}
"""


def render(root: Path) -> dict[Path, str]:
    directory = root / Path(*GROUP.split("."))
    groups = (N + GROUP_SIZE - 1) // GROUP_SIZE
    outputs = {directory / f"Group{group:03d}.lean":
               group_text(group, range(group * GROUP_SIZE, min((group + 1) * GROUP_SIZE, N)))
               for group in range(groups)}
    outputs[root / Path(*TARGET.split(".")).with_suffix(".lean")] = index_text(groups)
    return outputs


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=ROOT)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    outputs = render(args.root)
    for path, data in outputs.items():
        if args.check:
            if not path.is_file() or path.read_bytes() != data.encode():
                raise SystemExit(f"Frozen atlas table differs: {path}")
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(data, encoding="utf-8", newline="\n")
    expected = {p.name for p in outputs if p.name.startswith("Group")}
    actual = {p.name for p in (args.root / Path(*GROUP.split("."))).glob("*.lean")}
    if expected != actual:
        raise SystemExit(f"Unexpected frozen atlas blocks: {sorted(actual ^ expected)}")
    action = "Verified" if args.check else "Generated"
    print(f"{action} the coefficient table for {N} dimension cells, {TIP} tip and {TAIL} tail cells per slice.")


if __name__ == "__main__":
    main()
