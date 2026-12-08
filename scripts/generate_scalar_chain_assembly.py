#!/usr/bin/env python3
"""Generate the per-dimension instantiation layer of `scalarTipChain`.

For each dimension this generator emits, into
`Generated/ScalarChainAssemblyChunks/N{d}/`:

* `Base.lean` — the chain index function `cellF` (clamped total lookup over
  the kernel-checked recurrence path), the length and strict-entry mass
  facts, and small index bridges;
* `Jump{k:03d}.lean` — wrapped hjump obligations `jw{i:03d}` for the
  interior knots with left cell in chunk `k`, each obtained from the mass
  hjump theorem through the assembler `atlasH`-projection lemmas and
  `norm_num` field bindings on the local recurrence chunk;
* `Main.lean` — the data index function `dataF` (one match arm per away-tip
  cell, referencing the mass witness family), the wrapped tip-knot theorem,
  the total `jumpF`, and the final theorem `atlasShadowing`: the exact
  normalized-tip solution of `exists_normalizedTip_scalar_solution` is
  shadowed by the frozen atlas on every certified cell of the chain.

All facts referenced here are kernel-checked elsewhere; this layer contains
only index bookkeeping, `rfl` reductions, and `norm_num` literal bindings.
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

from preflight_scalar_1d_certificates import (  # noqa: E402
    Payload, DEFAULT_ATLAS, DEFAULT_SOURCE)
from generate_dyadic_tube_certificates import payload_name  # noqa: E402
from estimate_fixed_dimension_tube_scope import (  # noqa: E402
    DIMENSIONS, load_paths)

CHUNK_SIZE = 16
DEFAULT_OUTPUT = ROOT / "BryantVerification" / "Generated" / \
    "ScalarChainAssemblyChunks"

W = "BryantVerification.Generated.DyadicTubeWitnessChunks"
J = "BryantVerification.Generated.DyadicJumpWitnessChunks"
R = "BryantVerification.Generated.InvariantTubeRecurrenceChunks"
TIP = "BryantVerification.Generated.DyadicTipWitness"
A = "BryantVerification.Generated.ScalarChainAssemblyChunks"


def piece_parts(row):
    raw = row["raw"]
    return (row["chart"], int(raw["n_index"]), int(raw["coord_index"]),
            int(raw["coord_index_2"]))


def data_name(dimension: int, index: int) -> str:
    chunk = index // CHUNK_SIZE
    offset = index % CHUNK_SIZE
    return f"{W}.N{dimension}.Chunk{chunk:03d}.c{offset:02d}_data"


def obs_term(dimension: int, index: int, row) -> str:
    chart, n_cell, c_cell, c_cell2 = piece_parts(row)
    chunk = index // CHUNK_SIZE
    name = f"{W}.N{dimension}.Chunk{chunk:03d}." \
        f"{payload_name(chart, n_cell, c_cell, c_cell2)}"
    if chart == 0:
        return f"dTipObservables {name} {n_cell} {c_cell}"
    if chart == 1:
        return f"dBlendObservables {name} {n_cell} {c_cell} {c_cell2}"
    return f"dTailObservables {name} {n_cell} {c_cell}"


def atlasH_have(hname: str, dimension: int, index: int, row) -> str:
    chart = row["chart"]
    data = data_name(dimension, index)
    obs = obs_term(dimension, index, row)
    if chart == 2:
        rhs = f"fun t => ({obs}).h.eval ((({dimension} : ℚ)) : ℝ) t⁻¹"
        lemma = "scalarAtlasCellData_of_tail_atlasH"
    else:
        rhs = f"fun t => ({obs}).h.eval ((({dimension} : ℚ)) : ℝ) t"
        lemma = "scalarAtlasCellData_of_direct_atlasH"
    unders = " ".join(["_"] * 19)
    return f"""  have {hname} : ({data}).atlasH = {rhs} := by
    show ({data}).atlasH = _
    unfold {data}
    exact {lemma} {unders}"""


def field_have(hname: str, dimension: int, index: int, field: str,
               value) -> str:
    chunk = index // CHUNK_SIZE
    offset = index % CHUNK_SIZE
    rc = f"{R}.N{dimension}.Chunk{chunk:03d}"
    return f"""  have {hname} : (cellF {index}).{field} =
      ({value.numerator} / {value.denominator} : ℚ) := by
    rw [show cellF {index} = {rc}.cells[{offset}] from rfl]
    norm_num [{rc}.cells]"""


def render_jump_wrapper(dimension: int, left_index: int, rows,
                        budgets) -> str:
    left, right = rows[left_index], rows[left_index + 1]
    knot = right["x_lo"]
    budget = budgets[left_index + 1]
    jump_chunk = left_index // CHUNK_SIZE
    jname = f"{J}.N{dimension}.Chunk{jump_chunk:03d}.jump{left_index:03d}"
    haves = [
        atlasH_have("hA1", dimension, left_index, left),
        atlasH_have("hA2", dimension, left_index + 1, right),
        field_have("hk1", dimension, left_index, "xiUpper", knot),
        field_have("hk2", dimension, left_index + 1, "xiLower", knot),
        field_have("hJ", dimension, left_index + 1, "enteringJump", budget),
    ]
    body = "\n".join(haves)
    inv_transfers = []
    if left["chart"] == 2 or right["chart"] == 2:
        inv = 1 / knot
        inv_transfers.append(
            f"  rw [show (((({inv.numerator} / {inv.denominator} : ℚ)) : ℝ))"
            f" = (((({knot.numerator} / {knot.denominator} : ℚ)) : ℝ))⁻¹"
            f" from by push_cast; norm_num] at hj")
    transfer = "\n".join(inv_transfers)
    return f"""
