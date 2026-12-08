#!/usr/bin/env python3
"""Render one kernel-checkable shared-SSA centered replay module.

It supports tip, overlap and tail charts. It emits
explicit full/midpoint state and output endpoints and proves each expensive
stage in a separate Lean declaration.  The final `replay?` equality is then
obtained from `MPFISharedSSAReplayCore.replay_eq_of_stages`, so the nested
evaluator is not normalized again.

Reading CSV.GZ and atlas_data.bin happens in this generator and therefore
remains outside Lean.  The generated equalities do, however, replay every
fixed arithmetic stage against the emitted words in the Lean kernel.
"""
from __future__ import annotations

import argparse
import csv
import gzip
import sys
from pathlib import Path

from audit_fixed_centered_boundaries import boundary_record, candidate_cases
from generate_fixed_centered_replay import Atlas, midpoint_bits
from prototype_centered_fixed import AD2, Evaluator, Fixed, I, OUTPUT_FIELDS


ROW_CHUNK_SIZE = 512


def load_row(path: Path, index: int) -> dict[str, str]:
    opener = gzip.open if path.suffix == ".gz" else open
    with opener(path, "rt", encoding="ascii", newline="") as handle:
        for current, row in enumerate(csv.DictReader(handle)):
            if current == index:
                return row
    raise IndexError(index)


def lean_interval(value: I) -> str:
    return f"⟨{value[0]}, {value[1]}⟩"


def lean_ad2(value: AD2) -> str:
    return "⟨" + ", ".join(lean_interval(component) for component in (
        value.v, value.n, value.x, value.nn, value.nx, value.xx)) + "⟩"


def lean_state(value: tuple[AD2, ...]) -> str:
    if len(value) != 6:
        raise ValueError("a State must have six AD2 components")
    return "⟨" + ",\n    ".join(lean_ad2(component) for component in value) + "⟩"


def lean_outputs(value: tuple[AD2, ...]) -> str:
    if len(value) != 6:
        raise ValueError("Outputs must have six AD2 components")
    return "⟨" + ",\n    ".join(lean_ad2(component) for component in value) + "⟩"


def lean_centered(value: tuple[I, ...]) -> str:
    if len(value) != 6:
        raise ValueError("CenteredOutputs must have six intervals")
    return "⟨" + ",\n    ".join(lean_interval(component) for component in value) + "⟩"


def heavy_theorem(name: str, statement: str) -> str:
    return f"""set_option maxRecDepth 1000000 in
set_option maxHeartbeats 0 in
theorem {name} :
    {statement} := by rfl
"""


def blend_stages(label: str, evaluator: Evaluator, row: dict[str, str],
                 n: AD2, coordinate: AD2) -> tuple[str, str, str]:
    tip = evaluator.tip_state(row, n, coordinate)
    z = evaluator.DDiv(1.0, coordinate)
    tail = evaluator.tail_state(row, n, z, int(row["coord_index_2"]))
    weights = evaluator.blend_weights(coordinate)
    profile = evaluator.blend_profile(weights, tip, tail)
    u = evaluator.Div(evaluator.DSub(1.0, profile[0]), coordinate)
    n_name, x = label + "N", label + "Coordinate"
    ts, zs, tail_s = label + "Tip", label + "Reciprocal", label + "Tail"
    ws, ps, us = label + "Weights", label + "Profile", label + "U"
    out = label + "Outputs"

    def record(values: tuple[AD2, ...]) -> str:
        return "⟨" + ",\n    ".join(map(lean_ad2, values)) + "⟩"

    literals = [(ts, "State", lean_state(tip)), (zs, "AD2", lean_ad2(z)),
                (tail_s, "State", lean_state(tail)), (ws, "BlendWeights", record(weights)),
                (ps, "BlendProfile", record(profile)), (us, "AD2", lean_ad2(u))]
    definitions = "\n\n".join(f"def {name} : {kind} := {value}" for name, kind, value in literals)
    steps = [
        ("tip", f"tipState? input.atlas {n_name} {x} = some {ts}"),
        ("reciprocal", f"AD2.dyadicDiv? 1 {x} = some {zs}"),
        ("tail", f"tailState? input.atlas {n_name} {zs} = some {tail_s}"),
        ("weights", f"blendWeights? {x} = some {ws}"),
        ("profile", f"blendProfile? {ws} {ts} {tail_s} = some {ps}"),
        ("u", f"(do let v ← AD2.dyadicSub? 1 {ps}.h; AD2.div? v {x}) = some {us}"),
        ("outputs", f"commonTipLikeOutputs? {n_name} {x} {ps}.h {ps}.hp {ps}.hpp {us} = some {out}"),
    ]
    names = [f"{label}_{stage}_stage" for stage, _ in steps]
    equalities = "\n".join(heavy_theorem(name, statement)
                           for name, (_, statement) in zip(names, steps))
    proof = f"""theorem {label}_outputs_fixed :
    outputs? input.row.chart input.atlas {n_name} {x} = some {out} := by
  change outputs? 1 input.atlas {n_name} {x} = some {out}
  exact outputs_blend_of_stages {' '.join(names)}
"""
    return definitions, equalities, proof