set_option maxRecDepth 1000000 in
theorem jw{left_index:03d} :
    |({data_name(dimension, left_index)}).atlasH
        (((cellF {left_index}).xiUpper : ℚ) : ℝ) -
      ({data_name(dimension, left_index + 1)}).atlasH
        (((cellF {left_index + 1}).xiLower : ℚ) : ℝ)| ≤
      (((cellF {left_index + 1}).enteringJump : ℚ) : ℝ) := by
  have hj := {jname}
{transfer}
{body}
  rw [hA1, hA2, hk1, hk2, hJ]
  exact hj
"""


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output-dir", type=Path, default=DEFAULT_OUTPUT)
    parser.add_argument("--dimensions", type=int, nargs="*",
                        default=list(DIMENSIONS))
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()

    import json
    from fractions import Fraction
    audit = json.loads(
        (ROOT / "external" / "INVARIANT_SHADOWING_TUBE_AUDIT.json")
        .read_text(encoding="utf-8"))
    paths = load_paths(DEFAULT_SOURCE)
    written = checked = 0
    module_names: list[str] = []

    def emit(path: Path, content: str, module: str):
        nonlocal written, checked
        module_names.append(module)
        if args.check:
            if not path.is_file() or \
                    path.read_text(encoding="utf-8") != content:
                raise SystemExit(f"stale generated module: {path}")
            checked += 1
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(content, encoding="utf-8", newline="\n")
            written += 1

    for dimension in args.dimensions:
        rows = paths[dimension]
        records = next(item for item in audit["dimensions"]
                       if item["n"] == dimension)["records"]
        budgets = [Fraction(rec["entering_jump"]) for rec in records]
        total = len(rows)
        last = total - 1
        away = total - 1
        ns = f"{A}.N{dimension}"
        outdir = args.output_dir / f"N{dimension}"

        # ---- Base ----
        rec_chunk_count = (total + CHUNK_SIZE - 1) // CHUNK_SIZE
        strict_parts = []
        for k in range(rec_chunk_count):
            size = min(CHUNK_SIZE, total - k * CHUNK_SIZE)
            rc = f"InvariantTubeRecurrenceChunks.N{dimension}.Chunk{k:03d}"
            strict_parts.append(f"""theorem entryStrict{k:03d} :
    ({rc}.cells).all ChainIndex.entryStrictB = true := by
  norm_num [{rc}.cells, ChainIndex.entryStrictB]

theorem heightMargin{k:03d} :
    ({rc}.cells).all (ChainIndex.heightMarginB (1 / 500)) = true := by
  norm_num [{rc}.cells, ChainIndex.heightMarginB]

theorem slopeMargin{k:03d} :
    ({rc}.cells).all (ChainIndex.slopeMarginB (1 / 1000000)) = true := by
  norm_num [{rc}.cells, ChainIndex.slopeMarginB]

theorem length{k:03d} : ({rc}.cells).length = {size} := rfl
""")
        strict_names = ", ".join(
            f"entryStrict{k:03d}" for k in range(rec_chunk_count))
        height_names = ", ".join(
            f"heightMargin{k:03d}" for k in range(rec_chunk_count))
        slope_names = ", ".join(
            f"slopeMargin{k:03d}" for k in range(rec_chunk_count))
        length_names = ", ".join(
            f"length{k:03d}" for k in range(rec_chunk_count))
        base = f"""import BryantVerification.ScalarChainAssembly
import BryantVerification.Generated.InvariantTubeRecurrence

/-! Chain index base for dimension {dimension}.
Generated by `scripts/generate_scalar_chain_assembly.py`. -/

namespace {ns}

open BryantVerification
open BryantVerification.ChainIndex
open BryantVerification.Generated

/-- Clamped total cell lookup along the kernel-checked path. -/
noncomputable def cellF (i : ℕ) : InvariantTubeRecurrenceCellQ :=
  cellAt InvariantTubeRecurrence.cellsN{dimension}
    InvariantTubeRecurrenceChunks.N{dimension}.Chunk000.cells[1]
    (min i {last})

theorem cellF_small {{i : ℕ}} (h : i ≤ {last}) :
    cellF i = cellAt InvariantTubeRecurrence.cellsN{dimension}
      InvariantTubeRecurrenceChunks.N{dimension}.Chunk000.cells[1] i := by
  unfold cellF
  rw [Nat.min_eq_left h]

{chr(10).join(strict_parts)}
theorem chainLength : InvariantTubeRecurrence.cellsN{dimension}.length =
    {total} := by
  show (_ : List _).length = _
  simp only [List.length_append, {length_names}]

theorem entryStrictAll : InvariantTubeRecurrence.cellsN{dimension}.all
    ChainIndex.entryStrictB = true := by
  show (_ : List _).all _ = true
  simp only [List.all_append, {strict_names}, Bool.and_self]

theorem heightMarginAll : InvariantTubeRecurrence.cellsN{dimension}.all
    (ChainIndex.heightMarginB (1 / 500)) = true := by
  show (_ : List _).all _ = true
  simp only [List.all_append, {height_names}, Bool.and_self]

theorem slopeMarginAll : InvariantTubeRecurrence.cellsN{dimension}.all
    (ChainIndex.slopeMarginB (1 / 1000000)) = true := by
  show (_ : List _).all _ = true
  simp only [List.all_append, {slope_names}, Bool.and_self]

/-! ### Chain facts shared by the shadowing and uniqueness arguments -/

theorem chainNe : InvariantTubeRecurrence.cellsN{dimension} ≠ [] := by
  intro hnil
  have h := chainLength
  rw [hnil] at h
  simp at h

theorem chainLt : ∀ i, i ≤ {last} →
    i < InvariantTubeRecurrence.cellsN{dimension}.length := by
  intro i hi
  rw [chainLength]
  omega

theorem chainCellF : ∀ i, i ≤ {last} → cellF i =
    cellAt InvariantTubeRecurrence.cellsN{dimension}
      InvariantTubeRecurrenceChunks.N{dimension}.Chunk000.cells[1] i :=
  fun i hi => cellF_small hi

theorem chainHead :
    (cellF 0).xiLower = 0 ∧ (cellF 0).radiusAtEntry = 0 := by
  rw [chainCellF 0 (by omega)]
  exact head_facts InvariantTubeRecurrence.cellsN{dimension}_pathValid chainNe

theorem chainXiZero : (((cellF 0).xiLower : ℚ) : ℝ) = 0 := by
  rw [chainHead.1]
  norm_num

theorem chainBounds : ∀ i, i ≤ {last} →
    (0 : ℝ) ≤ (((cellF i).xiLower : ℚ) : ℝ) ∧
      (((cellF i).xiUpper : ℚ) : ℝ) ≤ 400 := by
  intro i hi
  rw [chainCellF i hi]
  constructor
  · exact_mod_cast xiLower_nonneg_at
      InvariantTubeRecurrence.cellsN{dimension}_pathValid (chainLt i hi)
  · exact_mod_cast xiUpper_le_400
      InvariantTubeRecurrence.cellsN{dimension}_pathValid (chainLt i hi)

theorem chainXiPosQ : ∀ i, i + 1 ≤ {last} →
    0 < (cellF (i + 1)).xiLower := by
  intro i hi
  rw [chainCellF (i + 1) (by omega)]
  exact xiLower_pos_at InvariantTubeRecurrence.cellsN{dimension}_pathValid
    (chainLt (i + 1) (by omega))

theorem chainXiPos : ∀ i, i + 1 ≤ {last} →
    (0 : ℝ) < (((cellF (i + 1)).xiLower : ℚ) : ℝ) :=
  fun i hi => by exact_mod_cast chainXiPosQ i hi

theorem chainValid : ∀ i, i ≤ {last} →
    (cellF i).Valid ({dimension} : ℚ) := by
  intro i hi
  rw [chainCellF i hi]
  exact valid_at InvariantTubeRecurrence.cellsN{dimension}_pathValid
    (chainLt i hi)

theorem chainEntryStrict : ∀ i, i ≤ {last} →
    (cellF i).radiusAtEntry < (cellF i).bootstrapRadius := by
  intro i hi
  rw [chainCellF i hi]
  exact entryStrict_at entryStrictAll (chainLt i hi)

theorem chainAdjacent : ∀ i, i + 1 ≤ {last} →
    InvariantTubeRecurrenceCellQ.Adjacent (cellF i) (cellF (i + 1)) := by
  intro i hi
  rw [chainCellF i (by omega), chainCellF (i + 1) (by omega)]
  exact adjacent_at InvariantTubeRecurrence.cellsN{dimension}_pathValid
    (by rw [chainLength]; omega)

end {ns}
"""
        emit(outdir / "Base.lean", base, f"{ns}.Base")

        # ---- Jump wrapper chunks ----
        chunk_count = (total + CHUNK_SIZE - 1) // CHUNK_SIZE
        for chunk_index in range(chunk_count):
            bodies = []
            imports = {f"import {A}.N{dimension}.Base"}
            for left_index in range(chunk_index * CHUNK_SIZE,
                                    min((chunk_index + 1) * CHUNK_SIZE,
                                        total - 1)):
                if rows[left_index]["x_lo"] == 0:
                    bodies.append(
                        f"\n/- knot {left_index}|{left_index + 1}: handled "
                        "by the tip witness -/\n")
                    continue
                bodies.append(render_jump_wrapper(
                    dimension, left_index, rows, budgets))
                for idx in (left_index, left_index + 1):
                    wchunk = idx // CHUNK_SIZE
                    imports.add(
                        f"import {W}.N{dimension}.Chunk{wchunk:03d}")
                    imports.add(
                        f"import {R}.N{dimension}.Chunk{wchunk:03d}")
                imports.add(
                    f"import {J}.N{dimension}."
                    f"Chunk{left_index // CHUNK_SIZE:03d}")
            module = f"""{chr(10).join(sorted(imports))}

/-! Wrapped hjump obligations: dimension {dimension},
chunk {chunk_index:03d}.
Generated by `scripts/generate_scalar_chain_assembly.py`. -/

namespace {ns}

open BryantVerification
open BryantVerification.ChainIndex
open BryantVerification.MPFIKernel.DyadicCentered
open BryantVerification.MPFIKernel.DyadicCentered.DExpr
open BryantVerification.Generated

{chr(10).join(bodies)}

end {ns}
"""
            emit(outdir / f"Jump{chunk_index:03d}.lean", module,
                 f"{ns}.Jump{chunk_index:03d}")

        # ---- Main ----
        data_arms = []
        for i in range(away):
            data_arms.append(
                f"  | {i} => {data_name(dimension, i + 1)}")
        data_arms.append(
            f"  | _ + {away} => {data_name(dimension, last)}")
        jump_arms = []
        for i in range(away - 1):
            jump_arms.append(f"  | {i}, _ => jw{i + 1:03d}")
        jump_arms.append(
            f"  | i + {away - 1}, hi => absurd hi (by omega)")

        tip_row = rows[0]
        tip_obs = f"dTipObservables {TIP}." \
            f"{payload_name(0, int(tip_row['raw']['n_index']), int(tip_row['raw']['coord_index']), -1)}" \
            f" {int(tip_row['raw']['n_index'])} {int(tip_row['raw']['coord_index'])}"
        knot0 = rows[1]["x_lo"]
        budget0 = budgets[1]
        jump_imports = "\n".join(
            f"import {A}.N{dimension}.Jump{k:03d}"
            for k in range(chunk_count))
        witness_imports = "\n".join(
            f"import {W}.N{dimension}.Chunk{k:03d}"
            for k in range(chunk_count))
        main = f"""{jump_imports}
{witness_imports}
import BryantVerification.Generated.InvariantTube
import BryantVerification.Generated.InvariantTubeAttachment
import BryantVerification.Generated.DyadicTipWitness