def centered_from_outputs(fixed: Fixed, full: tuple[AD2, ...],
                          midpoint: tuple[AD2, ...], dn: I, dc: I,
                          dn2: I, dc2: I, dnc: I) -> tuple[I, ...]:
    result: list[I] = []
    for full_output, midpoint_output in zip(full, midpoint):
        linear = fixed.add(midpoint_output.v, fixed.add(
            fixed.mul(midpoint_output.n, dn),
            fixed.mul(midpoint_output.x, dc)))
        remainder = fixed.add(
            fixed.half(fixed.mul(full_output.nn, dn2)),
            fixed.add(fixed.mul(full_output.nx, dnc),
                      fixed.half(fixed.mul(full_output.xx, dc2))))
        result.append(fixed.add(linear, remainder))
    return tuple(result)


def semantic_certificate(n_lo: str, n_hi: str, c_lo: str, c_hi: str) -> str:
    fields = (("residual", "residual"), ("invariantError", "invariant"), ("h", "h"),
              ("hXi", "hXi"), ("kRad", "kRad"), ("kOrb", "kOrb"))
    proofs = [
        f"""theorem exact_{field}_fits :
    exactExprFitsB exactProgram.{field} nDomain coordinateDomain nMidpoint coordinateMidpoint
      input.row.{column}LowerBits input.row.{column}UpperBits = true := by decide +kernel"""
        for field, column in fields
    ]
    names = ", ".join(f"exact_{field}_fits" for field, _ in fields)
    return "\n\n".join(["""open BryantVerification.MPFIKernel BryantVerification.MPFIKernel.MPFIEvaluator
open BryantVerification.MPFIKernel.MPFICompactCertificate BryantVerification.MPFIKernel.MPFIRowFormat

def exactProgram := ExactSplineProgram.outputs MPFIAtlasPayload.frozenSplinePayload cellAddress

set_option maxHeartbeats 0
set_option maxRecDepth 1000000""", *proofs, f"""theorem exact_program_fits :
    exactProgramFitsB exactProgram input.row nDomain coordinateDomain nMidpoint coordinateMidpoint = true := by
  simp only [exactProgramFitsB, {names}, Bool.and_true]
  decide +kernel

def checkedBox : MPFIBox := {{ input.row.toBox with domain :=
  ⟨input.row.chart, ⟨binary64Rat {n_lo}, binary64Rat {n_hi}⟩,
    ⟨binary64Rat {c_lo}, binary64Rat {c_hi}⟩⟩ }}

theorem exact_certificate : ExactProgramCertificate exactProgram input.row checkedBox.domain :=
  ⟨nDomain, coordinateDomain, nMidpoint, coordinateMidpoint,
    by decide +kernel, by decide +kernel, exact_program_fits⟩

theorem exact_encloses (point : FrozenAtlasPoint) (hp : Covers checkedBox point) :
    input.row.toBox.Encloses ⟨exactProgram.observables⟩ point :=
  exact_certificate.encloses hp.2.1 hp.2.2
"""])