/-! Full chain instantiation for dimension {dimension}.
Generated by `scripts/generate_scalar_chain_assembly.py`. -/

namespace {ns}

open BryantVerification
open BryantVerification.ChainIndex
open BryantVerification.MPFIKernel.DyadicCentered
open BryantVerification.MPFIKernel.DyadicCentered.DExpr
open BryantVerification.Generated
open Set

set_option maxRecDepth 10000000 in
/-- The away-tip witness family as a chain index function. -/
noncomputable def dataF : (i : ℕ) →
    ScalarAtlasCellData ((({dimension} : ℚ)) : ℝ) (cellF (i + 1))
{chr(10).join(data_arms)}

/-- The starting-cell witness at the chain index type. -/
noncomputable def tipDataF :
    TipScalarAtlasCellData ((({dimension} : ℚ)) : ℝ) (cellF 0) :=
  {TIP}.n{dimension}_tip_data

set_option maxRecDepth 1000000 in
theorem tipJumpW :
    |tipDataF.atlasH (((cellF 0).xiUpper : ℚ) : ℝ) -
      ({data_name(dimension, 1)}).atlasH
        (((cellF 1).xiLower : ℚ) : ℝ)| ≤
      (((cellF 1).enteringJump : ℚ) : ℝ) := by
  have hA0 : tipDataF.atlasH = fun t =>
      ({tip_obs}).h.eval ((({dimension} : ℚ)) : ℝ) t := by
    show ({TIP}.n{dimension}_tip_data).atlasH = _
    unfold {TIP}.n{dimension}_tip_data
    exact tipScalarAtlasCellData_of_direct_atlasH {" ".join(["_"] * 20)}
{atlasH_have("hA1", dimension, 1, rows[1])}
{field_have("hk0", dimension, 0, "xiUpper", knot0)}
{field_have("hk1", dimension, 1, "xiLower", knot0)}
{field_have("hJ0", dimension, 1, "enteringJump", budget0)}
  rw [hA0, hA1, hk0, hk1, hJ0]
  exact {TIP}.n{dimension}_jump000

set_option maxRecDepth 10000000 in
theorem jumpF : ∀ i, i + 2 ≤ {away} →
    |(dataF i).atlasH (((cellF (i + 1)).xiUpper : ℚ) : ℝ) -
        (dataF (i + 1)).atlasH (((cellF (i + 2)).xiLower : ℚ) : ℝ)| ≤
      (((cellF (i + 2)).enteringJump : ℚ) : ℝ)
{chr(10).join(jump_arms)}

theorem chainTipContraction :
    ∀ t ∈ Ioo (((cellF 0).xiLower : ℚ) : ℝ) (((cellF 0).xiUpper : ℚ) : ℝ),
      ∀ y₁ ∈ Icc (((cellF 0).expandedHLower : ℚ) : ℝ)
          (((cellF 0).expandedHUpper : ℚ) : ℝ),
        ∀ y₂ ∈ Icc (((cellF 0).expandedHLower : ℚ) : ℝ)
            (((cellF 0).expandedHUpper : ℚ) : ℝ),
          (y₁ - y₂) *
              (unitFirstIntegralSlope ((({dimension} : ℚ)) : ℝ) t y₁ -
                unitFirstIntegralSlope ((({dimension} : ℚ)) : ℝ) t y₂) ≤
            -(((cellF 0).contraction : ℚ) : ℝ) * (y₁ - y₂) ^ 2 := by
  rw [chainCellF 0 (by omega)]
  exact endpoint_contraction_tip
    InvariantTubeAttachment.cellsN{dimension}_endpointAligned
    InvariantTube.cellsN{dimension}_all_validB chainNe
    (by rw [← chainCellF 0 (by omega)]; exact chainHead.1)

theorem chainContraction : ∀ i, i + 1 ≤ {away} →
    ∀ t ∈ Icc (((cellF (i + 1)).xiLower : ℚ) : ℝ)
        (((cellF (i + 1)).xiUpper : ℚ) : ℝ),
      ∀ y₁ ∈ Icc (((cellF (i + 1)).expandedHLower : ℚ) : ℝ)
          (((cellF (i + 1)).expandedHUpper : ℚ) : ℝ),
        ∀ y₂ ∈ Icc (((cellF (i + 1)).expandedHLower : ℚ) : ℝ)
            (((cellF (i + 1)).expandedHUpper : ℚ) : ℝ),
          (y₁ - y₂) *
              (unitFirstIntegralSlope ((({dimension} : ℚ)) : ℝ) t y₁ -
                unitFirstIntegralSlope ((({dimension} : ℚ)) : ℝ) t y₂) ≤
            -(((cellF (i + 1)).contraction : ℚ) : ℝ) * (y₁ - y₂) ^ 2 := by
  intro i hi
  rw [chainCellF (i + 1) (by omega)]
  exact endpoint_contraction_at
    InvariantTubeAttachment.cellsN{dimension}_endpointAligned
    InvariantTube.cellsN{dimension}_all_validB
    (chainLt (i + 1) (by omega))
    (by rw [← chainCellF (i + 1) (by omega)]; exact chainXiPosQ i hi)

set_option maxRecDepth 10000000 in
set_option maxHeartbeats 4000000 in
/-- **Every exact physical solution from the tip is enclosed by the tube.**

The hypotheses mention neither the atlas nor the certificates: they are just
physicality on the unit first-integral level and the exact tip height.  That
is what later makes the enclosed solution unique. -/
theorem chainFor (u v : ℝ → ℝ)
    (hcont : ContinuousOn u (Icc (0 : ℝ) 400))
    (hderiv : ∀ ξ ∈ Ioo (0 : ℝ) 400, HasDerivWithinAt u (v ξ) (Ici ξ) ξ)
    (hphys : ∀ ξ ∈ Ioo (0 : ℝ) 400, 0 < u ξ ∧ v ξ ≤ 0 ∧
      bryantFirstIntegral ((({dimension} : ℚ)) : ℝ) ξ (u ξ) (v ξ) = 1)
    (hstart : u 0 = 1) :
    (∀ t ∈ Icc (((cellF 0).xiLower : ℚ) : ℝ)
        (((cellF 0).xiUpper : ℚ) : ℝ),
      |u t - tipDataF.atlasH t| ≤ (((cellF 0).cellRadius : ℚ) : ℝ)) ∧
      ∀ i, i + 1 ≤ {away} →
        ∀ t ∈ Icc (((cellF (i + 1)).xiLower : ℚ) : ℝ)
            (((cellF (i + 1)).xiUpper : ℚ) : ℝ),
          |u t - (dataF i).atlasH t| ≤
            (((cellF (i + 1)).cellRadius : ℚ) : ℝ) := by
  have hsub : ∀ i, i ≤ {away} →
      Icc (((cellF i).xiLower : ℚ) : ℝ) (((cellF i).xiUpper : ℚ) : ℝ) ⊆
        Icc (0 : ℝ) 400 := by
    intro i hi t ht
    obtain ⟨hlo, hhi⟩ := chainBounds i hi
    exact ⟨le_trans hlo ht.1, le_trans ht.2 hhi⟩
  exact scalarTipChain (n := ({dimension} : ℚ))
    (N := {away}) cellF tipDataF dataF
    chainValid chainEntryStrict chainHead.1 chainHead.2 chainXiPosQ
    chainTipContraction chainContraction chainAdjacent
    tipJumpW (fun i hi => jumpF i hi)
    (fun i hi => (hcont.mono (hsub i hi)))
    (fun t ht => hderiv t ⟨by
        rw [chainXiZero] at ht
        exact ht.1,
      lt_of_lt_of_le ht.2 (chainBounds 0 (by omega)).2⟩)
    (fun i hi t ht => hderiv t
      ⟨lt_of_lt_of_le (chainXiPos i hi) ht.1,
        lt_of_lt_of_le ht.2 (chainBounds (i + 1) hi).2⟩)
    (fun t ht => hphys t ⟨by
        rw [chainXiZero] at ht
        exact ht.1,
      lt_of_lt_of_le ht.2 (chainBounds 0 (by omega)).2⟩)
    (fun i hi t ht => hphys t
      ⟨lt_of_lt_of_le (chainXiPos i hi) ht.1,
        lt_of_lt_of_le ht.2 (chainBounds (i + 1) hi).2⟩)
    (by rw [chainXiZero]; exact hstart)

set_option maxRecDepth 10000000 in
set_option maxHeartbeats 4000000 in
/-- **The exact soliton of dimension {dimension}, quantitatively.**