def render(source: Path, atlas_path: Path, index: int,
           namespace: str, boundary_ordinal: int | None = None,
           check_atlas: bool = False, semantic: bool = False) -> str:
    row = load_row(source, index)
    chart = int(row["chart"])
    if chart not in (0, 1, 2):
        raise ValueError(f"unsupported chart {chart}")

    fixed = Fixed(96)
    evaluator = Evaluator(fixed, atlas_path)
    atlas = Atlas(atlas_path)

    evaluation_row = dict(row)
    original_nlo = float.fromhex(row["n_lo"])
    original_nhi = float.fromhex(row["n_hi"])
    original_clo = float.fromhex(row["coord_lo"])
    original_chi = float.fromhex(row["coord_hi"])
    domain_words: tuple[int, int, int, int, int, int] | None = None
    if boundary_ordinal is None:
        nlo, nhi = original_nlo, original_nhi
        clo, chi = original_clo, original_chi
    else:
        cases = list(candidate_cases(atlas, row))
        if not 0 <= boundary_ordinal < len(cases):
            raise IndexError(
                f"boundary ordinal {boundary_ordinal} outside 0..{len(cases) - 1}")
        target, (nlo, nhi), (clo, chi) = cases[boundary_ordinal]
        evaluation_row["n_index"] = str(target[0])
        evaluation_row["coord_index"] = str(target[1])
        evaluation_row["coord_index_2"] = str(target[2])
        _, _, domain_words = boundary_record(
            index, target, (nlo, nhi), (clo, chi))

    ni = int(evaluation_row["n_index"])
    ci = int(evaluation_row["coord_index"])
    ci2 = int(evaluation_row["coord_index_2"])
    row_chunk, row_offset = divmod(index, ROW_CHUNK_SIZE)
    prefix = f"MPFIFixedAtlas.NSlice{ni:03d}"

    nm, cm = 0.5 * (nlo + nhi), 0.5 * (clo + chi)

    full_n = evaluator.Var(nlo, nhi, 0)
    full_coordinate = evaluator.Var(clo, chi, 1)
    midpoint_n = evaluator.Var(nm, nm, 0)
    midpoint_coordinate = evaluator.Var(cm, cm, 1)
    if chart == 0:
        full_states = (evaluator.tip_state(
            evaluation_row, full_n, full_coordinate),)
        midpoint_states = (evaluator.tip_state(
            evaluation_row, midpoint_n, midpoint_coordinate),)
    elif chart == 2:
        full_states = (evaluator.tail_state(
            evaluation_row, full_n, full_coordinate, ci),)
        midpoint_states = (evaluator.tail_state(
            evaluation_row, midpoint_n, midpoint_coordinate, ci),)
    full_outputs = evaluator.outputs(
        evaluation_row, full_n, full_coordinate)
    midpoint_outputs = evaluator.outputs(
        evaluation_row, midpoint_n, midpoint_coordinate)

    n_domain = fixed.interval(nlo, nhi)
    coordinate_domain = fixed.interval(clo, chi)
    n_midpoint = fixed.point(nm)
    coordinate_midpoint = fixed.point(cm)
    dn = fixed.sub(n_domain, n_midpoint)
    dc = fixed.sub(coordinate_domain, coordinate_midpoint)
    dn2 = fixed.sqr(dn)
    dc2 = fixed.sqr(dc)
    dnc = fixed.mul(dn, dc)
    centered = centered_from_outputs(
        fixed, full_outputs, midpoint_outputs, dn, dc, dn2, dc2, dnc)
    fits = [fixed.fits_binary64(value, float.fromhex(row[lower]),
                                float.fromhex(row[upper]))
            for value, (lower, upper) in zip(centered, OUTPUT_FIELDS)]
    if not all(fits):
        raise ValueError(
            "generated centered tuple does not fit source row components "
            f"{[component for component, ok in enumerate(fits) if not ok]}")

    input_n_midpoint_bits = midpoint_bits(row["n_lo"], row["n_hi"])
    input_coordinate_midpoint_bits = midpoint_bits(
        row["coord_lo"], row["coord_hi"])
    row_ref = (f"MPFIRowChunks.Chunk{row_chunk:03d}.rows.get "
               f"⟨{row_offset}, by decide⟩")

    second_address = "none" if ci2 < 0 else f"some {ci2}"
    tip_text = (f"some {prefix}.tip{ci:03d}"
                if chart in (0, 1) else "none")
    tail_index = ci if chart == 2 else ci2
    tail_text = (f"some {prefix}.tail{tail_index:03d}"
                 if tail_index >= 0 else "none")

    if chart == 0:
        state_definitions = f"""def fullState : State := {lean_state(full_states[0])}

def midpointState : State := {lean_state(midpoint_states[0])}
"""
        state_theorems = "\n".join((
            heavy_theorem("full_state_fixed",
                "tipState? input.atlas fullN fullCoordinate = some fullState"),
            heavy_theorem("midpoint_state_fixed",
                "tipState? input.atlas midpointN midpointCoordinate = "
                "some midpointState"),
            heavy_theorem("full_output_continuation_fixed",
                "tipOutputContinuation? fullN fullCoordinate fullState = "
                "some fullOutputs"),
            heavy_theorem("midpoint_output_continuation_fixed",
                "tipOutputContinuation? midpointN midpointCoordinate "
                "midpointState = some midpointOutputs")))
        outputs_proofs = """theorem full_outputs_fixed :
    outputs? input.row.chart input.atlas fullN fullCoordinate =
      some fullOutputs := by
  change outputs? 0 input.atlas fullN fullCoordinate = some fullOutputs
  rw [outputs_tip_of_state full_state_fixed]
  exact full_output_continuation_fixed

theorem midpoint_outputs_fixed :
    outputs? input.row.chart input.atlas midpointN midpointCoordinate =
      some midpointOutputs := by
  change outputs? 0 input.atlas midpointN midpointCoordinate = some midpointOutputs
  rw [outputs_tip_of_state midpoint_state_fixed]
  exact midpoint_output_continuation_fixed
"""
    elif chart == 2:
        state_definitions = f"""def fullState : State := {lean_state(full_states[0])}

def midpointState : State := {lean_state(midpoint_states[0])}
"""
        state_theorems = "\n".join((
            heavy_theorem("full_state_fixed",
                "tailState? input.atlas fullN fullCoordinate = some fullState"),
            heavy_theorem("midpoint_state_fixed",
                "tailState? input.atlas midpointN midpointCoordinate = "
                "some midpointState"),
            heavy_theorem("full_output_continuation_fixed",
                "tailOutputContinuation? fullN fullCoordinate fullState = "
                "some fullOutputs"),
            heavy_theorem("midpoint_output_continuation_fixed",
                "tailOutputContinuation? midpointN midpointCoordinate "
                "midpointState = some midpointOutputs")))
        outputs_proofs = """theorem full_outputs_fixed :
    outputs? input.row.chart input.atlas fullN fullCoordinate =
      some fullOutputs := by
  change outputs? 2 input.atlas fullN fullCoordinate = some fullOutputs
  rw [outputs_tail_of_state full_state_fixed]
  exact full_output_continuation_fixed

theorem midpoint_outputs_fixed :
    outputs? input.row.chart input.atlas midpointN midpointCoordinate =
      some midpointOutputs := by
  change outputs? 2 input.atlas midpointN midpointCoordinate = some midpointOutputs
  rw [outputs_tail_of_state midpoint_state_fixed]
  exact midpoint_output_continuation_fixed
"""
    else:
        full = blend_stages("full", evaluator, evaluation_row, full_n, full_coordinate)
        midpoint = blend_stages("midpoint", evaluator, evaluation_row, midpoint_n, midpoint_coordinate)
        state_definitions, state_theorems, outputs_proofs = (
            "\n".join(parts) for parts in zip(full, midpoint)
        )

    if domain_words is None:
        domain_definition = ""
        n_lower_expr = "input.row.nLowerBits"
        n_upper_expr = "input.row.nUpperBits"
        coordinate_lower_expr = "input.row.coordinateLowerBits"
        coordinate_upper_expr = "input.row.coordinateUpperBits"
        n_midpoint_expr = "input.nMidpointBits"
        coordinate_midpoint_expr = "input.coordinateMidpointBits"
        replay_statement = "replay? input = some result"
        replay_constructor = "replay_eq_of_stages input"
        fits_statement = "replayFitsB input = true"
        fits_constructor = (
            "replayFitsB_eq_true_of_stages input result replay_fixed result_fits")
        mode_description = "global row"
    else:
        domain_definition = (
            "def domain : EvaluationDomainBits := ⟨" +
            ", ".join(str(word) for word in domain_words) + "⟩\n")
        n_lower_expr = "domain.nLowerBits"
        n_upper_expr = "domain.nUpperBits"
        coordinate_lower_expr = "domain.coordinateLowerBits"
        coordinate_upper_expr = "domain.coordinateUpperBits"
        n_midpoint_expr = "domain.nMidpointBits"
        coordinate_midpoint_expr = "domain.coordinateMidpointBits"
        replay_statement = "replayOn? input domain = some result"
        replay_constructor = "replayOn_eq_of_stages input domain"
        fits_statement = "boundaryReplayFitsB ⟨input, domain⟩ = true"
        fits_constructor = (
            "boundaryReplayFitsB_eq_true_of_stages input domain result "
            "replay_fixed result_fits")
        mode_description = f"boundary case {boundary_ordinal} of global row"

    replay_import = ("BryantVerification.MPFISharedSSAReplayCore"
                     if chart == 0 else
                     "BryantVerification.MPFISharedSSAChartContinuations")
    atlas_import = ""
    atlas_proof = ""
    if check_atlas or semantic:
        constructor = ("tip", "blend", "tail")[chart]
        indices = (ni, ci, ci2) if chart == 1 else (ni, ci)
        arguments = " ".join(f"⟨{i}, by decide⟩" for i in indices)
        atlas_import = "\nimport BryantVerification.Generated.MPFIAtlasPayload"
        atlas_proof = f"""
def cellAddress : BryantVerification.MPFIKernel.MPFIEvaluator.CellAddress :=
  .{constructor} {arguments}

theorem cell_address_matches : input.address.matches input.row.chart cellAddress := ⟨rfl, rfl⟩

theorem atlas_matches : input.atlas = MPFIAtlasPayload.frozenAtlas.localBits cellAddress := rfl
"""
    semantics = ""
    statement_description = ("the explicit centered tuple.  Source-file provenance and the analytic Taylor\n"
                             "bridge are intentionally separate obligations.")
    if semantic:
        atlas_import += "\nimport BryantVerification.MPFIExactExprReplay"
        semantics = "\n" + semantic_certificate(n_lower_expr, n_upper_expr, coordinate_lower_expr, coordinate_upper_expr)
        statement_description = ("the explicit centered tuple. The semantic certificate bounds all six exact\n"
                                 "spline observables at every point of the selected rectangle.")

    return f"""import {replay_import}
import BryantVerification.Generated.MPFIRowChunks.Chunk{row_chunk:03d}
import BryantVerification.Generated.MPFIFixedAtlas.NSlice{ni:03d}{atlas_import}

/-!
# Shared-SSA centered replay prototype for {mode_description} {index}

The theorem `replay_fixed` identifies the actual fixed evaluator result with
{statement_description}
-/

namespace BryantVerification.Generated.MPFISharedSSA.{namespace}

open BryantVerification.MPFIKernel.MPFIFixedCentered
open BryantVerification.MPFIKernel.MPFISharedSSAReplay
open BryantVerification.Generated

set_option maxRecDepth 100000

def input : ReplayInput := {{
  row := {row_ref}
  address := ⟨{ni}, {ci}, {second_address}⟩
  nMidpointBits := {input_n_midpoint_bits}
  coordinateMidpointBits := {input_coordinate_midpoint_bits}
  atlas := ⟨{prefix}.nKnotBits, {tip_text}, {tail_text}⟩
}}{atlas_proof}

{domain_definition}

def fullN : AD2 := {lean_ad2(full_n)}

def fullCoordinate : AD2 := {lean_ad2(full_coordinate)}

def midpointN : AD2 := {lean_ad2(midpoint_n)}

def midpointCoordinate : AD2 := {lean_ad2(midpoint_coordinate)}

{state_definitions}

def fullOutputs : Outputs := {lean_outputs(full_outputs)}

def midpointOutputs : Outputs := {lean_outputs(midpoint_outputs)}

def nDomain : Interval := {lean_interval(n_domain)}
def coordinateDomain : Interval := {lean_interval(coordinate_domain)}
def nMidpoint : Interval := {lean_interval(n_midpoint)}
def coordinateMidpoint : Interval := {lean_interval(coordinate_midpoint)}
def dn : Interval := {lean_interval(dn)}
def dc : Interval := {lean_interval(dc)}
def dn2 : Interval := {lean_interval(dn2)}
def dc2 : Interval := {lean_interval(dc2)}
def dnc : Interval := {lean_interval(dnc)}

def result : CenteredOutputs := {lean_centered(centered)}

theorem full_n_fixed :
    AD2.variableBits? {n_lower_expr} {n_upper_expr} 0 =
      some fullN := by rfl

theorem full_coordinate_fixed :
    AD2.variableBits? {coordinate_lower_expr}
      {coordinate_upper_expr} 1 = some fullCoordinate := by rfl

theorem midpoint_n_fixed :
    AD2.variableBits? {n_midpoint_expr} {n_midpoint_expr} 0 =
      some midpointN := by rfl

theorem midpoint_coordinate_fixed :
    AD2.variableBits? {coordinate_midpoint_expr}
      {coordinate_midpoint_expr} 1 = some midpointCoordinate := by rfl

{state_theorems}

{outputs_proofs}

theorem n_domain_fixed :
    intervalOfBits? {n_lower_expr} {n_upper_expr} =
      some nDomain := by rfl

theorem coordinate_domain_fixed :
    intervalOfBits? {coordinate_lower_expr}
      {coordinate_upper_expr} = some coordinateDomain := by rfl

theorem n_midpoint_fixed :
    pointOfBits? {n_midpoint_expr} = some nMidpoint := by rfl

theorem coordinate_midpoint_fixed :
    pointOfBits? {coordinate_midpoint_expr} = some coordinateMidpoint := by rfl

theorem dn_fixed : Interval.sub nDomain nMidpoint = dn := by rfl
theorem dc_fixed : Interval.sub coordinateDomain coordinateMidpoint = dc := by rfl
theorem dn2_fixed : Interval.sqr dn = dn2 := by rfl
theorem dc2_fixed : Interval.sqr dc = dc2 := by rfl
theorem dnc_fixed : Interval.mul dn dc = dnc := by rfl

theorem combine_fixed :
    combineOutputs fullOutputs midpointOutputs dn dc dn2 dc2 dnc =
      result := by rfl

theorem replay_fixed : {replay_statement} := by
  exact {replay_constructor} fullN fullCoordinate midpointN
    midpointCoordinate fullOutputs midpointOutputs nDomain coordinateDomain
    nMidpoint coordinateMidpoint dn dc dn2 dc2 dnc result full_n_fixed
    full_coordinate_fixed midpoint_n_fixed midpoint_coordinate_fixed
    full_outputs_fixed midpoint_outputs_fixed n_domain_fixed
    coordinate_domain_fixed n_midpoint_fixed coordinate_midpoint_fixed
    dn_fixed dc_fixed dn2_fixed dc2_fixed dnc_fixed combine_fixed

theorem result_fits : result.fitsRowB input.row = true := by rfl

theorem replay_fits : {fits_statement} :=
  {fits_constructor}
{semantics}
end BryantVerification.Generated.MPFISharedSSA.{namespace}
"""


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--source", type=Path,
                        default=Path("external/mpfi_box_certificate.csv.gz"))
    parser.add_argument("--atlas", type=Path, default=Path(
        "external/mpfi_reproducer/results/atlas_data.bin"))
    parser.add_argument("--index", type=int, default=0)
    parser.add_argument("--namespace", default="TipRow000000")
    parser.add_argument("--boundary-ordinal", type=int)
    parser.add_argument("--check-atlas", action="store_true",
                        help="prove the selected cell and its words agree with the exact frozen atlas")
    parser.add_argument("--semantic", action="store_true",
                        help="certify all six real observables of the exact spline on the checked rectangle")
    parser.add_argument("--check", type=Path)
    args = parser.parse_args()

    content = render(args.source, args.atlas, args.index, args.namespace,
                     args.boundary_ordinal, args.check_atlas, args.semantic)
    if args.check is not None:
        if (not args.check.exists() or
                args.check.read_text(encoding="utf-8") != content):
            raise SystemExit(f"stale generated file: {args.check}")
        print(f"PASS: shared-SSA source is current: {args.check}")
        return 0
    # Keep Lean Unicode independent of the active Windows console code page.
    sys.stdout.buffer.write(content.encode("utf-8"))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