An exact physical solution starting at the exact tip height `1` is shadowed
by the frozen atlas within every certified `cellRadius`, and consequently
its height stays above the printed `hMargin` on the whole chain while its
slope stays below `-pMargin` on every away-tip cell.  The margins are exact
rationals of the recurrence certificates, so this is a quantitative
statement about the soliton rather than about the table. -/
theorem atlasShadowing :
    ∃ h p : ℝ → ℝ,
      h 0 = 1 ∧
      p 0 = normalizedTipSlope ((({dimension} : ℚ)) : ℝ) ∧
      HasDerivAt h (normalizedTipSlope ((({dimension} : ℚ)) : ℝ)) 0 ∧
      (∃ δ > 0, ∀ ξ ∈ Icc (0 : ℝ) δ,
        h ξ = tipAnalyticSolution ((({dimension} : ℚ)) : ℝ)
          (normalizedTipSlope ((({dimension} : ℚ)) : ℝ)) ξ) ∧
      ContinuousOn h (Ici (0 : ℝ)) ∧
      (∀ ξ, 0 < ξ → HasDerivAt h (p ξ) ξ) ∧
      (∀ ξ, 0 < ξ → ∃ q : ℝ, HasDerivAt p q ξ ∧
        familyResidual ((({dimension} : ℚ)) : ℝ) ξ (h ξ) (p ξ) q = 0) ∧
      (∀ ξ, 0 < ξ → 0 < h ξ ∧ p ξ ≤ 0 ∧
        bryantFirstIntegral ((({dimension} : ℚ)) : ℝ) ξ (h ξ) (p ξ) = 1) ∧
      Filter.Tendsto h Filter.atTop (nhds 0) ∧
      Filter.Tendsto (fun ξ => ξ * p ξ) Filter.atTop (nhds 0) ∧
      Filter.Tendsto (fun ξ => ξ * h ξ) Filter.atTop (nhds 1) ∧
      (∀ u v : ℝ → ℝ, ContinuousOn u (Icc (0 : ℝ) 400) →
        (∀ ξ ∈ Ioo (0 : ℝ) 400, HasDerivWithinAt u (v ξ) (Ici ξ) ξ) →
        (∀ ξ ∈ Ioo (0 : ℝ) 400, 0 < u ξ ∧ v ξ ≤ 0 ∧
          bryantFirstIntegral ((({dimension} : ℚ)) : ℝ) ξ (u ξ) (v ξ) = 1) →
        u 0 = 1 →
        ∀ i, i ≤ {away} →
          ∀ t ∈ Icc (((cellF i).xiLower : ℚ) : ℝ)
              (((cellF i).xiUpper : ℚ) : ℝ), u t = h t) ∧
      (∀ t ∈ Icc (((cellF 0).xiLower : ℚ) : ℝ)
          (((cellF 0).xiUpper : ℚ) : ℝ),
        |h t - tipDataF.atlasH t| ≤ (((cellF 0).cellRadius : ℚ) : ℝ) ∧
          (((cellF 0).hMargin : ℚ) : ℝ) ≤ h t) ∧
      ∀ i, i + 1 ≤ {away} →
        (∀ t ∈ Icc (((cellF (i + 1)).xiLower : ℚ) : ℝ)
            (((cellF (i + 1)).xiUpper : ℚ) : ℝ),
          |h t - (dataF i).atlasH t| ≤
              (((cellF (i + 1)).cellRadius : ℚ) : ℝ) ∧
            (((cellF (i + 1)).hMargin : ℚ) : ℝ) ≤ h t) ∧
        ∀ t ∈ Ico (((cellF (i + 1)).xiLower : ℚ) : ℝ)
            (((cellF (i + 1)).xiUpper : ℚ) : ℝ),
          p t ≤ -(((cellF (i + 1)).pMargin : ℚ) : ℝ) := by
  have hn3 : (3 : ℝ) ≤ ((({dimension} : ℚ)) : ℝ) := by norm_num
  have hn6 : ((({dimension} : ℚ)) : ℝ) ≤ 6 := by norm_num
  obtain ⟨h, p, hstart, hpstart, hderiv0, hgerm, hcontRay, hderivRay,
      hpEq, hphysRay, htail0, htail1, htail2⟩ :=
    exists_normalizedTip_scalar_solution hn3 hn6
  have hcont : ContinuousOn h (Icc (0 : ℝ) 400) :=
    hcontRay.mono Icc_subset_Ici_self
  have hderiv : ∀ ξ ∈ Ioo (0 : ℝ) 400,
      HasDerivWithinAt h (p ξ) (Ici ξ) ξ :=
    fun ξ hξ => (hderivRay ξ hξ.1).hasDerivWithinAt
  have hphys : ∀ ξ ∈ Ioo (0 : ℝ) 400, 0 < h ξ ∧ p ξ ≤ 0 ∧
      bryantFirstIntegral ((({dimension} : ℚ)) : ℝ) ξ (h ξ) (p ξ) = 1 :=
    fun ξ hξ => hphysRay ξ hξ.1
  have hpath := InvariantTubeRecurrence.cellsN{dimension}_pathValid
  have hchain := chainFor h p hcont hderiv hphys hstart
  have hawayPhys : ∀ i, i + 1 ≤ {away} →
      ∀ t ∈ Ico (((cellF (i + 1)).xiLower : ℚ) : ℝ)
          (((cellF (i + 1)).xiUpper : ℚ) : ℝ),
        0 < h t ∧ p t ≤ 0 ∧
          bryantFirstIntegral ((({dimension} : ℚ)) : ℝ) t (h t) (p t) = 1 :=
    fun i hi t ht => hphys t
      ⟨lt_of_lt_of_le (chainXiPos i hi) ht.1,
        lt_of_lt_of_le ht.2 (chainBounds (i + 1) hi).2⟩
  -- No competitor: the physical hypotheses alone pin the solution down.
  have huniq : ∀ u v : ℝ → ℝ, ContinuousOn u (Icc (0 : ℝ) 400) →
      (∀ ξ ∈ Ioo (0 : ℝ) 400, HasDerivWithinAt u (v ξ) (Ici ξ) ξ) →
      (∀ ξ ∈ Ioo (0 : ℝ) 400, 0 < u ξ ∧ v ξ ≤ 0 ∧
        bryantFirstIntegral ((({dimension} : ℚ)) : ℝ) ξ (u ξ) (v ξ) = 1) →
      u 0 = 1 →
      ∀ i, i ≤ {away} →
        ∀ t ∈ Icc (((cellF i).xiLower : ℚ) : ℝ)
            (((cellF i).xiUpper : ℚ) : ℝ), u t = h t := by
    intro u v hcontU hderivU hphysU hstartU
    have hchainU := chainFor u v hcontU hderivU hphysU hstartU
    exact chain_eq_of_physical cellF tipDataF dataF hn3 chainValid
      chainHead.1 chainXiPosQ chainAdjacent chainBounds
      chainTipContraction chainContraction
      hcontU hderivU hphysU hstartU hchainU.1 hchainU.2
      hcont hderiv hphys hstart hchain.1 hchain.2
  -- Physical viability of the starting cell.
  have htipH := tip_phase_bounds_of_shadowing
    (chainValid 0 (by omega)) tipDataF hchain.1
  -- Physical viability of every away-tip cell.
  have hawayBounds : ∀ i, i + 1 ≤ {away} →
      (∀ t ∈ Icc (((cellF (i + 1)).xiLower : ℚ) : ℝ)
          (((cellF (i + 1)).xiUpper : ℚ) : ℝ),
        (((cellF (i + 1)).hMargin : ℚ) : ℝ) ≤ h t) ∧
        ∀ t ∈ Ico (((cellF (i + 1)).xiLower : ℚ) : ℝ)
            (((cellF (i + 1)).xiUpper : ℚ) : ℝ),
          p t ≤ -(((cellF (i + 1)).pMargin : ℚ) : ℝ) := by
    intro i hi
    have hkey := chainCellF (i + 1) (by omega)
    obtain ⟨e, hevalid, healign⟩ := endpoint_data_at
      (c₀ := InvariantTubeRecurrenceChunks.N{dimension}.Chunk000.cells[1])
      InvariantTubeAttachment.cellsN{dimension}_endpointAligned
      InvariantTube.cellsN{dimension}_all_validB (chainLt (i + 1) (by omega))
    rw [← hkey] at healign
    exact phase_bounds_of_shadowing (chainValid (i + 1) (by omega)) hevalid
      healign (chainXiPosQ i hi) (dataF i) (hawayPhys i hi) (hchain.2 i hi)
  exact ⟨h, p, hstart, hpstart, hderiv0, hgerm, hcontRay, hderivRay,
    hpEq, hphysRay, htail0, htail1, htail2, huniq,
    fun t ht => ⟨hchain.1 t ht, htipH t ht⟩,
    fun i hi =>
      ⟨fun t ht => ⟨hchain.2 i hi t ht, (hawayBounds i hi).1 t ht⟩,
        (hawayBounds i hi).2⟩⟩

set_option maxRecDepth 1000000 in
theorem firstKnot : (cellF 0).xiUpper ≤ 1 / 1000 := by
  rw [show cellF 0 =
    InvariantTubeRecurrenceChunks.N{dimension}.Chunk000.cells[0] from rfl]
  norm_num [InvariantTubeRecurrenceChunks.N{dimension}.Chunk000.cells]

set_option maxRecDepth 10000000 in
set_option maxHeartbeats 4000000 in
/-- **The dimension-{dimension} normalized Bryant reduced scalar profile, in
closed form.**

Reading of `atlasShadowing` with the per-cell rational margins replaced by
two uniform decimals, and the 532-cell bookkeeping replaced by the physical
range it tiles.  Nothing here is new information: the constants are crude
lower bounds of the certified `hMargin` and `pMargin` over the whole chain,
kept round so that the statement can be read without unfolding a single
generated definition. -/
theorem solitonBounds :
    ∃ h p : ℝ → ℝ,
      h 0 = 1 ∧
      p 0 = normalizedTipSlope ((({dimension} : ℚ)) : ℝ) ∧
      HasDerivAt h (normalizedTipSlope ((({dimension} : ℚ)) : ℝ)) 0 ∧
      (∃ δ > 0, ∀ ξ ∈ Icc (0 : ℝ) δ,
        h ξ = tipAnalyticSolution ((({dimension} : ℚ)) : ℝ)
          (normalizedTipSlope ((({dimension} : ℚ)) : ℝ)) ξ) ∧
      ContinuousOn h (Ici (0 : ℝ)) ∧
      (∀ ξ, 0 < ξ → HasDerivAt h (p ξ) ξ) ∧
      (∀ ξ, 0 < ξ → ∃ q : ℝ, HasDerivAt p q ξ ∧
        familyResidual ((({dimension} : ℚ)) : ℝ) ξ (h ξ) (p ξ) q = 0) ∧
      (∀ ξ, 0 < ξ → 0 < h ξ ∧ p ξ ≤ 0 ∧
        bryantFirstIntegral ((({dimension} : ℚ)) : ℝ) ξ (h ξ) (p ξ) = 1) ∧
      Filter.Tendsto h Filter.atTop (nhds 0) ∧
      Filter.Tendsto (fun ξ => ξ * p ξ) Filter.atTop (nhds 0) ∧
      Filter.Tendsto (fun ξ => ξ * h ξ) Filter.atTop (nhds 1) ∧
      (∀ u v : ℝ → ℝ, ContinuousOn u (Icc (0 : ℝ) 400) →
        (∀ ξ ∈ Ioo (0 : ℝ) 400, HasDerivWithinAt u (v ξ) (Ici ξ) ξ) →
        (∀ ξ ∈ Ioo (0 : ℝ) 400, 0 < u ξ ∧ v ξ ≤ 0 ∧
          bryantFirstIntegral ((({dimension} : ℚ)) : ℝ) ξ (u ξ) (v ξ) = 1) →
        u 0 = 1 →
        (∀ ξ ∈ Icc (0 : ℝ) 400, u ξ = h ξ) ∧
        (∀ ξ ∈ Ioo (0 : ℝ) 400, v ξ = p ξ)) ∧
      (∀ ξ ∈ Icc (0 : ℝ) 400, (1 / 500 : ℝ) ≤ h ξ) ∧
      (∀ ξ ∈ Ico (1 / 1000 : ℝ) 400, p ξ ≤ -(1 / 1000000 : ℝ)) := by
  obtain ⟨h, p, hstart, hpstart, hderiv0, hgerm, hcontRay, hderivRay,
      hpEq, hphysRay, htail0, htail1, htail2, huniq, htip,
      haway⟩ := atlasShadowing
  have hpath := InvariantTubeRecurrence.cellsN{dimension}_pathValid
  have hlen := chainLength
  have hne : InvariantTubeRecurrence.cellsN{dimension} ≠ [] := by
    intro hnil
    rw [hnil] at hlen
    simp at hlen
  have hcellF : ∀ i, i ≤ {away} → cellF i =
      cellAt InvariantTubeRecurrence.cellsN{dimension}
        InvariantTubeRecurrenceChunks.N{dimension}.Chunk000.cells[1] i :=
    fun i hi => cellF_small hi
  refine ⟨h, p, hstart, hpstart, hderiv0, hgerm, hcontRay, hderivRay,
    hpEq, hphysRay, htail0, htail1, htail2, ?_, ?_, ?_⟩
  · -- Uniqueness, transported from the cells to the physical range.
    intro u v hcontU hderivU hphysU hstartU
    have hheight : ∀ ξ ∈ Icc (0 : ℝ) 400, u ξ = h ξ := by
      intro ξ hξ
      obtain ⟨i, hi, hlo, hhi⟩ := cover_Icc
        (c₀ := InvariantTubeRecurrenceChunks.N{dimension}.Chunk000.cells[1])
        hpath hne hξ.1 hξ.2
      have hiN : i ≤ {away} := by rw [hlen] at hi; omega
      refine huniq u v hcontU hderivU hphysU hstartU i hiN ξ ?_
      rw [hcellF i hiN]
      exact ⟨hlo, hhi⟩
    refine ⟨hheight, ?_⟩
    intro ξ hξ
    have hphysUξ := hphysU ξ hξ
    have hphysHξ := hphysRay ξ hξ.1
    have huSlope := unitFirstIntegralSlope_eq
      (n := ((({dimension} : ℚ)) : ℝ)) (by norm_num) hξ.1
      hphysUξ.1 hphysUξ.2.1 hphysUξ.2.2
    have hhSlope := unitFirstIntegralSlope_eq
      (n := ((({dimension} : ℚ)) : ℝ)) (by norm_num) hξ.1
      hphysHξ.1 hphysHξ.2.1 hphysHξ.2.2
    calc
      v ξ = unitFirstIntegralSlope ((({dimension} : ℚ)) : ℝ) ξ (u ξ) :=
        huSlope.symm
      _ = unitFirstIntegralSlope ((({dimension} : ℚ)) : ℝ) ξ (h ξ) := by
        rw [hheight ξ ⟨hξ.1.le, hξ.2.le⟩]
      _ = p ξ := hhSlope
  · -- Height: every coordinate of the range lies in some certified cell.
    intro ξ hξ
    obtain ⟨i, hi, hlo, hhi⟩ := cover_Icc
      (c₀ := InvariantTubeRecurrenceChunks.N{dimension}.Chunk000.cells[1])
      hpath hne hξ.1 hξ.2
    have hiN : i ≤ {away} := by rw [hlen] at hi; omega
    have hmarginF : (1 : ℚ) / 500 ≤ (cellF i).hMargin := by
      rw [hcellF i hiN]
      exact heightMargin_at heightMarginAll hi
    have hcell : ξ ∈ Icc (((cellF i).xiLower : ℚ) : ℝ)
        (((cellF i).xiUpper : ℚ) : ℝ) := by
      rw [hcellF i hiN]
      exact ⟨hlo, hhi⟩
    have hbound : (((cellF i).hMargin : ℚ) : ℝ) ≤ h ξ := by
      rcases i with _ | j
      · exact (htip ξ hcell).2
      · exact ((haway j (by omega)).1 ξ hcell).2
    have hcastEq : (((1 : ℚ) / 500 : ℚ) : ℝ) = (1 : ℝ) / 500 := by
      push_cast; ring
    have hcast : ((1 : ℝ) / 500) ≤ (((cellF i).hMargin : ℚ) : ℝ) := by
      rw [← hcastEq]
      exact_mod_cast hmarginF
    linarith
  · -- Slope: past the first knot every coordinate lies in an away-tip cell.
    intro ξ hξ
    obtain ⟨i, hi, hlo, hhi⟩ := cover_Ico
      (c₀ := InvariantTubeRecurrenceChunks.N{dimension}.Chunk000.cells[1])
      hpath hne (by linarith [hξ.1] : (0 : ℝ) ≤ ξ) hξ.2
    have hiN : i ≤ {away} := by rw [hlen] at hi; omega
    have hi0 : i ≠ 0 := by
      rintro rfl
      have hknotEq : (((1 : ℚ) / 1000 : ℚ) : ℝ) = (1 : ℝ) / 1000 := by
        push_cast; ring
      have hknot : (((cellF 0).xiUpper : ℚ) : ℝ) ≤ (1 : ℝ) / 1000 := by
        rw [← hknotEq]
        exact_mod_cast firstKnot
      rw [hcellF 0 (by omega)] at hknot
      linarith [hξ.1]
    obtain ⟨j, rfl⟩ : ∃ j, i = j + 1 := ⟨i - 1, by omega⟩
    have hxiPos := xiLower_pos_at
      (c₀ := InvariantTubeRecurrenceChunks.N{dimension}.Chunk000.cells[1])
      hpath hi
    have hpm : (1 : ℚ) / 1000000 ≤ (cellF (j + 1)).pMargin := by
      rw [hcellF (j + 1) hiN]
      exact slopeMargin_at slopeMarginAll hi hxiPos
    have hcell : ξ ∈ Ico (((cellF (j + 1)).xiLower : ℚ) : ℝ)
        (((cellF (j + 1)).xiUpper : ℚ) : ℝ) := by
      rw [hcellF (j + 1) hiN]
      exact ⟨hlo, hhi⟩
    have hbound := (haway j hiN).2 ξ hcell
    have hcastEq : (((1 : ℚ) / 1000000 : ℚ) : ℝ) = (1 : ℝ) / 1000000 := by
      push_cast; ring
    have hcast : ((1 : ℝ) / 1000000) ≤ (((cellF (j + 1)).pMargin : ℚ) : ℝ) := by
      rw [← hcastEq]
      exact_mod_cast hpm
    linarith

end {ns}
"""
        emit(outdir / "Main.lean", main, f"{ns}.Main")

    newline = chr(10)
    aggregate = newline.join(
        f"import {A}.N{dimension}.Main" for dimension in args.dimensions) + (
        newline + newline +
        "/-! Generated aggregate of the scalar chain instantiations." +
        newline +
        "Generated by `scripts/generate_scalar_chain_assembly.py`. -/" +
        newline)
    aggregate_path = args.output_dir.parent / "ScalarChainAssemblyFamily.lean"
    module_names.append("aggregate")
    if args.check:
        if not aggregate_path.is_file() or \
                aggregate_path.read_text(encoding="utf-8") != aggregate:
            raise SystemExit(f"stale aggregate: {aggregate_path}")
        print(f"PASS: {checked} assembly modules and aggregate are current")
    else:
        aggregate_path.write_text(aggregate, encoding="utf-8", newline="\n")
        print(f"wrote {written} assembly modules and the aggregate")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
